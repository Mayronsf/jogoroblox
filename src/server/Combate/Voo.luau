--!strict
-- Propulsores no servidor: quem decide se pode voar e quanto sobra na barra.
-- O cliente só move o personagem enquanto o atributo "Voando" estiver ligado.
--
-- Atributos no personagem: Voa (pode voar), Voando, Propulsores (0-100), Esgotado.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Alvos = require(script.Parent.Alvos)
local Remotos = require(script.Parent.Remotos)
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))

-- som dos propulsores enquanto voa
local pararSomVoo: { [Model]: () -> () } = {}

local V = Balanceamento.VOO

local noChaoDesde: { [Model]: number } = {}
-- valor exato guardado aqui; o atributo só é atualizado a cada meio ponto para poupar rede
local interno: { [Model]: number } = {}
local publicado: { [Model]: number } = {}

local function numero(m: Model, nome: string, padrao: number): number
	local v = m:GetAttribute(nome)
	return if typeof(v) == "number" then v else padrao
end

Remotos.Voo.OnServerEvent:Connect(function(jogador: Player, ligar: any)
	local c = jogador.Character
	if not c or not Alvos.vivo(c) or c:GetAttribute("Voa") ~= true then
		return
	end
	if ligar ~= true then
		c:SetAttribute("Voando", false)
		return
	end
	if c:GetAttribute("Preso") == true then
		return
	end
	local prop = numero(c, "Propulsores", 0)
	if c:GetAttribute("Esgotado") == true or prop <= 1 then
		Remotos.Aviso:FireClient(jogador, "Propulsores recarregando")
		return
	end
	c:SetAttribute("Voando", true)
end)

RunService.Heartbeat:Connect(function(dt)
	local t = os.clock()
	for _, jogador in ipairs(Players:GetPlayers()) do
		local c = jogador.Character
		if c and c:GetAttribute("Voa") == true then
			local h = Alvos.humanoid(c)
			local attr = numero(c, "Propulsores", V.propulsores)
			-- se alguém mexeu no atributo (golpe tirou propulsores), vale o atributo
			local prop = if publicado[c] == attr and interno[c] then interno[c] else attr
			local voando = c:GetAttribute("Voando") == true

			if voando and (not h or h.Health <= 0 or c:GetAttribute("Preso") == true) then
				voando = false
				c:SetAttribute("Voando", false)
			end

			if voando then
				noChaoDesde[c] = nil
				local id = c:GetAttribute("PersonagemId") :: string?
				local mult = Balanceamento.personagem(id).vooGasto or 1
				prop -= V.gastoPorSegundo * mult * dt
				if prop <= 0 then
					prop = 0
					c:SetAttribute("Voando", false)
					c:SetAttribute("Esgotado", true)
				end
			elseif h and h.FloorMaterial ~= Enum.Material.Air then
				local desde = noChaoDesde[c]
				if not desde then
					desde = t
					noChaoDesde[c] = t
				end
				if t - desde >= V.esperaNoChao then
					prop = math.min(V.propulsores, prop + V.recargaPorSegundo * dt)
				end
			else
				noChaoDesde[c] = nil
			end

			local tocando = pararSomVoo[c]
			if voando and not tocando then
				local r = Alvos.raiz(c)
				if r then
					pararSomVoo[c] = Sons.loop("propulsor_loop", r)
				end
			elseif not voando and tocando then
				tocando()
				pararSomVoo[c] = nil
			end

			if c:GetAttribute("Esgotado") == true and prop >= V.minimoParaReativar then
				c:SetAttribute("Esgotado", nil)
			end
			interno[c] = prop
			if math.abs(prop - attr) >= 0.5 or prop <= 0 or prop >= V.propulsores then
				if prop ~= attr then
					c:SetAttribute("Propulsores", prop)
				end
				publicado[c] = prop
			else
				publicado[c] = attr
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(p)
	local c = p.Character
	if c then
		noChaoDesde[c] = nil
		interno[c] = nil
		publicado[c] = nil
	end
end)

return {}
