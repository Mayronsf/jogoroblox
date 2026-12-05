--!strict
-- Coração do combate no servidor.
--
-- O cliente só pede ("apertei Q", "comecei a segurar E", "soltei E") e manda para onde
-- está mirando. Aqui o servidor confere vida, cargas, recarga, especial e joias, e só então
-- roda o golpe. Assim ninguém consegue usar golpe sem recarga mexendo no próprio jogo.
--
-- Atributos que o painel do cliente lê:
--   no jogador:    Especial (0-100), Cargas_<T>, CargasMax_<T>, ProntoEm_<T>, Recarga_<T>
--   no personagem: PersonagemId, Lado, Propulsores, Voando, Escudo, Joias...

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Alvos = require(script.Parent.Alvos)
local Remotos = require(script.Parent.Remotos)
local Status = require(script.Parent.Status)
local Comum = require(script.Parent.Kits.Comum)
local Tipos = require(script.Parent.Kits.Tipos)
require(script.Parent.Voo)

local Dados: any = nil
do
	local pasta = script.Parent.Parent:FindFirstChild("Personagens")
	local modulo = pasta and pasta:FindFirstChild("Dados")
	if modulo then
		local ok, d = pcall(require, modulo)
		if ok then
			Dados = d
		end
	end
end

local TECLAS_VALIDAS: { [string]: boolean } = {
	Clique = true,
	Shift = true,
	Q = true,
	E = true,
	R = true,
	C = true,
	V = true,
	G = true,
	X = true,
	F = true,
	Pesado = true,
}

-- Teclas que não estão no Balanceamento (comuns a todos).
local DEF_COMUM: { [string]: { [string]: any } } = {
	Clique = { nome = "Golpe", segurar = "Carregado", recarga = 0, segurarMax = 1.5 },
	Shift = { nome = "Esquiva", recarga = Balanceamento.ESQUIVA.recarga },
	Pesado = { nome = "Golpe pesado", recarga = Balanceamento.PESADO.recarga },
}

type Segurando = { token: number, inicio: number }

type EstadoJogador = {
	personagem: Model?,
	id: string?,
	kit: Tipos.Kit,
	defs: { [string]: { [string]: any } },
	cargas: { [string]: number },
	proxima: { [string]: number }, -- os.clock da próxima carga
	segurando: { [string]: Segurando },
	ocupado: { [string]: boolean },
	mira: Vector3,
	compartilhado: Tipos.Estado,
	token: number,
}

local estados: { [Player]: EstadoJogador } = {}
local kitsCarregados: { [string]: Tipos.Kit } = {}

local function relogio(): number
	return os.clock()
end

local function horaServidor(): number
	return workspace:GetServerTimeNow()
end

local function carregarKit(id: string?): Tipos.Kit
	if not id then
		return {}
	end
	local cache = kitsCarregados[id]
	if cache then
		return cache
	end
	local modulo = script.Parent.Kits:FindFirstChild(id)
	local kit: Tipos.Kit = {}
	if modulo and modulo:IsA("ModuleScript") then
		local ok, resultado = pcall(require, modulo)
		if ok then
			kit = resultado :: any
		else
			warn("Combate: kit de " .. id .. " com erro: " .. tostring(resultado))
		end
	end
	kitsCarregados[id] = kit
	return kit
end

local function contarHerois(): number
	local n = 0
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		if not (c and Alvos.lado(c) == "Vilao") then
			n += 1
		end
	end
	return math.max(n - 1, 1) -- tira o vilão da conta
end

