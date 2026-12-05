--!strict
-- Invisível: some (ou some um aliado), cúpula de força que protege o time e a Explosão de força.

local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Visual = require(script.Parent.Visual)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local AZUL = Color3.fromRGB(150, 200, 255)

local Kit: Tipos.Kit = {}

local function invisivel(alvo: Model, d: { [string]: any })
	Visual.sumir(alvo, d.duracao, 0.85)
	Dano.reducao(alvo, d.reducao, d.duracao)
	local r = Alvos.raiz(alvo)
	if r then
		Efeitos.explosao(r.Position, 3, AZUL, 0.3)
	end
end

-- Q: Invisível (toque: em si) / Aliado invisível (segurar) --------------------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		Sons.tocar("teleporte", ctx.raiz, 0.4)
		invisivel(ctx.personagem, d)
		-- COMBO "BOLHA": quem está dentro da cúpula some junto
		local cupula = ctx.estado.dados.cupula :: { centro: Vector3, raio: number, ate: number }?
		if ctx.depois("E", 3) and cupula and os.clock() < cupula.ate then
			ctx.anunciar("BOLHA")
			for _, a in ipairs(Alvos.naEsfera(cupula.centro, cupula.raio, ctx.personagem, "aliados")) do
				if a ~= ctx.personagem then
					invisivel(a, d)
				end
			end
		end
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		local aliado = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem, "aliados")
		aliado = aliado or ctx.personagem
		Sons.tocar("teleporte", ctx.raiz, 0.4)
		invisivel(aliado, d)
		if aliado ~= ctx.personagem then
			Dano.escudo(aliado, d.escudoAliado, d.duracao, AZUL)
		end
	end,
}

-- E: Cúpula (toque) / Cúpula grande (segurar): protege aliados e expulsa inimigos ---------

local function cupula(ctx: Tipos.Ctx, raio: number, duracao: number)
	local d = ctx.def
	local centro = ctx.raiz.Position
	local bolha = Efeitos.peca("Cupula", Vector3.one * raio * 2, AZUL)
	bolha.Shape = Enum.PartType.Ball
	bolha.Material = Enum.Material.ForceField
	bolha.Transparency = 0.3
	bolha.CFrame = CFrame.new(centro)
	bolha.Parent = Alvos.pastaEfeitos
	Sons.tocar("escudo", centro)
	ctx.estado.dados.cupula = { centro = centro, raio = raio, ate = os.clock() + duracao }
	-- COMBO "ATAQUE FANTASMA": saiu da invisibilidade criando a cúpula
	local fantasma = ctx.depois("Q", 4) and Visual.sumido(ctx.personagem)
	if fantasma then
		ctx.anunciar("ATAQUE FANTASMA")
	end
	-- empurra quem estava dentro, uma vez
	for _, a in ipairs(Alvos.naEsfera(centro, raio, ctx.personagem)) do
		local r = Alvos.raiz(a) :: BasePart
		local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
		local dir = if fora.Magnitude > 0.1 then fora.Unit else ctx.frente()
		Efeitos.impulso(a, dir * d.empurrao + Vector3.new(0, 20, 0), 0.2)
		if fantasma then
			Dano.aplicar(ctx.personagem, a, 20)
		end
	end
	local fim = os.clock() + duracao
	local proximo = 0
	local con: RBXScriptConnection
	con = RunService.Heartbeat:Connect(function()
		local t = os.clock()
		if t >= fim then
			con:Disconnect()
			bolha:Destroy()
			return
		end
		if t < proximo then
			return
		end
		proximo = t + 0.25
		for _, a in ipairs(Alvos.naEsfera(centro, raio, ctx.personagem, "aliados")) do
			Dano.reducao(a, d.reducao, 0.35)
		end
	end)
end

Kit.E = {
	toque = function(ctx)
		cupula(ctx, ctx.def.raio, ctx.def.duracao)
	end,
	segurarFim = function(ctx)
		cupula(ctx, ctx.def.raioGrande, ctx.def.duracaoGrande)
	end,
}

-- R: Explosão de força (especial): onda que joga os inimigos longe e protege o time ------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local centro = ctx.raiz.Position
		Visual.voltar(ctx.personagem)
		Sons.tocar("explosao", centro)
		Efeitos.explosao(centro, d.raio, AZUL, 0.5)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.dano)
			Status.aplicar(a, "atordoado", d.atordoa)
			local r = Alvos.raiz(a) :: BasePart
			local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
			local dir = if fora.Magnitude > 0.1 then fora.Unit else ctx.frente()
			Efeitos.impulso(a, dir * d.empurrao + Vector3.new(0, 35, 0), 0.2)
		end
		for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem, "aliados")) do
			Dano.escudo(a, d.escudo, 5, AZUL)
		end
		local eu = ctx.personagem
		local tem = false
		for _, a in ipairs(Alvos.naEsfera(centro, d.raio, eu, "aliados")) do
			tem = tem or a == eu
		end
		if not tem then
			Dano.escudo(eu, d.escudo, 5, AZUL)
		end
	end,
}

return Kit
