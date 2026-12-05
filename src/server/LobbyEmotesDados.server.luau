--!strict
-- Sistemas rápidos de alto impacto do Lobby:
-- 1. Emotes 3D reais replicados (Saudação do Bastião, Conjuração Esmeralda, Trono Arcano, Estalo Cósmico)
-- 2. Equipar Skins / Emotes / Poses validado no servidor
-- 3. Persistência segura com DataStoreService (funciona sem erro em places locais não publicados)
-- 4. Atualização em tempo real do Placar de Líderes 3D (QuadroLideres) com jogadores do servidor

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local pastaEstado = ReplicatedStorage:WaitForChild("LobbyEstado")

local function getOrCreate(className: string, name: string): any
	local obj = pastaEstado:FindFirstChild(name)
	if not obj then
		obj = Instance.new(className)
		obj.Name = name
		obj.Parent = pastaEstado
	end
	return obj
end

local remEmote = getOrCreate("RemoteEvent", "UsarEmote") :: RemoteEvent
local remEquipar = getOrCreate("RemoteEvent", "EquiparCosmetico") :: RemoteEvent

-- =====================================================================
-- 1. PERSISTÊNCIA SEGURA (DataStoreService com fallback local silencioso)
-- =====================================================================
local ds: DataStore? = nil
pcall(function()
	ds = DataStoreService:GetDataStore("DiaDoJuizo_Jogadores_v1")
end)

local ATRIBUTOS_SALVOS = {
	"Bilhetes",
	"VitoriasHeroi",
	"VitoriasTirano",
	"SerieVitorias",
	"Skin_Soberano",
	"Skin_Tita",
	"Skin_ForjaSolar",
	"PoseEquipada",
}

local PREFIXOS_POSSE = { "Possui_heroi_", "Possui_skin_", "Possui_emote_", "Possui_pose_" }

local function carregarDados(plr: Player)
	if not ds then return end
	local ok, salvo = pcall(function()
		return ds:GetAsync("u_" .. tostring(plr.UserId))
	end)
	if not ok or typeof(salvo) ~= "table" then return end
	for k, v in pairs(salvo) do
		if typeof(k) == "string" then
			plr:SetAttribute(k, v)
		end
	end
end