-- Escreve no jogador o estado de uma tecla para o painel.
local function publicar(jogador: Player, est: EstadoJogador, tecla: string)
	local def = est.defs[tecla]
	if not def then
		jogador:SetAttribute("Cargas_" .. tecla, nil)
		jogador:SetAttribute("CargasMax_" .. tecla, nil)
		jogador:SetAttribute("ProntoEm_" .. tecla, nil)
		jogador:SetAttribute("Recarga_" .. tecla, nil)
		return
	end
	local max = def.cargas or 1
	local cargas = est.cargas[tecla] or max
	jogador:SetAttribute("Cargas_" .. tecla, cargas)
	jogador:SetAttribute("CargasMax_" .. tecla, max)
	jogador:SetAttribute("Recarga_" .. tecla, def.recarga)
	local prox = est.proxima[tecla]
	if prox and cargas < max then
		jogador:SetAttribute("ProntoEm_" .. tecla, horaServidor() + math.max(prox - relogio(), 0))
	else
		jogador:SetAttribute("ProntoEm_" .. tecla, 0)
	end
end

-- Arruma vida, velocidade, lado e cargas sempre que o personagem nasce ou troca.
local function configurar(jogador: Player, personagem: Model)
	local est = estados[jogador]
	if not est then
		return
	end
	local id = personagem:GetAttribute("PersonagemId") :: string?
	if not id then
		local escolhido = jogador:GetAttribute("Personagem")
		if typeof(escolhido) == "string" then
			id = escolhido
			personagem:SetAttribute("PersonagemId", escolhido)
		end
	end

	est.personagem = personagem
	est.id = id
	est.token += 1
	est.segurando = {}
	est.ocupado = {}
	est.compartilhado = { combo = 0, ultimoClique = 0, dados = {} }
	est.kit = carregarKit(id)

	-- tabelas de números: Comum + o kit do Balanceamento
	local defs: { [string]: { [string]: any } } = {}
	for tecla, d in pairs(DEF_COMUM) do
		defs[tecla] = d
	end
	for tecla, d in pairs(Balanceamento.kit(id)) do
		defs[tecla] = d
	end
	est.defs = defs
	est.cargas = {}
	est.proxima = {}
	for tecla, d in pairs(defs) do
		est.cargas[tecla] = d.cargas or 1
	end
	for _, tecla in ipairs(Balanceamento.TECLAS) do
		publicar(jogador, est, tecla)
	end
	publicar(jogador, est, "Shift")

	local p = Balanceamento.personagem(id)
	if id and Dados and Dados[id] and personagem:GetAttribute("PersonagemNome") == nil then
		personagem:SetAttribute("PersonagemNome", Dados[id].nome)
	end
	local lado = jogador:GetAttribute("LadoForcado")
	if typeof(lado) ~= "string" then
		lado = if p.funcao == "Vilao" then "Vilao" else "Heroi"
	end
	personagem:SetAttribute("Lado", lado)

	local humanoid = personagem:WaitForChild("Humanoid", 5) :: Humanoid?
	if not humanoid then
		return
	end
	-- o script de regeneração padrão do Roblox atrapalha o balanceamento
	local regen = personagem:FindFirstChild("Health")
	if regen and regen:IsA("Script") then
		regen:Destroy()
	end

	local vida = Balanceamento.vida(id, contarHerois())
	humanoid.MaxHealth = vida
	humanoid.Health = vida
	humanoid.UseJumpPower = false
	personagem:SetAttribute("VelocidadeBase", Balanceamento.velocidade(id))
	personagem:SetAttribute("PuloBase", if p.funcao == "Vilao" then 9 else 7.2)
	local escala = personagem:GetAttribute("PersonagemEscala")
	personagem:SetAttribute("Escala", if typeof(escala) == "number" then escala else 1)
	local raiz = Alvos.raiz(personagem)
	if raiz then
		personagem:SetAttribute("Altura", humanoid.HipHeight + raiz.Size.Y * 1.5)
	end
	if p.voa then
		personagem:SetAttribute("Propulsores", Balanceamento.VOO.propulsores)
		personagem:SetAttribute("Voa", true)
	else
		personagem:SetAttribute("Voa", nil)
	end
	if id == "Tita" and personagem:GetAttribute("Joias") == nil then
		personagem:SetAttribute("Joias", Balanceamento.JOIAS_INICIAIS)
	end
	jogador:SetAttribute("Especial", 0)
	Status.recalcular(personagem)
end

