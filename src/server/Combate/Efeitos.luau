--!strict
-- Peças visuais e mecânicas reaproveitadas por todos os golpes:
-- projéteis (retos ou teleguiados), feixes, explosões, áreas no chão, empurrões e teleporte.

local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Alvos = require(script.Parent.Alvos)
local Remotos = require(script.Parent.Remotos)

local Efeitos = {}

local pasta = Alvos.pastaEfeitos

local function peca(nome: string, tamanho: Vector3, cor: Color3, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = nome
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = cor
	p.Size = tamanho
	if forma then
		p.Shape = forma
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end
Efeitos.peca = peca

local function sumir(p: BasePart, tempo: number, crescer: Vector3?)
	local alvo: { [string]: any } = { Transparency = 1 }
	if crescer then
		alvo.Size = crescer
	end
	TweenService:Create(p, TweenInfo.new(tempo, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), alvo):Play()
	Debris:AddItem(p, tempo + 0.05)
end
Efeitos.sumir = sumir

-- Visuais ------------------------------------------------------------------------------

-- Esfera que cresce e some (explosões, impactos).
function Efeitos.explosao(pos: Vector3, raio: number, cor: Color3, tempo: number?)
	local p = peca("Explosao", Vector3.one * raio * 0.4, cor, Enum.PartType.Ball)
	p.Transparency = 0.2
	p.CFrame = CFrame.new(pos)
	p.Parent = pasta
	sumir(p, tempo or 0.35, Vector3.one * raio * 2)
end

-- Raio visual de A até B por um instante.
function Efeitos.feixe(de: Vector3, ate: Vector3, cor: Color3, largura: number, tempo: number): Part
	local dist = (ate - de).Magnitude
	local p = peca("Feixe", Vector3.new(largura, largura, math.max(dist, 0.1)), cor)
	p.CFrame = CFrame.lookAt((de + ate) / 2, ate)
	p.Transparency = 0.1
	p.Parent = pasta
	sumir(p, tempo, Vector3.new(largura * 0.2, largura * 0.2, math.max(dist, 0.1)))
	return p
end

-- Feixe que fica ligado e é atualizado a cada pulso (raios contínuos).
export type FeixeVivo = { mover: (de: Vector3, ate: Vector3) -> (), apagar: () -> () }

function Efeitos.feixeVivo(cor: Color3, largura: number): FeixeVivo
	local nucleo = peca("FeixeVivo", Vector3.new(largura * 0.45, largura * 0.45, 1), Color3.new(1, 1, 1))
	local brilho = peca("FeixeBrilho", Vector3.new(largura, largura, 1), cor)
	brilho.Transparency = 0.45
	nucleo.Parent = pasta
	brilho.Parent = pasta
	return {
		mover = function(de: Vector3, ate: Vector3)
			local dist = math.max((ate - de).Magnitude, 0.1)
			local cf = CFrame.lookAt((de + ate) / 2, ate)
			nucleo.Size = Vector3.new(nucleo.Size.X, nucleo.Size.Y, dist)
			brilho.Size = Vector3.new(brilho.Size.X, brilho.Size.Y, dist)
			nucleo.CFrame = cf
			brilho.CFrame = cf
		end,
		apagar = function()
			sumir(nucleo, 0.15)
			sumir(brilho, 0.15)
		end,
	}
end

-- Círculo achatado no chão (áreas, marcas de alvo, portais).
function Efeitos.circulo(pos: Vector3, raio: number, cor: Color3, tempo: number, transparencia: number?): Part
	local p = peca("Circulo", Vector3.new(0.3, raio * 2, raio * 2), cor, Enum.PartType.Cylinder)
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	p.Transparency = transparencia or 0.55
	p.Parent = pasta
	task.delay(math.max(tempo - 0.3, 0), function()
		if p.Parent then
			sumir(p, 0.3)
		end
	end)
	return p
end

-- Golpe corpo a corpo: um arco rápido na frente do personagem.
function Efeitos.corte(cf: CFrame, tamanho: Vector3, cor: Color3)
	local p = peca("Corte", Vector3.new(tamanho.X, 0.25, tamanho.Z * 0.6), cor)
	p.CFrame = cf
	p.Transparency = 0.35
	p.Parent = pasta
	sumir(p, 0.18, Vector3.new(tamanho.X * 1.2, 0.1, tamanho.Z * 0.9))
end

-- Mecânicas ---------------------------------------------------------------------------

-- Empurra um personagem. Jogadores recebem pelo cliente (a física do boneco é dele);
-- bots e bonecos recebem direto no servidor.
function Efeitos.impulso(alvo: Model, velocidade: Vector3, duracao: number)
	local jogador = Alvos.jogadorDe(alvo)
	if jogador then
		Remotos.Impulso:FireClient(jogador, velocidade, duracao)
		return
	end
	local r = Alvos.raiz(alvo)
	if r and not r.Anchored then
		r.AssemblyLinearVelocity = velocidade
	end
end

-- Ponto seguro na direção da mira: não atravessa parede e respeita o alcance.
function Efeitos.destinoSeguro(personagem: Model, de: Vector3, para: Vector3, alcance: number): Vector3
	local dir = para - de
	local dist = math.min(dir.Magnitude, alcance)
	if dist < 0.5 then
		return de
	end
	dir = dir.Unit
	local params = Alvos.parametros({ personagem })
	local bate = workspace:Raycast(de, dir * dist, params)
	local fim = if bate then bate.Position - dir * 3 else de + dir * dist
	-- procura o chão embaixo para não ficar enterrado
	local chao = workspace:Raycast(fim + Vector3.new(0, 4, 0), Vector3.new(0, -12, 0), params)
	if chao then
		local r = Alvos.raiz(personagem)
		local h = Alvos.humanoid(personagem)
		local alturaRaiz = if r and h then h.HipHeight + r.Size.Y / 2 else 3
		fim = Vector3.new(fim.X, math.max(fim.Y, chao.Position.Y + alturaRaiz), fim.Z)
	end
	return fim
end

-- Teleporta mantendo para onde o personagem olha.
function Efeitos.teleportar(personagem: Model, destino: Vector3, olharPara: Vector3?)
	local r = Alvos.raiz(personagem)
	if not r then
		return
	end
	local frente = if olharPara then (olharPara - destino) * Vector3.new(1, 0, 1) else r.CFrame.LookVector
	if frente.Magnitude < 0.01 then
		frente = r.CFrame.LookVector
	end
	personagem:PivotTo(CFrame.lookAt(destino, destino + frente.Unit))
	r.AssemblyLinearVelocity = Vector3.zero
end

-- Projéteis ---------------------------------------------------------------------------

export type Projetil = {
	dono: Model,
	origem: Vector3,
	direcao: Vector3,
	velocidade: number,
	alcance: number,
	raio: number?, -- grossura para acertar
	cor: Color3,
	tamanho: Vector3?,
	alvo: Model?, -- teleguiado: persegue esse alvo
	curva: number?, -- quanto vira por segundo quando teleguiado (radianos)
	aoAcertar: (alvo: Model?, pos: Vector3) -> (),
}

function Efeitos.projetil(def: Projetil)
	local tamanho = def.tamanho or Vector3.new(0.8, 0.8, 2.2)
	local corpo = peca("Projetil", tamanho, def.cor)
	local params = Alvos.parametros({ def.dono })
	local pos = def.origem
	local dir = if def.direcao.Magnitude > 0 then def.direcao.Unit else Vector3.zAxis
	local andado = 0
	local raio = def.raio or 1
	corpo.CFrame = CFrame.lookAt(pos, pos + dir)
	corpo.Parent = pasta

	local conexao: RBXScriptConnection
	local function terminar(alvo: Model?, onde: Vector3)
		conexao:Disconnect()
		corpo:Destroy()
		def.aoAcertar(alvo, onde)
	end

	conexao = RunService.Heartbeat:Connect(function(dt)
		-- teleguiado: vira aos poucos em direção ao alvo
		if def.alvo and Alvos.vivo(def.alvo) then
			local r = Alvos.raiz(def.alvo)
			if r then
				local desejada = (r.Position - pos).Unit
				local curva = (def.curva or 4) * dt
				local ang = math.acos(math.clamp(dir:Dot(desejada), -1, 1))
				if ang <= curva then
					dir = desejada
				else
					dir = (dir:Lerp(desejada, curva / ang)).Unit
				end
			end
		end

		local passo = def.velocidade * dt
		local bate = workspace:Spherecast(pos, raio, dir * passo, params)
		if bate then
			local quem = Alvos.personagemDe(bate.Instance)
			if quem and not Alvos.inimigos(def.dono, quem) then
				-- atravessa aliados: pula este passo
				pos += dir * passo
			else
				terminar(quem, bate.Position)
				return
			end
		else
			pos += dir * passo
		end
		andado += passo
		corpo.CFrame = CFrame.lookAt(pos, pos + dir)
		if andado >= def.alcance then
			terminar(nil, pos)
		end
	end)
end

-- Raio instantâneo: devolve o primeiro inimigo atingido e onde parou.
function Efeitos.raio(dono: Model, de: Vector3, para: Vector3, alcance: number, grossura: number?): (Model?, Vector3)
	local dir = para - de
	if dir.Magnitude < 0.01 then
		dir = Vector3.zAxis
	end
	dir = dir.Unit
	local ignorar: { Instance } = { dono }
	local params = Alvos.parametros(ignorar)
	for _ = 1, 6 do
		local bate = workspace:Spherecast(de, grossura or 0.6, dir * alcance, params)
		if not bate then
			return nil, de + dir * alcance
		end
		local quem = Alvos.personagemDe(bate.Instance)
		if quem and not Alvos.inimigos(dono, quem) then
			table.insert(ignorar, quem)
			params = Alvos.parametros(ignorar)
		else
			return quem, bate.Position
		end
	end
	return nil, de + dir * alcance
end

return Efeitos