local function salvarDados(plr: Player)
	if not ds then return end
	local pacote: { [string]: any } = {}
	for _, k in ipairs(ATRIBUTOS_SALVOS) do
		local v = plr:GetAttribute(k)
		if v ~= nil then
			pacote[k] = v
		end
	end
	for k, v in pairs(plr:GetAttributes()) do
		for _, pref in ipairs(PREFIXOS_POSSE) do
			if string.sub(k, 1, #pref) == pref and v == true then
				pacote[k] = true
			end
		end
	end
	pcall(function()
		ds:SetAsync("u_" .. tostring(plr.UserId), pacote)
	end)
end

Players.PlayerAdded:Connect(function(plr)
	-- Garante emote/pose iniciais grátis
	plr:SetAttribute("Possui_emote_saudacao_bastiao", true)
	plr:SetAttribute("Possui_pose_padrao", true)
	task.spawn(carregarDados, plr)
end)
for _, p in ipairs(Players:GetPlayers()) do
	p:SetAttribute("Possui_emote_saudacao_bastiao", true)
	p:SetAttribute("Possui_pose_padrao", true)
end
Players.PlayerRemoving:Connect(salvarDados)
game:BindToClose(function()
	for _, p in ipairs(Players:GetPlayers()) do
		salvarDados(p)
	end
end)

-- =====================================================================
-- 2. EQUIPAR SKINS / POSES
-- =====================================================================
remEquipar.OnServerEvent:Connect(function(plr: Player, tipo: unknown, alvoId: unknown, itemId: unknown)
	if typeof(tipo) ~= "string" or typeof(itemId) ~= "string" then return end
	if tipo == "skin" and typeof(alvoId) == "string" then
		if itemId == "classico" or plr:GetAttribute("Possui_" .. itemId) == true then
			plr:SetAttribute("Skin_" .. alvoId, itemId)
		end
	elseif tipo == "pose" then
		if itemId == "pose_padrao" or plr:GetAttribute("Possui_" .. itemId) == true then
			plr:SetAttribute("PoseEquipada", itemId)
		end
	end
end)

-- =====================================================================
-- 3. EMOTES 3D REAIS NO LOBBY (efeito visual + partículas replicadas!)
-- =====================================================================
local efeitosAtivos: { [Player]: Folder } = {}

local function limparEmote(plr: Player)
	local f = efeitosAtivos[plr]
	if f then
		f:Destroy()
		efeitosAtivos[plr] = nil
	end
end

local function criarEfeitoEmote(plr: Player, emoteId: string)
	limparEmote(plr)
	if emoteId == "parar" then return end
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not char or not hrp then return end

	local pasta = Instance.new("Folder")
	pasta.Name = "EmoteFX_" .. plr.Name
	pasta.Parent = char
	efeitosAtivos[plr] = pasta

	local function parteSoldada(sz: Vector3, off: CFrame, cor: Color3, mat: Enum.Material, tr: number, shape: Enum.PartType?): Part
		local p = Instance.new("Part")
		p.Size = sz
		p.CFrame = hrp.CFrame * off
		p.Color = cor
		p.Material = mat
		p.Transparency = tr
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		if shape then p.Shape = shape end
		p.Parent = pasta
		local w = Instance.new("WeldConstraint")
		w.Part0 = hrp
		w.Part1 = p
		w.Parent = p
		return p
	end

	if emoteId == "emote_saudacao_bastiao" then
		-- Pulso dourado cerimonial no chão + partículas de honra
		local anel = parteSoldada(Vector3.new(0.15, 7.5, 7.5), CFrame.new(0, -2.7, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(232, 192, 92), Enum.Material.Neon, 0.35, Enum.PartType.Cylinder)
		local pe = Instance.new("ParticleEmitter")
		pe.Color = ColorSequence.new(Color3.fromRGB(246, 224, 154), Color3.fromRGB(58, 224, 118))
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) })
		pe.Lifetime = NumberRange.new(1.0, 1.8)
		pe.Rate = 24
		pe.Speed = NumberRange.new(3, 6)
		pe.Parent = anel

	elseif emoteId == "emote_runas_gira" then
		-- Anéis rúnicos esmeralda flutuando ao redor do jogador
		for _, yOff in ipairs({ -2.4, 0.2, 2.2 }) do
			local r = parteSoldada(Vector3.new(0.16, 8.2, 8.2), CFrame.new(0, yOff, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(58, 240, 134), Enum.Material.Neon, 0.45, Enum.PartType.Cylinder)
			local pl = Instance.new("PointLight")
			pl.Color = Color3.fromRGB(58, 240, 134)
			pl.Brightness = 2
			pl.Range = 16
			pl.Parent = r
		end

	elseif emoteId == "emote_trono_soberano" then
		-- Trono arcano holográfico em obsidiana e esmeralda atrás do jogador
		parteSoldada(Vector3.new(3.6, 0.7, 3.2), CFrame.new(0, -1.6, 0.4), Color3.fromRGB(18, 24, 22), Enum.Material.Metal, 0.15)
		parteSoldada(Vector3.new(3.6, 5.4, 0.6), CFrame.new(0, 1.0, 1.8), Color3.fromRGB(18, 24, 22), Enum.Material.Metal, 0.15)
		parteSoldada(Vector3.new(0.4, 5.6, 0.8), CFrame.new(-1.8, 1.0, 1.8), Color3.fromRGB(218, 178, 96), Enum.Material.Neon, 0.2)
		parteSoldada(Vector3.new(0.4, 5.6, 0.8), CFrame.new(1.8, 1.0, 1.8), Color3.fromRGB(218, 178, 96), Enum.Material.Neon, 0.2)
		parteSoldada(Vector3.new(1.6, 1.6, 0.2), CFrame.new(0, 2.6, 1.45) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(58, 240, 134), Enum.Material.Neon, 0.15)

	elseif emoteId == "emote_estalo_cosmico" then
		-- Explosão luminosa com as 6 cores das Joias Cósmicas
		local nucleo = parteSoldada(Vector3.new(1.6, 1.6, 1.6), CFrame.new(0, 2.8, 0), Color3.fromRGB(246, 210, 96), Enum.Material.Neon, 0.2, Enum.PartType.Ball)
		local pe = Instance.new("ParticleEmitter")
		pe.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(168, 72, 255)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(64, 158, 255)),
			ColorSequenceKeypoint.new(0.7, Color3.fromRGB(58, 224, 118)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(245, 214, 72)),
		})
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0) })
		pe.Lifetime = NumberRange.new(0.8, 1.5)
		pe.Rate = 48
		pe.Speed = NumberRange.new(6, 14)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Parent = nucleo
	end

	-- Remove automaticamente após 6 segundos (ou quando o cliente mandar "parar")
	task.delay(6, function()
		if efeitosAtivos[plr] == pasta then
			limparEmote(plr)
		end
	end)
end

remEmote.OnServerEvent:Connect(function(plr: Player, emoteId: unknown)
	if typeof(emoteId) ~= "string" then return end
	if emoteId == "parar" then
		limparEmote(plr)
		return
	end
	-- Permite Saudação sempre grátis; demais se possuir (ou no Studio para teste fácil)
	local permitido = (emoteId == "emote_saudacao_bastiao")
		or (plr:GetAttribute("Possui_" .. emoteId) == true)
		or game:GetService("RunService"):IsStudio()
	if permitido then
		criarEfeitoEmote(plr, emoteId)
	end
end)

Players.PlayerRemoving:Connect(limparEmote)

-- =====================================================================
-- 4. ATUALIZAÇÃO DO PLACAR DE LÍDERES 3D COM JOGADORES REAIS
-- =====================================================================
task.spawn(function()
	local lobby = workspace:WaitForChild("Lobby", 15)
	local elementos = lobby and lobby:WaitForChild("ElementosLobby", 15)
	local quadro = elementos and elementos:WaitForChild("QuadroLideres", 15)
	if not quadro then return end

	while true do
		task.wait(5)
		local lista = Players:GetPlayers()
		table.sort(lista, function(a, b)
			local va = ((a:GetAttribute("VitoriasHeroi") :: number?) or 0) + ((a:GetAttribute("VitoriasTirano") :: number?) or 0)
			local vb = ((b:GetAttribute("VitoriasHeroi") :: number?) or 0) + ((b:GetAttribute("VitoriasTirano") :: number?) or 0)
			return va > vb
		end)
		-- Se houver jogadores com vitórias > 0, destaca o líder no topo do placar 3D
		local lider = lista[1]
		if lider then
			local tot = ((lider:GetAttribute("VitoriasHeroi") :: number?) or 0) + ((lider:GetAttribute("VitoriasTirano") :: number?) or 0)
			if tot > 0 then
				for _, d in ipairs(quadro:GetDescendants()) do
					if d:IsA("TextLabel") and string.find(d.Text, "1.", 1, true) == 1 then
						d.Text = string.format("1. %s — %d vitórias", lider.DisplayName, tot)
						break
					end
				end
			end
		end
	end
end)
