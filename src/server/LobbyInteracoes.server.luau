--!strict
-- Interações do Lobby no servidor: contador da próxima rodada, boost do Tirano, stats e compras da Loja.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TEMPO_RODADA = 35
local CUSTO_BOOST = 250
local BILHETES_INICIAIS = 1750

local pastaEstado = ReplicatedStorage:FindFirstChild("LobbyEstado") or Instance.new("Folder")
pastaEstado.Name = "LobbyEstado"
pastaEstado.Parent = ReplicatedStorage

local tempoRestante = pastaEstado:FindFirstChild("TempoRestante") :: IntValue? or Instance.new("IntValue")
tempoRestante.Name = "TempoRestante"
tempoRestante.Value = TEMPO_RODADA
tempoRestante.Parent = pastaEstado

local tempoTotal = pastaEstado:FindFirstChild("TempoTotal") :: IntValue? or Instance.new("IntValue")
tempoTotal.Name = "TempoTotal"
tempoTotal.Value = TEMPO_RODADA
tempoTotal.Parent = pastaEstado

local comprarItem = pastaEstado:FindFirstChild("ComprarItem") :: RemoteEvent? or Instance.new("RemoteEvent")
comprarItem.Name = "ComprarItem"
comprarItem.Parent = pastaEstado

-- Catálogo oficial validado no servidor (evita manipulação de preço pelo cliente)
local PRECOS_VALIDOS: { [string]: number } = {
	skin_monarca_ferro = 1200,
	skin_forja_real = 800,
	heroi_sentinela_vazio = 2000,
	heroi_paladino_ouro = 1500,
}

local function configurarJogador(player: Player)
	player:SetAttribute("Bilhetes", BILHETES_INICIAIS)
	player:SetAttribute("ChanceTirano", 12)
	player:SetAttribute("VitoriasHeroi", 0)
	player:SetAttribute("VitoriasTirano", 0)
	player:SetAttribute("SerieVitorias", 0)
end

Players.PlayerAdded:Connect(configurarJogador)
for _, p in ipairs(Players:GetPlayers()) do
	configurarJogador(p)
end

comprarItem.OnServerEvent:Connect(function(player: Player, itemId: unknown)
	if typeof(itemId) ~= "string" then
		return
	end
	local preco = PRECOS_VALIDOS[itemId]
	if not preco then
		return
	end
	local attrKey = "Possui_" .. itemId
	if player:GetAttribute(attrKey) == true then
		return
	end
	local saldo = (player:GetAttribute("Bilhetes") :: number?) or 0
	if saldo >= preco then
		player:SetAttribute("Bilhetes", saldo - preco)
		player:SetAttribute(attrKey, true)
	end
end)

-- Conectar o ProximityPrompt do painel "CHANCE DE SER O TIRANO"
task.spawn(function()
	local lobby = workspace:WaitForChild("Lobby")
	local elementos = lobby:WaitForChild("ElementosLobby")
	local painel = elementos:WaitForChild("PainelChanceTirano")
	local pad = painel:WaitForChild("PedestalAumentarChance")
	local prompt = pad:WaitForChild("BoostPrompt") :: ProximityPrompt
	local tela = painel:WaitForChild("TelaChance")
	local pctLabel = tela:WaitForChild("ChanceUI"):FindFirstChild("PorcentagemLabel", true) :: TextLabel?

	prompt.Triggered:Connect(function(player: Player)
		local bilhetes = (player:GetAttribute("Bilhetes") :: number?) or 0
		local chance = (player:GetAttribute("ChanceTirano") :: number?) or 12
		if bilhetes >= CUSTO_BOOST and chance < 60 then
			bilhetes -= CUSTO_BOOST
			chance = math.min(60, chance + 5)
			player:SetAttribute("Bilhetes", bilhetes)
			player:SetAttribute("ChanceTirano", chance)
			if pctLabel then
				pctLabel.Text = tostring(chance) .. "%"
			end
		end
	end)
end)

-- Loop contínuo do contador de próxima rodada no Lobby
task.spawn(function()
	while true do
		task.wait(1)
		if tempoRestante.Value > 0 then
			tempoRestante.Value -= 1
		else
			tempoRestante.Value = TEMPO_RODADA
		end
	end
end)
