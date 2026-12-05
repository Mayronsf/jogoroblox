--!strict
-- Troca o personagem do jogador por outra forma (TochaHumano <-> Tocha), mantendo a
-- porcentagem de vida. Não é um kit: nenhum personagem tem esse id.

local ServerScriptService = game:GetService("ServerScriptService")

local Escolha = require(script.Parent.Parent.Escolha)

local TrocaForma = {}

local ESPERA = 8 -- segundos entre trocas (o Combate zera as recargas a cada troca)

function TrocaForma.pode(jogador: Player): boolean
	local ultima = jogador:GetAttribute("TrocaFormaEm")
	return typeof(ultima) ~= "number" or os.clock() - ultima >= ESPERA
end

function TrocaForma.trocar(jogador: Player, novoId: string): Model?
	if not TrocaForma.pode(jogador) then
		return nil
	end
	local antigo = jogador.Character
	local h = if antigo then antigo:FindFirstChildOfClass("Humanoid") else nil
	local fracao = if h and h.MaxHealth > 0 then h.Health / h.MaxHealth else 1
	jogador:SetAttribute("TrocaFormaEm", os.clock())

	local pasta = Escolha.pastaModelos()
	local pastaPersonagens = ServerScriptService:FindFirstChild("Personagens")
	local moduloMontador = if pastaPersonagens then pastaPersonagens:FindFirstChild("Montador") else nil
	local novo: Model? = nil
	if moduloMontador and pasta and pasta:FindFirstChild(novoId) then
		local ok, resultado = pcall(function()
			return (require(moduloMontador :: ModuleScript) :: any).trocarForma(jogador, novoId, pasta)
		end)
		if ok then
			novo = resultado
		else
			warn("TrocaForma: " .. tostring(resultado))
		end
	end
	if not novo then
		-- sem o modelo 3D: o Escolha monta como der (voxel ou avatar)
		local cf = if antigo then antigo:GetPivot() else nil
		Escolha.aplicar(jogador, novoId, cf)
		novo = jogador.Character
	end
	-- o Combate reconfigura a forma nova com a vida cheia: devolve a porcentagem
	task.delay(0.3, function()
		local c = jogador.Character
		local hn = if c then c:FindFirstChildOfClass("Humanoid") else nil
		if hn then
			hn.Health = math.max(1, hn.MaxHealth * fracao)
		end
	end)
	return novo
end

return TrocaForma
