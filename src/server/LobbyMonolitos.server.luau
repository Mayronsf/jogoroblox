--!strict
-- Acende um monólito por jogador no servidor (8 vagas).
-- As runas acendem em ordem, então quando alguém sai elas se reorganizam sem deixar buracos.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local VAGAS = 8
local COR_APAGADA = Color3.fromRGB(40, 52, 64)
local COR_ACESA = Color3.fromRGB(170, 222, 255)
local INFO_ACENDER = TweenInfo.new(1.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local INFO_APAGAR = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local pasta = workspace:WaitForChild("Lobby"):WaitForChild("Marcos"):WaitForChild("Monolitos")

local runas: { BasePart } = {}
for i = 1, VAGAS do
	local modelo = pasta:WaitForChild("Monolito" .. i)
	runas[i] = modelo:WaitForChild("Runa") :: BasePart
end

local acesos: { boolean } = table.create(VAGAS, false)

local function definirRuna(indice: number, aceso: boolean)
	if acesos[indice] == aceso then
		return
	end
	acesos[indice] = aceso

	local runa = runas[indice]
	local luz = runa:FindFirstChild("Luz") :: PointLight?
	local info = if aceso then INFO_ACENDER else INFO_APAGAR

	-- Neon só enquanto acesa; apagada volta a ser pedra fosca
	if aceso then
		runa.Material = Enum.Material.Neon
	end
	local tween = TweenService:Create(runa, info, { Color = if aceso then COR_ACESA else COR_APAGADA })
	tween:Play()
	if not aceso then
		tween.Completed:Once(function()
			if not acesos[indice] then
				runa.Material = Enum.Material.SmoothPlastic
			end
		end)
	end
	if luz then
		TweenService:Create(luz, info, { Brightness = if aceso then 1.6 else 0 }):Play()
	end
end

local function atualizar()
	local quantidade = math.min(#Players:GetPlayers(), VAGAS)
	for i = 1, VAGAS do
		-- pequeno atraso entre runas para a onda de luz percorrer o círculo
		task.delay((i - 1) * 0.08, definirRuna, i, i <= quantidade)
	end
end

Players.PlayerAdded:Connect(atualizar)
Players.PlayerRemoving:Connect(function()
	-- o jogador ainda está na lista durante PlayerRemoving
	task.defer(atualizar)
end)
atualizar()
