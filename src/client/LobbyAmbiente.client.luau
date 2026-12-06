--!strict
-- Vida do lobby, só no cliente: rochas flutuando, portal girando e a Fenda respirando.
-- Roda local para não gastar rede do servidor.
-- As peças são registradas conforme chegam (streaming), então nada fica parado se carregar depois.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

-- Iluminação adaptativa no cliente:
--   • No Lobby: clima sombrio gótico da Catedral (preservado exatamente como foi salvo).
--   • Em Titã: pôr do sol terracota/dourado cinematográfico com névoa empoeirada.
--   • Na Arena de Treino ou outras Arenas: luz clara equilibrada de combate.
do
	local plr = Players.LocalPlayer
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	local base = {
		ClockTime = Lighting.ClockTime,
		GeographicLatitude = Lighting.GeographicLatitude,
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		ExposureCompensation = Lighting.ExposureCompensation,
		AtmDensity = if atm then atm.Density else 0.34,
		AtmOffset = if atm then atm.Offset else 0.18,
		AtmColor = if atm then atm.Color else Color3.new(0.094, 0.204, 0.157),
		AtmDecay = if atm then atm.Decay else Color3.new(0.047, 0.086, 0.071),
		AtmGlare = if atm then atm.Glare else 0.30,
		AtmHaze = if atm then atm.Haze else 2.00,
		CcBright = if cc then cc.Brightness else 0.02,
		CcContr = if cc then cc.Contrast else 0.12,
		CcSat = if cc then cc.Saturation else 0.04,
		CcTint = if cc then cc.TintColor else Color3.new(0.957, 1, 0.973),
	}
	local function aplicarIluminacao()
		local modo = plr:GetAttribute("Modo")
		local arena = plr:GetAttribute("ArenaAtual")
		if modo == "Partida" and arena == "Tita" then
			Lighting.ClockTime = 16.95
			Lighting.GeographicLatitude = 28
			Lighting.Brightness = 2.6
			Lighting.Ambient = Color3.fromRGB(116, 72, 58)
			Lighting.OutdoorAmbient = Color3.fromRGB(142, 92, 74)
			Lighting.ExposureCompensation = 0.15
			if atm then
				atm.Density = 0.28
				atm.Offset = 0.14
				atm.Color = Color3.fromRGB(232, 152, 112)
				atm.Decay = Color3.fromRGB(168, 96, 72)
				atm.Glare = 0.55
				atm.Haze = 2.1
			end
			if cc then
				cc.Brightness = 0.03
				cc.Contrast = 0.10
				cc.Saturation = 0.12
				cc.TintColor = Color3.fromRGB(255, 232, 212)
			end
		elseif modo == "Treino" or modo == "Partida" then
			Lighting.ClockTime = 14.5
			Lighting.GeographicLatitude = base.GeographicLatitude
			Lighting.Brightness = 1.7
			Lighting.Ambient = Color3.fromRGB(96, 102, 114)
			Lighting.OutdoorAmbient = Color3.fromRGB(118, 124, 136)
			Lighting.ExposureCompensation = 0.08
			if atm then
				atm.Density = 0.12
				atm.Offset = base.AtmOffset
				atm.Color = Color3.fromRGB(190, 204, 220)
				atm.Decay = Color3.fromRGB(110, 120, 134)
				atm.Glare = 0.15
				atm.Haze = 1.2
			end
			if cc then
				cc.Brightness = base.CcBright
				cc.Contrast = base.CcContr
				cc.Saturation = base.CcSat
				cc.TintColor = Color3.new(1, 1, 1)
			end
		else
			Lighting.ClockTime = base.ClockTime
			Lighting.GeographicLatitude = base.GeographicLatitude
			Lighting.Brightness = base.Brightness
			Lighting.Ambient = base.Ambient
			Lighting.OutdoorAmbient = base.OutdoorAmbient
			Lighting.ExposureCompensation = base.ExposureCompensation
			if atm then
				atm.Density = base.AtmDensity
				atm.Offset = base.AtmOffset
				atm.Color = base.AtmColor
				atm.Decay = base.AtmDecay
				atm.Glare = base.AtmGlare
				atm.Haze = base.AtmHaze
			end
			if cc then
				cc.Brightness = base.CcBright
				cc.Contrast = base.CcContr
				cc.Saturation = base.CcSat
				cc.TintColor = base.CcTint
			end
		end
	end
	plr:GetAttributeChangedSignal("Modo"):Connect(aplicarIluminacao)
	plr:GetAttributeChangedSignal("ArenaAtual"):Connect(aplicarIluminacao)
	aplicarIluminacao()
