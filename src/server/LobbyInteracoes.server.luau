--!strict
-- Interações do Lobby no servidor:
-- 1. Alternância de Era (Soberano de Ferro <-> Titã Eterno) + contador da próxima rodada
-- 2. Painel 3D "Chance de Ser o Tirano" (+5% por 250 Bilhetes)
-- 3. Compras validadas no servidor (heróis desbloqueáveis, skins e emotes/poses)
-- 4. Portal da Arena de Treino (Solo + Convite para Treinar com um Amigo)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TEMPO_RODADA = 35
local CUSTO_BOOST = 250
local BILHETES_INICIAIS = 1750

local pastaEstado = ReplicatedStorage:FindFirstChild("LobbyEstado") or Instance.new("Folder")
pastaEstado.Name = "LobbyEstado"
pastaEstado.Parent = ReplicatedStorage

local function getOrCreate(className: string, name: string): any
	local obj = pastaEstado:FindFirstChild(name)
	if not obj then
		obj = Instance.new(className)
		obj.Name = name
		obj.Parent = pastaEstado
	end
	return obj
end

local tempoRestante = getOrCreate("IntValue", "TempoRestante") :: IntValue
tempoRestante.Value = TEMPO_RODADA

local tempoTotal = getOrCreate("IntValue", "TempoTotal") :: IntValue
tempoTotal.Value = TEMPO_RODADA

local eraAtual = getOrCreate("StringValue", "EraAtual") :: StringValue
eraAtual.Value = "Soberano" -- Alterna entre "Soberano" (Dia do Juízo) e "Tita" (Guerra das Joias)

local comprarItem = getOrCreate("RemoteEvent", "ComprarItem") :: RemoteEvent
local abrirSelecaoTreino = getOrCreate("RemoteEvent", "AbrirSelecaoTreino") :: RemoteEvent
local conviteTreino = getOrCreate("RemoteEvent", "ConviteTreino") :: RemoteEvent

