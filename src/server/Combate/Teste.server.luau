--!strict
-- Ferramentas de teste. Só funcionam dentro do Roblox Studio.
--
-- Comandos no chat:
--   /heroi <Id>        vira o personagem (ex.: /heroi ForjaSolar, /heroi Tita, /heroi Cronomante)
--   /lado vilao|heroi  força o lado (para testar herói contra herói)
--   /especial          enche a barra do especial
--   /curar             volta para a vida cheia
--   /contagem <seg>    liga a contagem "VILÃO CHEGA EM" no topo da tela
--   /joias tudo        dá as 6 joias ao Titã
--   /boneco            cria os bonecos de treino na sua frente
--   /roubar <Id>       Soberano: rouba o poder do herói (ex.: /roubar Cronomante)
--   /vida <0-100>      põe sua vida nessa porcentagem (testa as fases do Soberano)
--
-- O Campo de Treino (botão no lobby) já tem bonecos; /boneco cria dois na sua frente.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")

if not RunService:IsStudio() then
	return
end

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Alvos = require(script.Parent.Alvos)
local Remotos = require(script.Parent.Remotos)

local Bonecos = require(script.Parent.Bonecos)
local Escolha = require(script.Parent.Escolha)

local function criarBonecos(cf: CFrame)
	for _, nome in ipairs({ "Boneco", "Boneco Herói" }) do
		local antigo = workspace:FindFirstChild(nome)
		if antigo then
			antigo:Destroy()
		end
	end
	local frente = cf * CFrame.new(0, -3, -14)
	Bonecos.criar("Boneco", "Boneco", Color3.fromRGB(180, 60, 60), frente * CFrame.new(-5, 0, 0) * CFrame.Angles(0, math.pi, 0))
	Bonecos.criar(
		"Boneco Herói",
		"Heroi",
		Color3.fromRGB(60, 120, 200),
		frente * CFrame.new(5, 0, 0) * CFrame.Angles(0, math.pi, 0)
	)
end

-- Comandos ------------------------------------------------------------------------------

local function comando(alias: string, aoUsar: (jogador: Player, args: { string }) -> ())
	local c = Instance.new("TextChatCommand")
	c.Name = "Teste" .. alias
	c.PrimaryAlias = "/" .. alias
	c.Parent = TextChatService
	c.Triggered:Connect(function(fonte: TextSource, mensagem: string)
		local jogador = Players:GetPlayerByUserId(fonte.UserId)
		if not jogador then
			return
		end
		local partes = string.split(mensagem, " ")
		table.remove(partes, 1)
		aoUsar(jogador, partes)
	end)
end

local function avisar(jogador: Player, texto: string)
	Remotos.Aviso:FireClient(jogador, texto)
end

comando("heroi", function(jogador, args)
	local pedido = args[1]
	if not pedido then
		avisar(jogador, "Use /heroi <Id>, ex.: /heroi ForjaSolar")
		return
	end
	-- aceita sem diferença de maiúsculas
	local id: string? = nil
	for nome in pairs(Balanceamento.PERSONAGENS) do
		if string.lower(nome) == string.lower(pedido) then
			id = nome
		end
	end
	if not id then
		avisar(jogador, "Personagem não existe: " .. pedido)
		return
	end
	jogador:SetAttribute("LadoForcado", nil)
	if Escolha.aplicar(jogador, id, nil) then
		avisar(jogador, "Agora você é " .. id)
	else
		avisar(jogador, id .. " (avatar normal: importe o .fbx em ServerStorage.ModelosPersonagens para ver o modelo)")
	end
end)

comando("lado", function(jogador, args)
	local lado = if args[1] == "vilao" then "Vilao" elseif args[1] == "heroi" then "Heroi" else nil
	jogador:SetAttribute("LadoForcado", lado)
	if jogador.Character and lado then
		jogador.Character:SetAttribute("Lado", lado)
	end
	avisar(jogador, "Lado: " .. tostring(lado or "automático"))
end)

comando("especial", function(jogador)
	jogador:SetAttribute("Especial", 100)
end)

comando("curar", function(jogador)
	local c = jogador.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h then
		h.Health = h.MaxHealth
	end
	if c then
		c:SetAttribute("Propulsores", Balanceamento.VOO.propulsores)
		c:SetAttribute("Esgotado", nil)
	end
end)

comando("contagem", function(_jogador, args)
	local seg = tonumber(args[1]) or 30
	ReplicatedStorage:SetAttribute("VilaoChegaEm", workspace:GetServerTimeNow() + seg)
end)

comando("joias", function(jogador, _args)
	local c = jogador.Character
	if c then
		local todas = {}
		for _, j in ipairs(Balanceamento.JOIAS) do
			table.insert(todas, j.id)
		end
		c:SetAttribute("Joias", table.concat(todas, ","))
	end
end)

comando("roubar", function(jogador, args)
	local c = jogador.Character
	local id = args[1]
	if not c or not id then
		return
	end
	c:SetAttribute("PoderRoubado", id)
	local defR = Balanceamento.kit(id).R
	c:SetAttribute("PoderRoubadoNome", if defR then defR.nome else "Rajada de " .. id)
	if id == "Cronomante" then
		c:SetAttribute("FeiticeiroSupremo", true)
	end
end)

comando("vida", function(jogador, args)
	local c = jogador.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local pct = tonumber(args[1])
	if h and pct then
		h.Health = h.MaxHealth * math.clamp(pct, 1, 100) / 100
	end
end)

comando("boneco", function(jogador)
	local c = jogador.Character
	local r = c and Alvos.raiz(c)
	if r then
		criarBonecos(r.CFrame)
	end
end)
