--!strict
-- Empurrões no próprio personagem (esquiva, investida, golpes que jogam longe).
-- Ficam no cliente porque é ele quem controla a física do próprio boneco.

local Players = game:GetService("Players")

local Movimento = {}

-- até quando um empurrão está valendo (o voo espera ele acabar)
Movimento.impulsoAte = 0

function Movimento.impulso(velocidade: Vector3, duracao: number)
	local c = Players.LocalPlayer.Character
	local raiz = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return
	end
	local anexo = Instance.new("Attachment")
	anexo.Name = "ImpulsoAnexo"
	anexo.Parent = raiz
	local lv = Instance.new("LinearVelocity")
	lv.Name = "Impulso"
	lv.Attachment0 = anexo
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.MaxForce = math.huge
	lv.VectorVelocity = velocidade
	lv.Parent = raiz
	Movimento.impulsoAte = math.max(Movimento.impulsoAte, os.clock() + duracao)
	task.delay(duracao, function()
		lv:Destroy()
		anexo:Destroy()
		-- não para seco: mantém um pouco do embalo
		if raiz.Parent then
			raiz.AssemblyLinearVelocity = velocidade * 0.35
		end
	end)
end

return Movimento