local PRECOS_VALIDOS: { [string]: number } = {
	-- Skins
	skin_monarca_ferro = 1200,
	skin_tita_guerra = 1200,
	skin_forja_real = 800,
	-- Personagens desbloqueáveis (os demais 23 já começam liberados)
	heroi_Tita = 2500,
	heroi_Fenix = 2000,
	heroi_Magnetico = 1800,
	heroi_DamaDoCaos = 1600,
	heroi_TochaHumano = 1500,
	heroi_Sifao = 1400,
	-- Emotes e Poses por Bilhetes
	emote_runas_gira = 650,
	pose_vitoria_solar = 550,
	pose_manto_sombrio = 700,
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

-- Sistema de Convite para Treinar com um Amigo
local convitesPendentes: { [Player]: Player } = {} -- alvo -> remetente

conviteTreino.OnServerEvent:Connect(function(remetente: Player, acao: unknown, alvoUserId: unknown)
	if typeof(acao) ~= "string" then
		return
	end
	if acao == "enviar" and typeof(alvoUserId) == "number" then
		local alvo = Players:GetPlayerByUserId(alvoUserId)
		if alvo and alvo ~= remetente then
			convitesPendentes[alvo] = remetente
			conviteTreino:FireClient(alvo, "recebido", remetente.UserId, remetente.DisplayName)
		end
	elseif acao == "aceitar" then
		local dono = convitesPendentes[remetente]
		convitesPendentes[remetente] = nil
		if dono and dono.Parent == Players then
			-- Envia ambos para o Campo de Treino (se o TreinoRemotos existir) ou abre seleção de ambos!
			local treinoPasta = ReplicatedStorage:FindFirstChild("TreinoRemotos")
			local bindDupla = treinoPasta and treinoPasta:FindFirstChild("EntrarDupla")
			if bindDupla and bindDupla:IsA("BindableEvent") then
				bindDupla:Fire(dono, remetente)
			else
				abrirSelecaoTreino:FireClient(dono)
				abrirSelecaoTreino:FireClient(remetente)
			end
		end
	elseif acao == "recusar" then
		convitesPendentes[remetente] = nil
	end
end)

Players.PlayerRemoving:Connect(function(p)
	convitesPendentes[p] = nil
end)

-- Conectar Painel 3D "CHANCE DE SER O TIRANO" e Portal 3D da Arena de Treino
task.spawn(function()
	local lobby = workspace:WaitForChild("Lobby")
	local elementos = lobby:WaitForChild("ElementosLobby")

	-- Painel Chance de Ser o Tirano
	task.spawn(function()
		local painel = elementos:WaitForChild("PainelChanceTirano", 15)
		if not painel then return end
		local pad = painel:WaitForChild("PedestalAumentarChance", 10)
		local prompt = pad and pad:WaitForChild("BoostPrompt", 10) :: ProximityPrompt?
		local tela = painel:WaitForChild("TelaChance", 10)
		local ui = tela and tela:WaitForChild("ChanceUI", 10)
		local pctLabel = ui and ui:FindFirstChild("PorcentagemLabel", true) :: TextLabel?
		local tituloLabel: TextLabel? = nil
		if ui then
			for _, d in ipairs(ui:GetDescendants()) do
				if d:IsA("TextLabel") and d.Text:find("CHANCE DE SER") then
					tituloLabel = d
					break
				end
			end
		end

		local function atualizarTituloEra()
			if tituloLabel then
				tituloLabel.Text = if eraAtual.Value == "Tita"
					then "CHANCE DE SER O TITÃ"
					else "CHANCE DE SER O SOBERANO"
			end
		end
		eraAtual.Changed:Connect(atualizarTituloEra)
		atualizarTituloEra()

		if prompt then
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
		end
	end)

	-- Portal 3D da Arena de Treino atrás do Spawn (Clique direto / Passagem + Solo + Convidar Amigo)
	task.spawn(function()
		local portalTreino = elementos:WaitForChild("PortalArenaTreino", 15)
		if not portalTreino then return end

		local ultimoTeleporte: { [Player]: number } = {}
		local function teleportarParaTreino(player: Player)
			if player:GetAttribute("Modo") == "Treino" then
				return
			end
			local agora = os.clock()
			if ultimoTeleporte[player] and agora - ultimoTeleporte[player] < 1.2 then
				return
			end
			ultimoTeleporte[player] = agora
			local treinoPasta = ReplicatedStorage:FindFirstChild("TreinoRemotos")
			local bindSolo = treinoPasta and treinoPasta:FindFirstChild("EntrarSolo")
			if bindSolo and bindSolo:IsA("BindableEvent") then
				bindSolo:Fire(player)
			else
				abrirSelecaoTreino:FireClient(player)
			end
		end

		local function anexarCliquePortal(peca: Instance?)
			if not peca or not peca:IsA("BasePart") then
				return
			end
			local cd = peca:FindFirstChildOfClass("ClickDetector")
			if not cd then
				cd = Instance.new("ClickDetector")
				cd.MaxActivationDistance = 48
				cd.Parent = peca
			end
			cd.MouseClick:Connect(teleportarParaTreino)
		end

		local veu = portalTreino:FindFirstChild("VeuPortal")
		local fundo = portalTreino:FindFirstChild("FundoVazio")
		anexarCliquePortal(veu)
		anexarCliquePortal(fundo)
		if veu and veu:IsA("BasePart") then
			veu.Touched:Connect(function(hit: BasePart)
				local char = hit.Parent
				if not char then return end
				local plr = Players:GetPlayerFromCharacter(char)
				if plr then
					teleportarParaTreino(plr)
				end
			end)
		end

		local pedSolo = portalTreino:FindFirstChild("PedestalSolo")
		local promptSolo = pedSolo and pedSolo:FindFirstChildOfClass("ProximityPrompt")
		if promptSolo then
			promptSolo.Triggered:Connect(function(player: Player)
				abrirSelecaoTreino:FireClient(player)
			end)
		end
		local pedAmigo = portalTreino:FindFirstChild("PedestalAmigo")
		local promptAmigo = pedAmigo and pedAmigo:FindFirstChildOfClass("ProximityPrompt")
		if promptAmigo then
			promptAmigo.Triggered:Connect(function(player: Player)
				conviteTreino:FireClient(player, "abrir_lista")
			end)
		end
	end)
end)

local iniciarPartidaBind = getOrCreate("BindableEvent", "IniciarPartida") :: BindableEvent

-- Loop contínuo do contador + disparo de Partida + revezamento automático Soberano <-> Titã
task.spawn(function()
	while true do
		task.wait(1)
		local faseAtual = ReplicatedStorage:GetAttribute("FasePartida")
		if faseAtual ~= nil and faseAtual ~= "Lobby" then
			continue
		end
		if tempoRestante.Value > 0 then
			tempoRestante.Value -= 1
		else
			if #Players:GetPlayers() > 0 then
				iniciarPartidaBind:Fire(eraAtual.Value)
			end
			tempoRestante.Value = TEMPO_RODADA
		end
	end
end)
