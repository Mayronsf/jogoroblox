--!strict
-- Mostradores das teclas (canto de baixo à direita), um visual por personagem.
-- Para criar um tema novo: escreva uma função `criar` que monta os cartões com
-- `HudTemas.cartao` e devolve { atualizar, destruir }; depois registre em HudTemas.temas.

local Balanceamento = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Balanceamento"))

local HudTemas = {}

export type Slot = {
	tecla: string,
	nome: string,
	segurar: string?,
	especial: boolean,
	bloqueado: boolean,
	motivo: string?, -- texto quando bloqueado (ex.: "Portador: Cronomante")
	cargas: number,
	max: number,
	restante: number, -- segundos até a próxima carga
	recarga: number,
	especialPct: number,
	cor: Color3?, -- cor própria (golpes que pedem Estilhaços do Núcleo)
}

export type Info = {
	vida: number, -- 0 a 1
	voando: boolean,
	cor: Color3,
	joias: number, -- Estilhaços do Núcleo do Titã
}

export type Mostrador = {
	atualizar: (slots: { [string]: Slot }, info: Info, dt: number) -> (),
	destruir: () -> (),
}

export type Tema = (pai: Frame, slots: { [string]: Slot }, info: Info) -> Mostrador

local FONTE_TITULO = Enum.Font.Oswald
local FONTE = Enum.Font.GothamMedium
local FONTE_FORTE = Enum.Font.GothamBold

local ESCURO = Color3.fromRGB(14, 10, 8)

-- Peças básicas ----------------------------------------------------------------------

local function novo(classe: string, props: { [string]: any }, filhos: { Instance }?): any
	local i = Instance.new(classe)
	for k, v in pairs(props) do
		if k ~= "Parent" then
			(i :: any)[k] = v
		end
	end
	if filhos then
		for _, f in ipairs(filhos) do
			f.Parent = i
		end
	end
	if props.Parent then
		i.Parent = props.Parent
	end
	return i
end
HudTemas.novo = novo

local function canto(raio: UDim?): UICorner
	return novo("UICorner", { CornerRadius = raio or UDim.new(0, 6) })
end
HudTemas.canto = canto

