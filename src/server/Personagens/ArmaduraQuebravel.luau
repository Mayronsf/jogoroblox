--!strict
-- Sistema de armadura quebrável por estágio de vida (75%, 50%, 25% HP).
-- Quando o personagem perde vida, as placas daquele estágio (marcadas com o atributo
-- NivelDano = 1, 2 ou 3) se soltam fisicamente e voam girando com faíscas.
-- Se o personagem se curar acima do limite (e regenerar = true), as placas voltam.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local ArmaduraQuebravel = {}

local LIMITES: { [number]: number } = {
	[1] = 0.75, -- dano leve: abaixo de 75% de vida
	[2] = 0.50, -- dano médio: abaixo de 50% de vida
	[3] = 0.25, -- dano crítico: abaixo de 25% de vida (máscara / peitoral)
}

local TEMPO_DESTROCO = 4.5
local TEMPO_SUMIR = 0.8

local function emitirFaiscas(origem: BasePart)
	local att = Instance.new("Attachment")
	att.Parent = origem

	local emissor = Instance.new("ParticleEmitter")
	emissor.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 170)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 130, 35)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 40, 15)),
	})
	emissor.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22),
		NumberSequenceKeypoint.new(1, 0),
	})
	emissor.Lifetime = NumberRange.new(0.25, 0.55)
	emissor.Speed = NumberRange.new(6, 16)
	emissor.SpreadAngle = Vector2.new(180, 180)
	emissor.Drag = 4
	emissor.LightEmission = 1
	emissor.Rate = 0
	emissor.Parent = att
	emissor:Emit(10)

	Debris:AddItem(att, 1.0)
end

local function lancarDestroco(peca: BasePart, centroModelo: Vector3)
	local destroco = peca:Clone()
	destroco.Name = peca.Name .. "_Destroco"
	for _, filho in ipairs(destroco:GetChildren()) do
		if filho:IsA("WeldConstraint") or filho:IsA("JointInstance") then
			filho:Destroy()
		end
	end
	destroco.Transparency = 0
	destroco.Anchored = false
	destroco.CanCollide = true
	destroco.CanTouch = false
	destroco.CanQuery = false
	destroco.Massless = false
	destroco.CFrame = peca.CFrame
	destroco.Parent = workspace

	-- empurra o pedaço para fora do centro do personagem + um pouco para cima
	local direcao = peca.Position - centroModelo
	if direcao.Magnitude < 0.05 then
		direcao = Vector3.new(math.random() - 0.5, 0.6, math.random() - 0.5)
	end
	direcao = direcao.Unit

	local impulso = direcao * math.random(10, 18) + Vector3.new(0, math.random(6, 12), 0)
	destroco.AssemblyLinearVelocity = impulso
	destroco.AssemblyAngularVelocity = Vector3.new(
		math.random(-10, 10),
		math.random(-10, 10),
		math.random(-10, 10)
	)

	emitirFaiscas(destroco)

	task.delay(TEMPO_DESTROCO, function()
		if not destroco.Parent then
			return
		end
		local tween = TweenService:Create(
			destroco,
			TweenInfo.new(TEMPO_SUMIR, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Transparency = 1 }
		)
		tween:Play()
		tween.Completed:Once(function()
			if destroco.Parent then
				destroco:Destroy()
			end
		end)
	end)
end

export type Opcoes = {
	regenerar: boolean?,
}

function ArmaduraQuebravel.conectar(modelo: Model, opcoes: Opcoes?): RBXScriptConnection?
	local humanoid = modelo:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end

	local porNivel: { [number]: { BasePart } } = { [1] = {}, [2] = {}, [3] = {} }
	local marcasPorNivel: { [number]: { BasePart } } = { [1] = {}, [2] = {}, [3] = {} }
	local temAlguma = false
	for _, filho in ipairs(modelo:GetChildren()) do
		if filho:IsA("BasePart") then
			local nivel = filho:GetAttribute("NivelDano")
			if typeof(nivel) == "number" and porNivel[nivel] then
				table.insert(porNivel[nivel], filho)
				temAlguma = true
			end
			local marca = filho:GetAttribute("NivelMarca")
			if typeof(marca) == "number" and marcasPorNivel[marca] then
				table.insert(marcasPorNivel[marca], filho)
				temAlguma = true
			end
		end
	end

	if not temAlguma then
		return nil
	end

	local regenerar = if opcoes and opcoes.regenerar ~= nil then opcoes.regenerar else true
	local quebrados: { [number]: boolean } = { [1] = false, [2] = false, [3] = false }

	local function atualizar(vida: number)
		local maxVida = math.max(humanoid.MaxHealth, 1)
		local fracao = vida / maxVida
		local centro = modelo:GetPivot().Position

		for nivel = 1, 3 do
			local limite = LIMITES[nivel]
			if fracao <= limite and not quebrados[nivel] then
				quebrados[nivel] = true
				for _, peca in ipairs(porNivel[nivel]) do
					if peca.Parent then
						lancarDestroco(peca, centro)
						peca.Transparency = 1
					end
				end
				-- revela rasgos e arranhões desse estágio
				for _, marca in ipairs(marcasPorNivel[nivel]) do
					if marca.Parent then
						marca.Transparency = 0
					end
				end
			elseif regenerar and fracao > limite and quebrados[nivel] then
				quebrados[nivel] = false
				for _, peca in ipairs(porNivel[nivel]) do
					if peca.Parent then
						peca.Transparency = 0
					end
				end
				for _, marca in ipairs(marcasPorNivel[nivel]) do
					if marca.Parent then
						marca.Transparency = 1
					end
				end
			end
		end
	end

	local conexao = humanoid.HealthChanged:Connect(atualizar)
	atualizar(humanoid.Health)
	return conexao
end

return ArmaduraQuebravel