local function temJoia(personagem: Model, joia: string): boolean
	local lista = personagem:GetAttribute("Joias")
	if typeof(lista) ~= "string" then
		return false
	end
	for _, j in ipairs(string.split(lista, ",")) do
		if j == joia then
			return true
		end
	end
	return false
end

local function acaoDe(est: EstadoJogador, tecla: string): Tipos.Acao
	local doKit = est.kit[tecla]
	local comum = Comum.Kit[tecla]
	return {
		toque = (doKit and doKit.toque) or (comum and comum.toque),
		segurarInicio = (doKit and doKit.segurarInicio) or (comum and comum.segurarInicio),
		segurarFim = (doKit and doKit.segurarFim) or (comum and comum.segurarFim),
	}
end

local function criarCtx(jogador: Player, est: EstadoJogador, tecla: string, token: number?): Tipos.Ctx?
	local personagem = est.personagem
	if not personagem then
		return nil
	end
	local raiz = Alvos.raiz(personagem)
	local humanoid = Alvos.humanoid(personagem)
	if not raiz or not humanoid then
		return nil
	end
	local tokenPersonagem = est.token
	local escala = personagem:GetAttribute("Escala")
	local dados = est.compartilhado.dados
	local anteriorTecla, anteriorEm = dados.anteriorTecla, dados.anteriorEm
	local ctx: Tipos.Ctx = {
		jogador = jogador,
		personagem = personagem,
		raiz = raiz,
		humanoid = humanoid,
		id = est.id,
		tecla = tecla,
		def = est.defs[tecla] or {},
		escala = if typeof(escala) == "number" then escala else 1,
		estado = est.compartilhado,
		mira = function()
			return est.mira
		end,
		segurando = function()
			local s = est.segurando[tecla]
			return token ~= nil
				and s ~= nil
				and s.token == token
				and est.token == tokenPersonagem
				and Alvos.vivo(personagem)
				and not Status.atordoado(personagem)
		end,
		mao = function()
			local m = personagem:FindFirstChild("RightHand") :: BasePart?
			return if m then m.Position else raiz.Position + raiz.CFrame.LookVector * 1.5
		end,
		peito = function()
			local t = personagem:FindFirstChild("UpperTorso") :: BasePart?
			return if t then t.Position else raiz.Position + Vector3.new(0, 1, 0)
		end,
		frente = function()
			local d = (est.mira - raiz.Position) * Vector3.new(1, 0, 1)
			return if d.Magnitude > 0.05 then d.Unit else raiz.CFrame.LookVector
		end,
		depois = function(t: string, janela: number?)
			return anteriorTecla == t
				and typeof(anteriorEm) == "number"
				and relogio() - anteriorEm <= (janela or Balanceamento.COMBO.janelaSequencia)
		end,
		anunciar = function(nome: string)
			Remotos.ComboNome:FireClient(jogador, nome)
		end,
	}
	return ctx
end

-- Confere e gasta carga/especial. Devolve false se não pode usar agora.
-- Fase 4 do Soberano (e outros efeitos futuros) deixam as recargas mais rápidas.
local function multRecarga(est: EstadoJogador): number
	local m = est.personagem and est.personagem:GetAttribute("MultRecarga")
	return if typeof(m) == "number" then m else 1
end

local function podeUsar(jogador: Player, est: EstadoJogador, tecla: string): boolean
	local personagem = est.personagem
	if not personagem or not Alvos.vivo(personagem) or jogador.Character ~= personagem then
		return false
	end
	-- sem personagem escolhido (lobby) não tem combate
	if not est.id then
		return false
	end
	if Status.atordoado(personagem) then
		return false
	end
	-- bloqueando não ataca
	if personagem:GetAttribute("Bloqueando") == true then
		return false
	end
	local def = est.defs[tecla]
	if not def then
		return false
	end
	if def.requer and personagem:GetAttribute(def.requer) == nil then
		Remotos.Aviso:FireClient(jogador, def.semRequisito or ("Você ainda não pode usar " .. def.nome))
		return false
	end
	if def.joia and not temJoia(personagem, def.joia) then
		Remotos.Aviso:FireClient(jogador, "Você ainda não tem a " .. def.nome)
		return false
	end
	if def.especial then
		local e = jogador:GetAttribute("Especial")
		if typeof(e) ~= "number" or e < 100 then
			return false
		end
	end
	if tecla == "Clique" then
		local intervalo = Balanceamento.funcao(est.id).intervalo * multRecarga(est)
		local ultimo = est.compartilhado.dados.cliqueEm
		if typeof(ultimo) == "number" and relogio() - ultimo < intervalo then
			return false
		end
		return true
	end
	if (est.cargas[tecla] or 0) <= 0 then
		return false
	end
	return true