local function borda(cor: Color3, grossura: number?, transp: number?): UIStroke
	return novo("UIStroke", {
		Color = cor,
		Thickness = grossura or 1.5,
		Transparency = transp or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end
HudTemas.borda = borda

local function texto(props: { [string]: any }): TextLabel
	local base: { [string]: any } = {
		BackgroundTransparency = 1,
		Font = FONTE,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 12,
		TextScaled = false,
	}
	for k, v in pairs(props) do
		base[k] = v
	end
	return novo("TextLabel", base)
end
HudTemas.texto = texto

local function clarear(c: Color3, f: number): Color3
	return c:Lerp(Color3.new(1, 1, 1), f)
end

-- Cartão de uma tecla ------------------------------------------------------------------

export type Cartao = {
	frame: Frame,
	atualizar: (slot: Slot?) -> (),
}

-- forma: "quadrado" ou "redondo"
function HudTemas.cartao(pai: Instance, tamanho: number, cor: Color3, forma: string?): Cartao
	local redondo = forma == "redondo"
	local frame = novo("Frame", {
		Size = UDim2.fromOffset(tamanho, tamanho),
		BackgroundColor3 = ESCURO,
		BackgroundTransparency = 0.15,
		ClipsDescendants = true,
		Parent = pai,
	}, { canto(if redondo then UDim.new(1, 0) else UDim.new(0, 6)) })
	local contorno = borda(cor, 2)
	contorno.Parent = frame

	-- enchimento do especial (de baixo para cima)
	local enche = novo("Frame", {
		Name = "Enche",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = cor,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Parent = frame,
	})
	-- sombra da recarga (desce conforme volta)
	local sombra = novo("Frame", {
		Name = "Sombra",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = frame,
	})

	local tecla = texto({
		Name = "Tecla",
		Position = UDim2.fromOffset(if redondo then 0 else 5, if redondo then 4 else 3),
		Size = if redondo then UDim2.new(1, 0, 0, 14) else UDim2.fromOffset(22, 16),
		Font = FONTE_FORTE,
		TextSize = 12,
		TextColor3 = cor,
		TextXAlignment = if redondo then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = frame,
	})
	local nome = texto({
		Name = "Nome",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if redondo then -18 else -16),
		Size = UDim2.new(1, -8, 0, 26),
		TextSize = if tamanho >= 80 then 12 else 10,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		ZIndex = 4,
		Parent = frame,
	})
	local segurar = texto({
		Name = "Segurar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if redondo then -6 else -3),
		Size = UDim2.new(1, -6, 0, 12),
		TextSize = 9,
		TextColor3 = clarear(cor, 0.25),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = frame,
	})
	local tempo = texto({
		Name = "Tempo",
		Size = UDim2.fromScale(1, 0.7),
		Font = FONTE_TITULO,
		TextSize = math.floor(tamanho * 0.34),
		ZIndex = 5,
		Visible = false,
		Parent = frame,
	})
	local cargas = novo("Frame", {
		Name = "Cargas",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, if redondo then -tamanho * 0.3 else -5, 0, if redondo then tamanho * 0.18 else 6),
		Size = UDim2.fromOffset(40, 8),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = frame,
	}, {
		novo("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 3),
		}),
	})

	local losangos: { Frame } = {}
	local function ajustarLosangos(n: number)
		while #losangos < n do
			local l = novo("Frame", {
				Size = UDim2.fromOffset(6, 6),
				Rotation = 45,
				BackgroundColor3 = cor,
				BorderSizePixel = 0,
				ZIndex = 4,
				Parent = cargas,
			})
			table.insert(losangos, l)
		end
		for i, l in ipairs(losangos) do
			l.Visible = i <= n
		end
	end

	local function atualizar(slot: Slot?)
		if not slot then
			frame.Visible = false
			return
		end
		frame.Visible = true
		local c = slot.cor or cor
		contorno.Color = c
		tecla.TextColor3 = c
		tecla.Text = if slot.tecla == "Clique" then "M1" else string.upper(slot.tecla)
		nome.Text = slot.nome
		segurar.Text = if slot.segurar then "SEGURAR: " .. string.upper(slot.segurar) else ""
		nome.Position = UDim2.new(0.5, 0, 1, if slot.segurar then (if redondo then -18 else -16) else -6)

		if slot.bloqueado then
			frame.BackgroundTransparency = 0.45
			nome.TextTransparency = 0.5
			tempo.Visible = true
			tempo.TextSize = 10
			tempo.Text = slot.motivo or "BLOQUEADO"
			tempo.TextWrapped = true
			sombra.Size = UDim2.fromScale(1, 1)
			enche.Size = UDim2.fromScale(1, 0)
			ajustarLosangos(0)
			return
		end
		frame.BackgroundTransparency = 0.15
		nome.TextTransparency = 0
		tempo.TextSize = math.floor(tamanho * 0.34)
		tempo.TextWrapped = false

		if slot.especial then
			enche.Size = UDim2.fromScale(1, slot.especialPct / 100)
			enche.BackgroundColor3 = c
			local pronto = slot.especialPct >= 100
			enche.BackgroundTransparency = if pronto then 0.25 + 0.15 * math.sin(os.clock() * 6) else 0.6
			tempo.Visible = not pronto
			tempo.TextSize = math.floor(tamanho * 0.26)
			tempo.Text = string.format("%d%%", math.floor(slot.especialPct))
			sombra.Size = UDim2.fromScale(1, 0)
			ajustarLosangos(0)
			return
		end

		enche.Size = UDim2.fromScale(1, 0)
		ajustarLosangos(if slot.max > 1 then slot.max else 0)
		for i, l in ipairs(losangos) do
			l.BackgroundTransparency = if i <= slot.cargas then 0 else 0.7
		end
		if slot.cargas <= 0 and slot.restante > 0 and slot.recarga > 0 then
			sombra.Size = UDim2.fromScale(1, math.clamp(slot.restante / slot.recarga, 0, 1))
			tempo.Visible = true
			tempo.Text = if slot.restante >= 1
				then tostring(math.ceil(slot.restante))
				else string.format("%.1f", slot.restante)
		else
			sombra.Size = UDim2.fromScale(1, 0)
			tempo.Visible = false
		end
	end

	return { frame = frame, atualizar = atualizar }
