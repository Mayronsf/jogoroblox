--!strict
-- Bloqueio (F): o cliente avisa quando aperta e solta; aqui ficam a guarda, a lentidão
-- e a volta da guarda. A redução do dano está em Dano.aplicar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Alvos = require(script.Parent.Alvos)
local Remotos = require(script.Parent.Remotos)
local Status = require(script.Parent.Status)
local Soberano = require(script.Parent.Kits.Soberano)

local B = Balanceamento.BLOQUEIO

local soltouEm: { [Model]: number } = {}

local function podeBloquear(c: Model): boolean
	return Alvos.vivo(c)
		and c:GetAttribute("PersonagemId") ~= nil
		and not Status.atordoado(c)
		and c:GetAttribute("Voando") ~= true
		and (c:GetAttribute("Guarda") :: number? or B.guarda) > 0
end

Remotos.Bloqueio.OnServerEvent:Connect(function(jogador: Player, ligar: any)
	local c = jogador.Character
	if not c or typeof(ligar) ~= "boolean" then
		return
	end
	-- Soberano em cima de herói caído: F rouba o poder em vez de bloquear
	if ligar and Soberano.tentarAbsorver(c) then
		return
	end
	if ligar and podeBloquear(c) then
		c:SetAttribute("Bloqueando", true)
	elseif not ligar and c:GetAttribute("Bloqueando") then
		c:SetAttribute("Bloqueando", nil)
		soltouEm[c] = os.clock()
	end
	Status.recalcular(c)
end)

local acumulado = 0
RunService.Heartbeat:Connect(function(dt)
	acumulado += dt
	if acumulado < 0.2 then
		return
	end
	local passo = acumulado
	acumulado = 0
	local t = os.clock()
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		if c and c:GetAttribute("PersonagemId") ~= nil then
			local guarda = (c:GetAttribute("Guarda") :: number?) or B.guarda
			if c:GetAttribute("Bloqueando") == true then
				if not podeBloquear(c) then
					c:SetAttribute("Bloqueando", nil)
					soltouEm[c] = t
					Status.recalcular(c)
				end
			elseif guarda < B.guarda then
				local desde = soltouEm[c] or 0
				local quebrouEm = (c:GetAttribute("GuardaQuebradaEm") :: number?) or 0
				if t - desde >= B.esperaRegen and t - quebrouEm >= B.atordoadoAoQuebrar then
					c:SetAttribute("Guarda", math.min(B.guarda, guarda + B.regenPorSegundo * passo))
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(p)
	if p.Character then
		soltouEm[p.Character] = nil
	end
end)
