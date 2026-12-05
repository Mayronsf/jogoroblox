--!strict
-- Ajudantes visuais compartilhados pelos kits (não é um kit: nenhum personagem tem esse id).

local Visual = {}

-- guarda a transparência original de cada peça enquanto alguém está sumido
local originais: { [Model]: { [Instance]: number } } = {}
local fimDe: { [Model]: number } = {}

local function aplicar(m: Model, nivel: number)
	local guardado = originais[m]
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
			if guardado[d] == nil then
				guardado[d] = d.Transparency
			end
			d.Transparency = math.max(guardado[d], nivel)
		elseif d:IsA("Decal") then
			if guardado[d] == nil then
				guardado[d] = d.Transparency
			end
			d.Transparency = math.max(guardado[d], nivel)
		end
	end
end

function Visual.voltar(m: Model)
	local guardado = originais[m]
	if not guardado then
		return
	end
	originais[m] = nil
	fimDe[m] = nil
	for inst, t in pairs(guardado) do
		if inst.Parent then
			(inst :: any).Transparency = t
		end
	end
	m:SetAttribute("Invisivel", nil)
end

-- deixa o personagem quase transparente por `duracao` segundos (nivel 0..1)
function Visual.sumir(m: Model, duracao: number, nivel: number?)
	if not originais[m] then
		originais[m] = {}
	end
	aplicar(m, nivel or 0.85)
	m:SetAttribute("Invisivel", true)
	local fim = os.clock() + duracao
	fimDe[m] = math.max(fimDe[m] or 0, fim)
	task.delay(duracao, function()
		if fimDe[m] and os.clock() >= fimDe[m] - 0.05 then
			Visual.voltar(m)
		end
	end)
end

function Visual.sumido(m: Model): boolean
	return originais[m] ~= nil
end

return Visual
