--!strict
-- Asa Estelar: mergulho com as asas, escudo de asas e o Drone de apoio.

local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local CINZA = Color3.fromRGB(190, 195, 205)
local VERMELHO = Color3.fromRGB(220, 60, 60)
local AZUL = Color3.fromRGB(140, 210, 255)
local VERDE = Color3.fromRGB(110, 255, 140)

local Kit: Tipos.Kit = {}

-- quem está na área da chegada ou no caminho do voo (o corpo de alvos grandes
-- para o voo antes do centro deles)
local function atingidosNoVoo(dono: Model, inicio: Vector3, fim: Vector3, raio: number): { Model }
	local lista = Alvos.naEsfera(fim, raio, dono)
	local ja: { [Model]: boolean } = {}
	for _, a in ipairs(lista) do
		ja[a] = true
	end
	local dir = fim - inicio
	local alem = if dir.Magnitude > 0.1 then fim + dir.Unit * 4 else fim
	for _, a in ipairs(Alvos.naLinha(inicio, alem, raio * 0.8, dono)) do
		if not ja[a] then
			ja[a] = true
			table.insert(lista, a)
		end
	end
	return lista
end

local function temEscudo(m: Model): boolean
	local e = m:GetAttribute("Escudo")
	return typeof(e) == "number" and e > 0
end

-- Q: Mergulho (toque) / Carregado (segurar) -------------------------------------------------

local function mergulho(ctx: Tipos.Ctx, dano: number, raio: number)
	local d = ctx.def
	local atordoa = 0
	-- COMBO "ASAS DE AÇO": mergulhou com o escudo de asas ligado
	if ctx.depois("E", 4) and temEscudo(ctx.personagem) then
		ctx.anunciar("ASAS DE AÇO")
		atordoa = 0.8
	end
	local inicio = ctx.raiz.Position
	local dir = (ctx.mira() - inicio)
	dir = if dir.Magnitude > 0.1 then dir.Unit else ctx.frente()
	Sons.tocar("golpe_ar", ctx.raiz)
	Efeitos.impulso(ctx.personagem, dir * d.forca, 0.28)
	task.wait(0.3)
	if not Alvos.vivo(ctx.personagem) then
		return
	end
	local pos = ctx.raiz.Position
	Efeitos.feixe(inicio, pos, CINZA, 0.6, 0.3)
	Efeitos.explosao(pos, raio, VERMELHO, 0.3)
	Sons.tocar("soco_pesado", pos)
	for _, a in ipairs(atingidosNoVoo(ctx.personagem, inicio, pos, raio)) do
		Dano.aplicar(ctx.personagem, a, dano)
		if atordoa > 0 then
			Status.aplicar(a, "atordoado", atordoa)
		end
	end
end

Kit.Q = {
	toque = function(ctx)
		mergulho(ctx, ctx.def.dano, ctx.def.raio)
	end,
	segurarFim = function(ctx, tempo)
		local d = ctx.def
		local carga = math.clamp(tempo / d.segurarMax, 0, 1)
		mergulho(ctx, d.dano + d.danoExtra * carga, d.raio + (d.raioCarregado - d.raio) * carga)
	end,
}

-- E: Escudo de asas (toque) / Proteger aliado (segurar: voa até ele e dá o escudo) ---------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		Dano.escudo(ctx.personagem, d.escudo, d.duracao, AZUL)
		-- COMBO "COBERTURA": logo depois do mergulho, cobre o time em volta
		if ctx.depois("Q", 2) then
			ctx.anunciar("COBERTURA")
			Efeitos.circulo(ctx.raiz.Position - Vector3.new(0, 2.5, 0), d.raioCobertura, AZUL, 0.6, 0.4)
			for _, a in ipairs(Alvos.naEsfera(ctx.raiz.Position, d.raioCobertura, ctx.personagem, "aliados")) do
				if a ~= ctx.personagem then
					Dano.escudo(a, d.escudo * 0.6, d.duracao, AZUL)
				end
			end
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local aliado = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcanceAliado, ctx.personagem, "aliados")
		if not aliado then
			Dano.escudo(ctx.personagem, d.escudo, d.duracao, AZUL)
			return
		end
		local r = Alvos.raiz(aliado) :: BasePart
		local destino = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, r.Position, d.alcanceAliado)
		local inicio = ctx.raiz.Position
		Efeitos.teleportar(ctx.personagem, destino - (destino - inicio).Unit * 3, r.Position)
		Efeitos.feixe(inicio, destino, CINZA, 0.5, 0.3)
		Sons.tocar("golpe_ar", destino)
		Dano.escudo(aliado, d.escudo, d.duracao, AZUL)
		Dano.escudo(ctx.personagem, d.escudo * 0.5, d.duracao, AZUL)
	end,
}

-- R: Drone (especial): acompanha a Asa, atira no inimigo mais perto e cura o time ----------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local drone = Efeitos.peca("Drone", Vector3.new(1.6, 0.6, 1.6), CINZA)
		drone.Material = Enum.Material.Metal
		local luz = Efeitos.peca("DroneLuz", Vector3.new(0.5, 0.3, 0.5), VERMELHO)
		drone.Parent = Alvos.pastaEfeitos
		luz.Parent = Alvos.pastaEfeitos
		Sons.tocar("missil", ctx.raiz, 0.5)
		local fim = os.clock() + d.duracao
		local proximoTiro, proximaCura = 0, 0
		local giro = 0
		local con: RBXScriptConnection
		con = RunService.Heartbeat:Connect(function(dt)
			if os.clock() >= fim or not Alvos.vivo(ctx.personagem) then
				con:Disconnect()
				Efeitos.explosao(drone.Position, 2, CINZA, 0.25)
				drone:Destroy()
				luz:Destroy()
				return
			end
			giro += dt * 2
			local pos = ctx.raiz.Position + Vector3.new(math.cos(giro) * 3, 5, math.sin(giro) * 3)
			drone.CFrame = CFrame.new(pos) * CFrame.Angles(0, giro * 3, 0)
			luz.CFrame = drone.CFrame * CFrame.new(0, -0.4, 0)
			local t = os.clock()
			if t >= proximoTiro then
				proximoTiro = t + d.intervaloTiro
				local alvo: Model? = nil
				local melhor = d.alcance
				for _, m in ipairs(Alvos.naEsfera(pos, d.alcance, ctx.personagem)) do
					local r = Alvos.raiz(m)
					if r and (r.Position - pos).Magnitude < melhor then
						alvo, melhor = m, (r.Position - pos).Magnitude
					end
				end
				if alvo then
					local r = Alvos.raiz(alvo) :: BasePart
					Efeitos.feixe(pos, r.Position, VERMELHO, 0.25, 0.12)
					Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true, semCombo = true })
				end
			end
			if t >= proximaCura then
				proximaCura = t + 1
				for _, a in ipairs(Alvos.naEsfera(ctx.raiz.Position, d.raioCura, ctx.personagem, "aliados")) do
					Dano.curarAos(a, d.cura)
				end
				Efeitos.circulo(ctx.raiz.Position - Vector3.new(0, 2.5, 0), d.raioCura, VERDE, 0.4, 0.7)
			end
		end)
	end,
}

return Kit