end

local function gastar(jogador: Player, est: EstadoJogador, tecla: string)
	local def = est.defs[tecla]
	if tecla == "Clique" then
		return
	end
	if def.especial then
		jogador:SetAttribute("Especial", 0)
	end
	if def.recarga and def.recarga > 0 then
		local max = def.cargas or 1
		local antes = est.cargas[tecla] or max
		est.cargas[tecla] = antes - 1
		if antes >= max or not est.proxima[tecla] then
			local mult = multRecarga(est)
			est.proxima[tecla] = relogio() + def.recarga * mult
		end
	end
	publicar(jogador, est, tecla)
end

local proximoToken = 0

local function terminarSegurar(jogador: Player, est: EstadoJogador, tecla: string, token: number)
	local s = est.segurando[tecla]
	if not s or s.token ~= token then
		return
	end
	local tempo = relogio() - s.inicio
	local ctx = criarCtx(jogador, est, tecla, token)
	est.segurando[tecla] = nil
	local acao = acaoDe(est, tecla)
	if ctx and acao.segurarFim and Alvos.vivo(est.personagem) then
		task.spawn(acao.segurarFim, ctx, tempo)
	end
end

local function aoPedirGolpe(jogador: Player, tecla: any, fase: any, mira: any)
	local est = estados[jogador]
	if not est or typeof(tecla) ~= "string" or not TECLAS_VALIDAS[tecla] then
		return
	end
	if typeof(fase) ~= "string" then
		return
	end
	if typeof(mira) == "Vector3" and mira.Magnitude < 1e6 and mira == mira then
		est.mira = mira
	end

	if fase == "fim" then
		local s = est.segurando[tecla]
		if s then
			terminarSegurar(jogador, est, tecla, s.token)
			Remotos.Animar:FireAllClients(est.personagem, tecla, "fim")
		end
		return
	end

	local acao = acaoDe(est, tecla)
	local def = est.defs[tecla]
	local querSegurar = fase == "inicio"
		and def ~= nil
		and def.segurar ~= nil
		and (acao.segurarInicio ~= nil or acao.segurarFim ~= nil)
	if fase == "inicio" and not querSegurar then
		fase = "toque"
	end
	if fase ~= "toque" and fase ~= "inicio" then
		return
	end
	if est.segurando[tecla] or est.ocupado[tecla] then
		return
	end
	if not podeUsar(jogador, est, tecla) then
		return
	end
	gastar(jogador, est, tecla)
	Remotos.Animar:FireAllClients(est.personagem, tecla, fase)
	-- guarda a sequência de teclas para os combos
	local dados = est.compartilhado.dados
	dados.anteriorTecla, dados.anteriorEm = dados.ultimaTecla, dados.ultimaEm
	dados.ultimaTecla, dados.ultimaEm = tecla, relogio()

	if fase == "toque" then
		local ctx = criarCtx(jogador, est, tecla, nil)
		if ctx and acao.toque then
			est.ocupado[tecla] = true
			if tecla == "Clique" then
				est.compartilhado.dados.cliqueEm = relogio()
			end
			task.spawn(function()
				local ok, erro = pcall(acao.toque :: any, ctx)
				if not ok then
					warn("Combate: erro no golpe " .. tecla .. ": " .. tostring(erro))
				end
				est.ocupado[tecla] = nil
			end)
		end
		return
	end

	-- começou a segurar
	proximoToken += 1
	local token = proximoToken
	est.segurando[tecla] = { token = token, inicio = relogio() }
	local ctx = criarCtx(jogador, est, tecla, token)
	if ctx and acao.segurarInicio then
		task.spawn(acao.segurarInicio, ctx)
	end
	local max = (def and def.segurarMax) or 2
	task.delay(max, function()
		local s = est.segurando[tecla]
		if s and s.token == token then
			Remotos.Animar:FireAllClients(est.personagem, tecla, "fim")
		end
		terminarSegurar(jogador, est, tecla, token)
	end)