end

local lobby = workspace:WaitForChild("Lobby")
local pastaRochas = lobby:WaitForChild("RochasFlutuantes")
local portal = lobby:WaitForChild("Marcos"):WaitForChild("PortalCentral")
local halo = lobby:WaitForChild("Fenda"):WaitForChild("Halo")

type Rocha = { modelo: Model, base: CFrame, fase: number, amp: number, vel: number, giro: number }
type Peca = { parte: BasePart, base: CFrame, sentido: number }

local rochas: { [Model]: Rocha } = {}
local pecasPortal: { [BasePart]: Peca } = {}
local bordas: { [BasePart]: boolean } = {}
local luzPortal: PointLight? = nil

local function registrarRocha(m: Instance)
	if not m:IsA("Model") or rochas[m] then
		return
	end
	local base = if m.PrimaryPart then m.PrimaryPart.CFrame else m:GetPivot()
	if base.Position.Y < 8 then
		return
	end
	rochas[m] = {
		modelo = m,
		base = base,
		fase = (m:GetAttribute("Fase") :: number?) or 0,
		amp = (m:GetAttribute("Amplitude") :: number?) or 2,
		vel = (m:GetAttribute("Velocidade") :: number?) or 0.4,
		giro = (m:GetAttribute("Giro") :: number?) or 0,
	}
end

local function registrarPecaPortal(p: Instance)
	if not p:IsA("BasePart") or pecasPortal[p] then
		return
	end
	if p.Name == "Glifo" or p.Name == "AnelLuzInterno" then
		pecasPortal[p] = { parte = p, base = p.CFrame, sentido = if p.Name == "Glifo" then 1 else -1 }
	elseif p.Name == "Nucleo" then
		luzPortal = p:FindFirstChildOfClass("PointLight") or p:WaitForChild("PointLight", 5) :: PointLight?
	end
end

local function registrarBorda(p: Instance)
	if p:IsA("BasePart") and p.Name == "Borda" then
		bordas[p] = true
	end
end

local function acompanhar(pasta: Instance, registrar: (Instance) -> ())
	for _, c in ipairs(pasta:GetChildren()) do
		registrar(c)
	end
	pasta.ChildAdded:Connect(registrar)
	pasta.ChildRemoved:Connect(function(c)
		if c:IsA("Model") then
			rochas[c] = nil
		elseif c:IsA("BasePart") then
			pecasPortal[c] = nil
			bordas[c] = nil
		end
	end)
end

acompanhar(pastaRochas, registrarRocha)
acompanhar(portal, registrarPecaPortal)
acompanhar(halo, registrarBorda)

local t = 0
RunService.RenderStepped:Connect(function(dt)
	t += dt

	if not GuiService.ReducedMotionEnabled then
		for _, r in pairs(rochas) do
			local y = math.sin(t * r.vel + r.fase) * r.amp
			r.modelo:PivotTo(r.base * CFrame.new(0, y, 0) * CFrame.Angles(0, t * r.giro, 0))
		end

		-- o portal está centrado na origem, então girar em torno do mundo = girar no lugar
		local angulo = t * 0.12
		for _, peca in pairs(pecasPortal) do
			peca.parte.CFrame = CFrame.Angles(0, angulo * peca.sentido, 0) * peca.base
		end
	end

	-- respiração lenta (8 s por ciclo), suave o bastante para não piscar
	local respiro = (math.sin(t * math.pi / 4) + 1) / 2
	for b in pairs(bordas) do
		b.Transparency = 0.32 + respiro * 0.18
	end
	if luzPortal then
		luzPortal.Brightness = 1 + respiro * 0.6
	end
end)
