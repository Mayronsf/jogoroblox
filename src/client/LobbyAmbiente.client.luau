--!strict
-- Vida do lobby, só no cliente: rochas flutuando, portal girando e a Fenda respirando.
-- Roda local para não gastar rede do servidor.
-- As peças são registradas conforme chegam (streaming), então nada fica parado se carregar depois.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

-- Iluminação adaptativa no cliente:
--   • No Lobby: clima sombrio gótico da Catedral (salvo no Lighting inicial).
--   • Na Arena de Treino ou Partida: luz clara de combate para enxergar perfeitamente os heróis e arenas.
do
	local plr = Players.LocalPlayer
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local base = {
		ClockTime = Lighting.ClockTime,
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		AtmDensity = if atm then atm.Density else 0.34,
	}
	local function aplicarIluminacao()
		local modo = plr:GetAttribute("Modo")
		local emArena = (modo == "Treino" or modo == "Partida")
		if emArena then
			Lighting.ClockTime = 14.5
			Lighting.Brightness = 1.7
			Lighting.Ambient = Color3.fromRGB(96, 102, 114)
			Lighting.OutdoorAmbient = Color3.fromRGB(118, 124, 136)
			if atm then atm.Density = 0.12 end
		else
			Lighting.ClockTime = base.ClockTime
			Lighting.Brightness = base.Brightness
			Lighting.Ambient = base.Ambient
			Lighting.OutdoorAmbient = base.OutdoorAmbient
			if atm then atm.Density = base.AtmDensity end
		end
	end
	plr:GetAttributeChangedSignal("Modo"):Connect(aplicarIluminacao)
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
