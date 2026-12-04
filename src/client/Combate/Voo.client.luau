--!strict
-- Voo: aperte Espaço duas vezes (no celular, o botão de pulo duas vezes).
-- Voando: Espaço sobe, Ctrl desce; andar para a frente segue a inclinação da câmera.
-- O servidor controla a barra de propulsores; quando ela zera, o personagem plana até o chão.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Movimento = require(script.Parent:WaitForChild("Movimento"))

local remVoo = ReplicatedStorage:WaitForChild("CombateRemotos"):WaitForChild("Voo") :: RemoteEvent

local jogador = Players.LocalPlayer
local camera = workspace.CurrentCamera

local DUPLO = 0.35 -- tempo máximo entre os dois toques
local NOVO_TOQUE = 0.15 -- JumpRequest repete enquanto segura; isso separa um toque do outro

local ultimoPedido = 0
local ultimoToque = -10
local pedidoVoo = 0

-- Duplo toque no pulo ------------------------------------------------------------------

UserInputService.JumpRequest:Connect(function()
	local agora = os.clock()
	local novo = agora - ultimoPedido > NOVO_TOQUE
	ultimoPedido = agora
	if not novo then
		return
	end
	local c = jogador.Character
	if not c or c:GetAttribute("Voa") ~= true then
		return
	end
	if agora - ultimoToque <= DUPLO then
		ultimoToque = -10
		if agora - pedidoVoo < 0.3 then
			return
		end
		pedidoVoo = agora
		remVoo:FireServer(c:GetAttribute("Voando") ~= true)
	else
		ultimoToque = agora
	end
end)

-- Controle do voo ----------------------------------------------------------------------

type Controle = {
	anexo: Attachment,
	vel: LinearVelocity,
	giro: AlignOrientation,
}

local controle: Controle? = nil

local function desligar()
	local c = jogador.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if controle then
		controle.vel:Destroy()
		controle.giro:Destroy()
		controle.anexo:Destroy()
		controle = nil
	end
	if h and h.PlatformStand then
		h.PlatformStand = false
		h:ChangeState(Enum.HumanoidStateType.Freefall)
	end
end

local function ligar(raiz: BasePart): Controle
	if controle then
		return controle
	end
	local anexo = Instance.new("Attachment")
	anexo.Name = "VooAnexo"
	anexo.Parent = raiz
	local vel = Instance.new("LinearVelocity")
	vel.Name = "VooVelocidade"
	vel.Attachment0 = anexo
	vel.RelativeTo = Enum.ActuatorRelativeTo.World
	vel.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	vel.MaxForce = math.huge
	vel.VectorVelocity = Vector3.zero
	vel.Parent = raiz
	local giro = Instance.new("AlignOrientation")
	giro.Name = "VooGiro"
	giro.Mode = Enum.OrientationAlignmentMode.OneAttachment
	giro.Attachment0 = anexo
	giro.MaxTorque = math.huge
	giro.Responsiveness = 18
	giro.CFrame = raiz.CFrame.Rotation
	giro.Parent = raiz
	controle = { anexo = anexo, vel = vel, giro = giro }
	return controle
end

local function noChao(h: Humanoid): boolean
	return h.FloorMaterial ~= Enum.Material.Air
end

RunService.RenderStepped:Connect(function()
	local c = jogador.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local raiz = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not c or not h or not raiz or h.Health <= 0 then
		desligar()
		return
	end

	local voando = c:GetAttribute("Voando") == true
	local planando = not voando and c:GetAttribute("Esgotado") == true and not noChao(h)

	if not voando and not planando then
		desligar()
		return
	end

	local ctl = ligar(raiz)
	-- um empurrão (esquiva, golpe) tem prioridade sobre o voo
	local empurrado = os.clock() < Movimento.impulsoAte
	ctl.vel.Enabled = not empurrado

	local id = c:GetAttribute("PersonagemId") :: string?
	local velMax = Balanceamento.personagem(id).vooVelocidade or 50
	local mover = h.MoveDirection
	local olhar = camera.CFrame.LookVector
	local plano = Vector3.new(olhar.X, 0, olhar.Z)
	if plano.Magnitude < 0.01 then
		plano = raiz.CFrame.LookVector
	end
	plano = plano.Unit

	if voando then
		h.PlatformStand = true
		local alvo = mover * velMax
		-- andando para a frente, sobe/desce junto com a câmera
		if mover.Magnitude > 0.1 then
			local paraFrente = math.max(mover.Unit:Dot(plano), 0)
			alvo += Vector3.new(0, olhar.Y * velMax * paraFrente, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.ButtonA) then
			alvo += Vector3.new(0, velMax * 0.6, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.ButtonL2) then
			alvo -= Vector3.new(0, velMax * 0.6, 0)
		end
		ctl.vel.VectorVelocity = alvo
		-- olha para onde a câmera aponta e inclina para a frente quando anda
		local inclinacao = math.rad(-25) * math.clamp(mover.Magnitude, 0, 1)
		ctl.giro.CFrame = CFrame.lookAt(Vector3.zero, plano) * CFrame.Angles(inclinacao, 0, 0)
	else
		-- planando: cai devagar, ainda dá para guiar um pouco
		h.PlatformStand = false
		ctl.vel.VectorVelocity = mover * 16 - Vector3.new(0, Balanceamento.VOO.quedaPlanando, 0)
		ctl.giro.CFrame = CFrame.lookAt(Vector3.zero, plano)
	end
end)
