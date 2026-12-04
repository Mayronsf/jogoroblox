--!strict
-- Põe um personagem no jogador. Se o modelo foi importado em ServerStorage.ModelosPersonagens,
-- monta o rig com o Montador; senão usa o avatar normal com os golpes do personagem.

local ServerStorage = game:GetService("ServerStorage")

local Escolha = {}

local Montador: any = nil
do
	local pasta = script.Parent.Parent:FindFirstChild("Personagens")
	local modulo = pasta and pasta:FindFirstChild("Montador")
	if modulo then
		local ok, m = pcall(require, modulo)
		if ok then
			Montador = m
		else
			warn("Escolha: Montador com erro: " .. tostring(m))
		end
	end
end

Escolha.Montador = Montador

function Escolha.pastaModelos(): Instance?
	return ServerStorage:FindFirstChild("ModelosPersonagens")
end

function Escolha.temModelo(id: string): boolean
	local pasta = Escolha.pastaModelos()
	return Montador ~= nil and pasta ~= nil and pasta:FindFirstChild(id) ~= nil
end

-- destinoChao: ponto do chão onde o personagem deve aparecer (opcional).
-- Devolve true se usou o modelo de verdade, false se ficou no avatar normal.
function Escolha.aplicar(jogador: Player, id: string, destinoChao: CFrame?): boolean
	jogador:SetAttribute("Personagem", id)
	if Escolha.temModelo(id) then
		local ok, erro = pcall(Montador.aplicarNoJogador, jogador, id, Escolha.pastaModelos(), destinoChao)
		if ok then
			return true
		end
		warn("Escolha: Montador falhou com " .. id .. ": " .. tostring(erro))
	end
	local c = jogador.Character
	if not c then
		c = jogador.CharacterAdded:Wait()
	end
	c:SetAttribute("PersonagemId", id)
	if destinoChao then
		local h = c:FindFirstChildOfClass("Humanoid")
		local r = c:FindFirstChild("HumanoidRootPart") :: BasePart?
		local altura = if h and r then h.HipHeight + r.Size.Y / 2 else 3
		c:PivotTo(destinoChao * CFrame.new(0, altura + 0.5, 0))
	end
	return false
end

return Escolha
