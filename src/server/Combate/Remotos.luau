--!strict
-- Cria os canais entre cliente e servidor em ReplicatedStorage.CombateRemotos.
-- Fica fora de ReplicatedStorage.Combate de propósito: aquela pasta é do Rojo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local pasta = Instance.new("Folder")
pasta.Name = "CombateRemotos"

local function evento(nome: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = nome
	r.Parent = pasta
	return r
end

local function eventoRapido(nome: string): UnreliableRemoteEvent
	local r = Instance.new("UnreliableRemoteEvent")
	r.Name = nome
	r.Parent = pasta
	return r
end

local Remotos = {
	-- cliente -> servidor
	Golpe = evento("Golpe"), -- (tecla, fase, mira)
	Mira = eventoRapido("Mira"), -- (mira) enquanto segura uma tecla
	Voo = evento("Voo"), -- (ligar)
	Esquiva = evento("Esquiva"), -- ()
	Bloqueio = evento("Bloqueio"), -- (ligar)
	-- servidor -> cliente
	Impulso = evento("Impulso"), -- (velocidade, duracao)
	NumeroDano = eventoRapido("NumeroDano"), -- (posicao, valor, cor)
	Aviso = evento("Aviso"), -- (texto)
	ComboNome = evento("ComboNome"), -- (nome) combo de sequência que saiu
	Animar = evento("Animar"), -- (personagem, tecla, fase) para todos animarem o golpe
}

pasta.Parent = ReplicatedStorage

return Remotos
