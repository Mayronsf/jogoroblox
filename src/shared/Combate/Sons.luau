--!strict
-- Toca os efeitos sonoros do combate. Funciona no servidor (todos ouvem, no lugar do golpe)
-- e no cliente (só quem jogou ouve, para a interface).
--
-- Sons.tocar("soco", posicao)  -> escolhe uma das variações soco_1..soco_4 sozinho.
-- Sons.loop("raio_loop", parte) -> devolve uma função que para o som.

local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local IDS = require(script.Parent:WaitForChild("SonsIds"))

local Sons = {}

-- volume de cada som (1 = normal)
local VOLUME: { [string]: number } = {
	golpe_ar = 0.5,
	soco = 0.8,
	metal_acerto = 0.6,
	tiro_energia = 0.6,
	raio_loop = 0.5,
	propulsor_loop = 0.9,
	explosao = 0.9,
	joia = 1.5,
	ui_hover = 0.35,
	ui_clique = 0.5,
}

-- alcance em studs em que o som some
local ALCANCE = 140

local variacoes: { [string]: { number } } = {}
for nome, id in pairs(IDS) do
	local base = string.match(nome, "^(.-)_%d+$")
	if base and id ~= 0 then
		variacoes[base] = variacoes[base] or {}
		table.insert(variacoes[base], id)
	end
end

local function idDe(nome: string): number?
	local direto = IDS[nome]
	if direto and direto ~= 0 then
		return direto
	end
	local lista = variacoes[nome]
	if lista and #lista > 0 then
		return lista[math.random(1, #lista)]
	end
	return nil
end

local function baseDe(nome: string): string
	return string.match(nome, "^(.-)_%d+$") or nome
end

local function criarSom(nome: string, id: number, volume: number?): Sound
	local s = Instance.new("Sound")
	s.Name = nome
	s.SoundId = "rbxassetid://" .. id
	s.Volume = (volume or 1) * (VOLUME[baseDe(nome)] or 1)
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 12
	s.RollOffMaxDistance = ALCANCE
	s.PlaybackSpeed = 1 + (math.random() - 0.5) * 0.08 -- variação leve para não cansar
	return s
end

-- onde: posição no mundo, uma parte (o som acompanha) ou nil (som da interface, só no cliente)
function Sons.tocar(nome: string, onde: (Vector3 | BasePart)?, volume: number?)
	local id = idDe(nome)
	if not id then
		return
	end
	local s = criarSom(nome, id, volume)
	if onde == nil then
		if RunService:IsClient() then
			s.Parent = SoundService
			s.Ended:Once(function()
				s:Destroy()
			end)
			s:Play()
			Debris:AddItem(s, 12)
		end
		return
	end
	local pai: Instance
	if typeof(onde) == "Vector3" then
		local a = Instance.new("Attachment")
		a.WorldPosition = onde
		a.Parent = workspace.Terrain
		Debris:AddItem(a, 10)
		pai = a
	else
		pai = onde
	end
	s.Parent = pai
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
	Debris:AddItem(s, 10)
end

-- Som contínuo preso numa parte. Devolve a função que para o som (com um sumiço curto).
function Sons.loop(nome: string, parte: BasePart, volume: number?): () -> ()
	local id = idDe(nome)
	if not id then
		return function() end
	end
	local s = criarSom(nome, id, volume)
	s.Looped = true
	s.Parent = parte
	s:Play()
	return function()
		if not s.Parent then
			return
		end
		local inicio = s.Volume
		task.spawn(function()
			for i = 1, 6 do
				s.Volume = inicio * (1 - i / 6)
				task.wait(0.03)
			end
			s:Destroy()
		end)
	end
end

return Sons
