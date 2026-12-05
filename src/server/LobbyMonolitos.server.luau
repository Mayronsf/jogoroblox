--!strict
-- Acende um monólito por jogador no servidor (8 vagas), iluminando os traços rúnicos vetoriais em esmeralda.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local VAGAS = 8
local COR_APAGADA = Color3.fromRGB(28, 44, 38)
local COR_ACESA = Color3.fromRGB(95, 255, 172)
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

	for _, d in ipairs(runa:GetDescendants()) do
		if d:IsA("Frame") and d.Name == "RuneStroke" then
			TweenService:Create(d, info, {
				BackgroundColor3 = if aceso then COR_ACESA else COR_APAGADA,
				BackgroundTransparency = if aceso then 0 else 0.72,
			}):Play()
		end
	end
	if luz then
		TweenService:Create(luz, info, { Brightness = if aceso then 1.35 else 0 }):Play()
	end
end

local function atualizar()
	local quantidade = math.min(#Players:GetPlayers(), VAGAS)
	for i = 1, VAGAS do
		task.delay((i - 1) * 0.08, definirRuna, i, i <= quantidade)
	end
end

Players.PlayerAdded:Connect(atualizar)
Players.PlayerRemoving:Connect(function()
	task.defer(atualizar)
end)
atualizar()
