--!strict
-- Põe um personagem no jogador. Se o modelo foi importado em ServerStorage.ModelosPersonagens,
-- monta o rig com o Montador; senão usa o avatar normal com os golpes do personagem.

local ServerStorage = game:GetService("ServerStorage")

local Escolha = {}

local Montador: any = nil
local MontadorVoxel: any = nil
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
	local modVoxel = pasta and pasta:FindFirstChild("MontadorVoxel")
	if modVoxel then
		local okV, mv = pcall(require, modVoxel)
		if okV then
			MontadorVoxel = mv
		else
			warn("Escolha: MontadorVoxel com erro: " .. tostring(mv))
		end
	end
end

Escolha.Montador = Montador
Escolha.MontadorVoxel = MontadorVoxel

function Escolha.pastaModelos(): Instance?
	return ServerStorage:FindFirstChild("ModelosPersonagens")
end

function Escolha.temModelo(id: string): boolean
	local pasta = Escolha.pastaModelos()
	if Montador ~= nil and pasta ~= nil and pasta:FindFirstChild(id) ~= nil then
		return true
	end
	return MontadorVoxel ~= nil
end

function Escolha.montarModelo(id: string): Model?
	local pasta = Escolha.pastaModelos()
	local origem = pasta and pasta:FindFirstChild(id)
	if Montador and origem then
		local ok, m = pcall(Montador.montar, id, origem)
		if ok and m then
			return m
		end
	end
	if MontadorVoxel then
		local ok, m = pcall(MontadorVoxel.montar, id)
		if ok and m then
			return m
		end
	end
	return nil
end

-- destinoChao: ponto do chão onde o personagem deve aparecer (opcional).
-- Devolve true se usou modelo 3D (FBX ou Voxel), false se ficou no avatar normal.
function Escolha.aplicar(jogador: Player, id: string, destinoChao: CFrame?): boolean
	jogador:SetAttribute("Personagem", id)
	local pasta = Escolha.pastaModelos()
	if Montador ~= nil and pasta ~= nil and pasta:FindFirstChild(id) ~= nil then
		local ok, erro = pcall(Montador.aplicarNoJogador, jogador, id, pasta, destinoChao)
		if ok then
			return true
		end
		warn("Escolha: Montador falhou com " .. id .. ": " .. tostring(erro))
	end
	if MontadorVoxel ~= nil then
		local ok, erro = pcall(MontadorVoxel.aplicarNoJogador, jogador, id, destinoChao)
		if ok then
			return true
		end
		warn("Escolha: MontadorVoxel falhou com " .. id .. ": " .. tostring(erro))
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
