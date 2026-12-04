--!strict
-- Tipos compartilhados pelos kits de golpes.
--
-- Cada kit (um ModuleScript com o id do personagem, ex.: ForjaSolar) devolve uma tabela
-- tecla -> { toque, segurarInicio, segurarFim }. Quem não tem a função usa a do Comum.

export type Estado = {
	combo: number,
	ultimoClique: number,
	dados: { [string]: any }, -- espaço livre para cada kit guardar o que precisar
}

export type Ctx = {
	jogador: Player,
	personagem: Model,
	raiz: BasePart,
	humanoid: Humanoid,
	id: string?,
	tecla: string,
	def: { [string]: any }, -- números do golpe em Balanceamento.KITS
	escala: number,
	estado: Estado,
	mira: () -> Vector3, -- para onde o jogador está mirando agora
	segurando: () -> boolean, -- ainda está segurando a tecla?
	mao: () -> Vector3, -- posição da mão direita
	peito: () -> Vector3,
	frente: () -> Vector3, -- direção da mira no plano do chão
	-- combos de sequência: a tecla usada antes desta foi `tecla`, há no máximo `janela` s?
	depois: (tecla: string, janela: number?) -> boolean,
	-- mostra o nome do combo na tela de quem fez (e toca o som)
	anunciar: (nome: string) -> (),
}

export type Acao = {
	toque: ((ctx: Ctx) -> ())?,
	segurarInicio: ((ctx: Ctx) -> ())?,
	segurarFim: ((ctx: Ctx, tempo: number) -> ())?,
}

export type Kit = { [string]: Acao }

return {}