end

-- Tema padrão: fileira de cartões ----------------------------------------------------

local ORDEM = { "Clique", "Q", "E", "R", "C", "V", "G", "X", "F", "Shift" }

local function padrao(pai: Frame, slots: { [string]: Slot }, info: Info): Mostrador
	local caixa = novo("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(10, 96),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = ESCURO,
		BackgroundTransparency = 0.35,
		Parent = pai,
	}, {
		canto(UDim.new(0, 8)),
		borda(info.cor, 1.5, 0.3),
		novo("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
		}),
		novo("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local cartoes: { [string]: Cartao } = {}
	for i, t in ipairs(ORDEM) do
		if slots[t] then
			local c = HudTemas.cartao(caixa, if t == "Clique" or t == "Shift" then 64 else 80, info.cor)
			c.frame.LayoutOrder = i
			cartoes[t] = c
		end
	end
	return {
		atualizar = function(s, _info, _dt)
			for t, c in pairs(cartoes) do
				c.atualizar(s[t])
			end
		end,
		destruir = function()
			caixa:Destroy()
		end,
	}
end

-- Forja Solar: visor de capacete com integridade -----------------------------------

local function forja(pai: Frame, slots: { [string]: Slot }, _info: Info): Mostrador
	local laranja = Color3.fromRGB(255, 150, 50)
	local caixa = novo("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(300, 140),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(30, 14, 4),
		BackgroundTransparency = 0.25,
		Parent = pai,
	}, {
		canto(UDim.new(0, 2)),
		borda(laranja, 2, 0.1),
		novo("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
	})
	-- cantoneiras do visor
	for _, p in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
		novo("Frame", {
			AnchorPoint = Vector2.new(p[1], p[2]),
			Position = UDim2.new(p[1], (p[1] * 2 - 1) * 14, p[2], (p[2] * 2 - 1) * 4),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			Parent = caixa,
		}, { borda(laranja, 3) })
	end
	local cabecalho = texto({
		Position = UDim2.fromOffset(0, 8),
		Size = UDim2.new(0.6, 0, 0, 18),
		Font = Enum.Font.Code,
		TextSize = 14,
		TextColor3 = laranja,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "SISTEMAS ONLINE",
		Parent = caixa,
	})
	local integridade = texto({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 8),
		Size = UDim2.new(0.4, 0, 0, 18),
		Font = Enum.Font.Code,
		TextSize = 14,
		TextColor3 = laranja,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = caixa,
	})
	local fileira = novo("Frame", {
		Position = UDim2.fromOffset(0, 34),
		Size = UDim2.fromOffset(0, 96),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = caixa,
	}, {
		novo("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 10),
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local cartoes: { [string]: Cartao } = {}
	for i, t in ipairs(ORDEM) do
		if slots[t] then
			local c = HudTemas.cartao(fileira, if t == "Clique" or t == "Shift" then 66 else 92, laranja)
			c.frame.LayoutOrder = i
			c.frame.BackgroundColor3 = Color3.fromRGB(40, 18, 4)
			cartoes[t] = c
		end
	end
	local piscar = 0
	return {
		atualizar = function(s, inf, dt)
			for t, c in pairs(cartoes) do
				c.atualizar(s[t])
			end
			local pct = math.floor(inf.vida * 100 + 0.5)
			integridade.Text = string.format("INTEGRIDADE %d%%", pct)
			piscar += dt
			if pct <= 25 then
				cabecalho.Text = if math.floor(piscar * 3) % 2 == 0 then "ALERTA: DANO CRÍTICO" else ""
				cabecalho.TextColor3 = Color3.fromRGB(255, 70, 50)
			else
				cabecalho.Text = if inf.voando then "SISTEMAS ONLINE · VOO" else "SISTEMAS ONLINE · NO CHÃO"
				cabecalho.TextColor3 = laranja
			end
		end,
		destruir = function()
			caixa:Destroy()
		end,
	}
end

-- Cronomante: círculo rúnico girando -------------------------------------------------

local function cronomante(pai: Frame, slots: { [string]: Slot }, _info: Info): Mostrador
	local laranja = Color3.fromRGB(255, 160, 60)
	local diametro = 236
	local base = novo("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(diametro + 90, diametro),
		BackgroundTransparency = 1,
		Parent = pai,
	})
	local disco = novo("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(diametro, diametro),
		BackgroundColor3 = Color3.fromRGB(25, 12, 6),
		BackgroundTransparency = 0.3,
		Parent = base,
	}, { canto(UDim.new(1, 0)), borda(laranja, 3) })

	-- anel externo com marcas que giram
	local anel = novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.9, 0.9),
		BackgroundTransparency = 1,
		Parent = disco,
	}, { canto(UDim.new(1, 0)), borda(laranja, 1.5, 0.3) })
	local marcas = 36
	for i = 1, marcas do
		local a = (i / marcas) * math.pi * 2
		local longa = i % 3 == 0
		novo("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + math.cos(a) * 0.47, 0.5 + math.sin(a) * 0.47),
			Size = UDim2.fromOffset(if longa then 3 else 2, if longa then 12 else 6),
			Rotation = math.deg(a) + 90,
			BackgroundColor3 = laranja,
			BackgroundTransparency = if longa then 0 else 0.4,
			BorderSizePixel = 0,
			Parent = anel,
		})
	end
	-- estrela de dois quadrados girando ao contrário
	local estrela = novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.62, 0.62),
		BackgroundTransparency = 1,
		Parent = disco,
	})
	for _, rot in ipairs({ 0, 45 }) do
		novo("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.72, 0.72),
			Rotation = rot,
			BackgroundTransparency = 1,
			Parent = estrela,
		}, { borda(laranja, 1.5, 0.15) })
	end
	novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.98, 0.98),
		BackgroundTransparency = 1,
		Parent = estrela,
	}, { canto(UDim.new(1, 0)), borda(laranja, 1, 0.5) })

	local cartoes: { [string]: Cartao } = {}
	local function colocar(t: string, tamanho: number, pos: UDim2, paiCartao: Instance)
		if not slots[t] then
			return
		end
		local c = HudTemas.cartao(paiCartao, tamanho, laranja, "redondo")
		c.frame.AnchorPoint = Vector2.new(0.5, 0.5)
		c.frame.Position = pos
		c.frame.ZIndex = 5
		cartoes[t] = c
	end
	colocar("Q", 70, UDim2.fromScale(0.5, 0.17), disco)
	colocar("E", 70, UDim2.fromScale(0.5, 0.83), disco)
	colocar("R", 82, UDim2.fromScale(0.5, 0.5), disco)
	-- clique e esquiva ficam ao lado do círculo
	colocar("Clique", 58, UDim2.new(0, 30, 0.33, 0), base)
	colocar("Shift", 58, UDim2.new(0, 30, 0.67, 0), base)

	local angulo = 0
	return {
		atualizar = function(s, _inf, dt)
			angulo = (angulo + dt * 12) % 360
			anel.Rotation = angulo
			estrela.Rotation = -angulo * 0.6
			for t, c in pairs(cartoes) do
				c.atualizar(s[t])
			end
		end,
		destruir = function()
			base:Destroy()
		end,
	}
