# jogoroblox

Jogo de Roblox assimétrico: um jogador sorteado vira o tirano cósmico e os outros são heróis. As vagas vazias viram bots.

## Estado atual

- **Lobby "O Último Bastião":** ilha flutuante com céu estrelado, a Fenda no céu, praça circular, 8 monólitos (um por vaga), portal central, escadaria até o Trono Vazio, gárgulas aladas, colunata com estandartes, braseiros e um castelo em ruínas ao fundo.
- **Modelagem de personagens (30 modelos voxel — 2 Vilões + 28 modelos de Heróis com nomes próprios):**
  - Malhas voxel em `.fbx` geradas no Blender com textura de paleta embutida, separadas nas 15 partes do rig R15 + peças emissivas (`Neon_*`).
  - **Vilões (2):** **Soberano de Ferro (`Soberano`)** (escala R15 normal, ~6,0 studs) e **Titã Eterno (`Tita`)** (escala 1,5x, ~8,8 studs, com armadura dourada, espada de lâmina dupla e manopla das 6 gemas).
  - **Vanguarda (13):** **Forja Solar (`ForjaSolar`)**, **Tecelão Noturno (`Tecelao`)**, **Cronomante (`Cronomante`)**, **Corsário Estelar (`Corsario`)**, **Arauto do Trovão (`Arauto`)**, **Autômato Solar (`Automato`)**, **Dama do Caos (`DamaDoCaos`)**, **Colosso de Aço (`Colosso`, 1,35x)**, **Artilheiro Blindado (`Artilheiro`)**, **Olho de Rapina (`Rapina`)**, **Fúria Esmeralda (`Furia`, 1,45x)**, **Sentinela da Estrela (`Estrela`)** e **Asa Estelar (`AsaEstelar`)**.
  - **Os Despertos (10):** **Garra Selvagem (`Garra`)**, **Raio Rubi (`RaioRubi`)**, **Dama dos Ventos (`Tempesta`)**, **Senhor Magnético (`Magnetico`)**, **Saltador Azul (`Saltador`)**, **Mentor Mental (`Mentor`)**, **Ás Cinético (`Baralho`)**, **Chama Psíquica (`Fenix`)**, **Toque Rebelde (`Sifao`)** e **Face Branca (`Camaleao`)**.
  - **Círculo dos Quatro (5 modelos):** **Mente Elástica (`Elastico`)**, **Escudo Astral (`Invisivel`)**, **Chama Viva (`TochaHumano` ↔ `Tocha`, com troca de forma via `Montador.trocarForma`)** e **Montanha Viva (`Rocha`, 1,35x)**.
- **Scripts:**
  - `src/server/LobbyMonolitos.server.luau`: acende uma runa por jogador no servidor.
  - `src/client/LobbyAmbiente.client.luau`: anima as rochas flutuantes, o portal e a Fenda. Respeita a opção de movimento reduzido.
  - `src/server/Personagens/Dados.luau`: medidas exatas (centros, tamanhos, juntas, placas quebráveis e peças neon) geradas automaticamente a partir do Blender.
  - `src/server/Personagens/Montador.luau`: monta um `Model` jogável em rig R15 (`Humanoid`, `HumanoidRootPart`, `Motor6D`, `RigAttachment`, peças de armadura quebrável e `WeldConstraint` para as peças neon) a partir das `MeshPart`s importadas do `.fbx`.
  - `src/server/Personagens/ArmaduraQuebravel.luau`: escuta `Humanoid.HealthChanged` e solta fisicamente com faíscas as camadas externas de armadura/traje em **75%**, **50%** e **25% de vida** (e reconstrói ao curar). Nos heróis de roupa/traje (e no `Furia`), as peças `Dano_*` começam invisíveis e vão revelando **rasgos no traje, arranhões e ferimentos** nesses mesmos estágios (geradas por `marcas_de_batalha` em `modelagem/personagens/_detalhes.py`).

## Combate (etapa 1: base)

Os números de todos os golpes ficam em `src/shared/Combate/Balanceamento.luau` (vida por função, recargas, dano, voo, regras de controle no vilão e de cura). Para balancear, mude só esse arquivo.

| Tecla | Toque | Segurar (mais de 0,3 s) |
|---|---|---|
| Clique | Combo de 3 golpes | Golpe carregado |
| Q / E / R / C / V / G | Golpe do personagem | Versão forte, quando o golpe tiver |
| Shift | Esquiva (vilão: investida) | — |
| Espaço 2× | Liga/desliga o voo (só quem voa) | Voando: Espaço sobe, Ctrl desce |