end

Remotos.Golpe.OnServerEvent:Connect(aoPedirGolpe)

-- O Campo de Treino zera as recargas pelo botão "Zerar recargas".
local zerar = Instance.new("BindableEvent")
zerar.Name = "ZerarRecargas"
zerar.Event:Connect(function(jogador: Player)
	local est = estados[jogador]
	if not est then
		return
	end
	for tecla, def in pairs(est.defs) do
		est.cargas[tecla] = def.cargas or 1
		est.proxima[tecla] = nil
		publicar(jogador, est, tecla)
	end
end)
zerar.Parent = script.Parent

Remotos.Mira.OnServerEvent:Connect(function(jogador: Player, mira: any)
	local est = estados[jogador]
	if est and typeof(mira) == "Vector3" and mira.Magnitude < 1e6 and mira == mira then
		est.mira = mira
	end
end)

-- Recarga das cargas e enchimento automático do especial.
RunService.Heartbeat:Connect(function(dt)
	local t = relogio()
	for jogador, est in pairs(estados) do
		for tecla, def in pairs(est.defs) do
			local max = def.cargas or 1
			local prox = est.proxima[tecla]
			if prox and t >= prox and (est.cargas[tecla] or max) < max then
				est.cargas[tecla] = (est.cargas[tecla] or 0) + 1
				if est.cargas[tecla] < max then
					est.proxima[tecla] = t + def.recarga
				else
					est.proxima[tecla] = nil
				end
				publicar(jogador, est, tecla)
			end
		end
		local p = Balanceamento.personagem(est.id)
		if p.tempoEspecial and est.personagem and Alvos.vivo(est.personagem) then
			local e = jogador:GetAttribute("Especial")
			if typeof(e) == "number" and e < 100 then
				jogador:SetAttribute("Especial", math.min(100, e + 100 / p.tempoEspecial * dt))
			end
		end
	end
end)

-- Jogadores -------------------------------------------------------------------------

local function aoEntrar(jogador: Player)
	local est: EstadoJogador = {
		personagem = nil,
		id = nil,
		kit = {},
		defs = {},
		cargas = {},
		proxima = {},
		segurando = {},
		ocupado = {},
		mira = Vector3.zero,
		compartilhado = { combo = 0, ultimoClique = 0, dados = {} },
		token = 0,
	}
	estados[jogador] = est

	local conexaoId: RBXScriptConnection? = nil
	local function aoTrocarPersonagem()
		if conexaoId then
			conexaoId:Disconnect()
			conexaoId = nil
		end
		local c = jogador.Character
		if not c then
			return
		end
		task.defer(configurar, jogador, c)
		conexaoId = c:GetAttributeChangedSignal("PersonagemId"):Connect(function()
			configurar(jogador, c)
		end)
	end
	jogador:GetPropertyChangedSignal("Character"):Connect(aoTrocarPersonagem)
	aoTrocarPersonagem()
end

Players.PlayerAdded:Connect(aoEntrar)
for _, p in ipairs(Players:GetPlayers()) do
	aoEntrar(p)
end
Players.PlayerRemoving:Connect(function(p)
	estados[p] = nil
end)

-- joias que caem quando o portador morre (o Titã vai pegar)
require(script.Parent.Joias).iniciar()
-- Ritual Arcano e Coroação do Soberano (vitória do vilão)
require(script.Parent.Ritual).iniciar()