end

-- Titã: painel do Núcleo com os golpes e o contador de Estilhaços -------------------------------------------------

local function tita(pai: Frame, slots: { [string]: Slot }, info: Info): Mostrador
	local dourado = Color3.fromRGB(230, 180, 70)
	local caixa = novo("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(452, 262),
		BackgroundColor3 = Color3.fromRGB(28, 16, 36),
		BackgroundTransparency = 0.2,
		Parent = pai,
	}, { canto(UDim.new(0, 4)), borda(dourado, 2) })
	texto({
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.fromOffset(200, 22),
		Font = FONTE_TITULO,
		TextSize = 20,
		TextColor3 = dourado,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "NÚCLEO",
		Parent = caixa,
	})
	local contador = texto({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 6),
		Size = UDim2.fromOffset(160, 22),
		Font = FONTE_TITULO,
		TextSize = 18,
		TextColor3 = dourado,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = caixa,
	})
	local grade = novo("Frame", {
		Position = UDim2.fromOffset(12, 34),
		Size = UDim2.new(1, -24, 0, 150),
		BackgroundTransparency = 1,
		Parent = caixa,
	}, {
		novo("UIGridLayout", {
			CellSize = UDim2.fromOffset(138, 70),
			CellPadding = UDim2.fromOffset(6, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	type Encaixe = { cartao: Cartao, gema: Frame, brilho: Frame }
	local encaixes: { [string]: Encaixe } = {}
	for i, t in ipairs({ "Q", "E", "R", "C", "V", "G" }) do
		local s = slots[t]
		local cor = (s and s.cor) or dourado
		local c = HudTemas.cartao(grade, 66, cor)
		c.frame.LayoutOrder = i
		-- gema: losango colorido à direita do cartão
		local brilho = novo("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.36, 0),
			Size = UDim2.fromOffset(22, 22),
			Rotation = 45,
			BackgroundColor3 = cor,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = c.frame,
		})
		local gema = novo("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -13, 0.36, 0),
			Size = UDim2.fromOffset(16, 16),
			Rotation = 45,
			BackgroundColor3 = cor,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = c.frame,
		}, {
			novo("UIGradient", {
				Color = ColorSequence.new(clarear(cor, 0.6), cor),
				Rotation = 90,
			}),
		})
		-- o nome fica à esquerda para não cobrir a gema
		local nome = c.frame:FindFirstChild("Nome") :: TextLabel?
		local seg = c.frame:FindFirstChild("Segurar") :: TextLabel?
		if nome then
			nome.TextXAlignment = Enum.TextXAlignment.Left
			nome.AnchorPoint = Vector2.new(0, 1)
			nome.Size = UDim2.new(1, -44, 0, 26)
		end
		if seg then
			seg.TextXAlignment = Enum.TextXAlignment.Left
			seg.AnchorPoint = Vector2.new(0, 1)
			seg.Size = UDim2.new(1, -8, 0, 12)
			seg.TextTruncate = Enum.TextTruncate.None
			seg.TextScaled = true
		end
		encaixes[t] = { cartao = c, gema = gema, brilho = brilho }
	end

	-- clique, investida e Ascensão embaixo
	local baixo = novo("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 12, 1, -10),
		Size = UDim2.new(1, -24, 0, 62),
		BackgroundTransparency = 1,
		Parent = caixa,
	}, {
		novo("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local extras: { [string]: Cartao } = {}
	for i, t in ipairs({ "Clique", "Shift", "X" }) do
		if slots[t] then
			local c = HudTemas.cartao(baixo, 62, info.cor)
			c.frame.LayoutOrder = i
			extras[t] = c
		end
	end

	local tempo = 0
	return {
		atualizar = function(s, inf, dt)
			tempo += dt
			for t, e in pairs(encaixes) do
				local slot = s[t]
				local nome = e.cartao.frame:FindFirstChild("Nome") :: TextLabel?
				e.cartao.atualizar(slot)
				if nome then
					nome.Position = UDim2.new(0, 6, 1, if slot and slot.segurar then -16 else -6)
				end
				local tem = slot ~= nil and not slot.bloqueado
				e.gema.BackgroundTransparency = if tem then 0 else 0.75
				e.brilho.BackgroundTransparency = if tem then 0.55 + 0.2 * math.sin(tempo * 3) else 1
			end
			for t, c in pairs(extras) do
				c.atualizar(s[t])
			end
			contador.Text = string.format("%d/%d ◆ ESTILHAÇOS", inf.joias, Balanceamento.ESTILHACOS.total)
		end,
		destruir = function()
			caixa:Destroy()
		end,
	}
end

HudTemas.temas = {
	Padrao = padrao,
	Forja = forja,
	Cronomante = cronomante,
	Tita = tita,
	Soberano = padrao,
} :: { [string]: Tema }

return HudTemas