- **Servidor (`src/server/Combate/`):** `Combate.server.luau` confere cargas, recarga, especial e joias antes de rodar o golpe. `Dano`, `Status`, `Alvos`, `Efeitos` e `Voo` são as regras comuns, e `Kits/<Id>.luau` tem os golpes de cada personagem. Já prontos: **Forja Solar**, **Cronomante** e **Titã Eterno** (4 joias iniciais).
- **Cliente (`src/client/Combate/`):** `Controles` (teclas e botões no celular), `Voo` (propulsores) e `Hud` com os mostradores de `HudTemas` (círculo rúnico do Cronomante, visor do Forja e manopla do Titã).
- **Campo de Treino (`src/server/Treino/`):** no lobby, o botão **CAMPO DE TREINO** abre a tela de seleção (`Selecao.client.luau`): elenco por grupo, números, modelo girando e **VER GOLPES** (Tab). Confirmando, o jogador vai para uma arena longe do lobby com linha de tiro (20/40/60/90 m), grupo de bonecos, alvo móvel, chefão de treino (regras de controle do vilão), aliado de treino (escudos), torres e anéis de voo. Lá dentro: trocar personagem, encher especial, curar, zerar recargas e voltar ao lobby. A tela de seleção mostra os modelos de verdade quando os `.fbx` estão em `ServerStorage.ModelosPersonagens`.
- **Teste no Studio:** aparecem dois bonecos que medem o dano por segundo. Comandos no chat: `/heroi <Id>`, `/lado vilao|heroi`, `/especial`, `/curar`, `/contagem <seg>`, `/joias tudo` e `/boneco`.

## Estrutura

```
place/                 o place do Roblox (.rbxl): mapa, modelos e iluminação
modelagem/             gerador Blender (.py), definição dos 8 personagens e saída (.fbx + prévias)
src/server/            scripts do servidor (ServerScriptService)
src/shared/            módulos comuns (ReplicatedStorage), como o balanceamento do combate
src/client/            scripts do cliente (StarterPlayerScripts)
default.project.json   mapeamento do Rojo
```

O mapa fica no arquivo `.rbxl` dentro de `place/`. Os scripts ficam em `src/` como texto, para dar para revisar e juntar as mudanças pelo Git.

## Como trabalhar

> Usa IA (Claude, Codex, Cursor)? O passo a passo de Rojo, Team Create e MCP do Studio está no [`AGENTS.md`](AGENTS.md).

1. Clone o repositório.
2. Abra `place/Lobby.rbxl` no Roblox Studio.
3. Instale o [Rojo](https://rojo.space) (plugin no Studio e programa no computador) e rode `rojo serve` na pasta do projeto. Os scripts de `src/` passam a sincronizar com o Studio em tempo real.
4. Para mexer no mapa ao mesmo tempo, usem o **Team Create** do Studio. O Git não junta duas edições diferentes do mesmo `.rbxl`, então combinem quem salva o arquivo do place antes de fazer commit.

## Como importar e montar os personagens no Studio

1. No Roblox Studio, abra **Home > Import 3D** e importe cada arquivo de `modelagem/saida/fbx/<Id>.fbx` (os `.fbx` já saem orientados em `+Y` para cima, `-Z` frente, escala em studs e paleta embutida).
2. Coloque os 30 modelos importados dentro de uma pasta no Studio (por exemplo `ServerStorage.ModelosPersonagens`), mantendo o nome do ID definido em `Dados.luau` (`Soberano`, `Tita`, `TochaHumano`, `Tocha`, `Estrela`, `AsaEstelar`, `Garra`, etc.).
3. No servidor, use `Montador.montar(id, origem)`, `Montador.aplicarNoJogador(player, id, pastaModelos, destinoChao)` ou `Montador.trocarForma(player, novoId, pastaModelos)` (para transformações em jogo, como `TochaHumano` ↔ `Tocha`).
4. Para editar qualquer personagem e regenerar os `.fbx`, prévias e `Dados.luau`, rode:

```powershell
blender -b -P modelagem/gerar.py
```

Para renderizar só a prévia rápida de um personagem durante edição:

```powershell
blender -b -P modelagem/gerar.py -- --so soberano
```

## Regras do projeto

- Nada de personagens, nomes ou cenários de outras marcas (Marvel, etc.). Todo o elenco é original.
- Modelos da Creator Store só de criadores verificados e sempre sem scripts. Já apareceu um skybox grátis com código malicioso escondido.
