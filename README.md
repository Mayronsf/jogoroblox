# jogoroblox

Jogo de Roblox assimétrico: um jogador sorteado vira o tirano cósmico e os outros são heróis. As vagas vazias viram bots.

## Estado atual

- **Lobby "O Último Bastião":** ilha flutuante com céu estrelado, a Fenda no céu, praça circular, 8 monólitos (um por vaga), portal central, escadaria até o Trono Vazio, gárgulas aladas, colunata com estandartes, braseiros e um castelo em ruínas ao fundo.
- **Modelagem de personagens (12 modelos voxel — 1 Vilão + 11 Heróis com nomes próprios):**
  - Malhas voxel em `.fbx` geradas no Blender com textura de paleta embutida, separadas nas 15 partes do rig R15 + peças emissivas (`Neon_*`).
  - **Soberano de Ferro (`Soberano`)** — Vilão chefe em escala R15 normal (~6,0 studs): armadura de aço, máscara metálica, capuz/capa verde-esmeralda e energia arcana.
  - **Forja Solar (`ForjaSolar`)** — Dano: armadura tecnológica vermelho/dourado com reator ciano e propulsores.
  - **Tecelão Noturno (`Tecelao`)** — Controle: traje acrobático vermelho/azul-marinho com lentes brancas e lançadores nos pulsos.
  - **Cronomante (`Cronomante`)** — Controle: túnica índigo, medalhão verde do tempo, capa vermelha em camadas e mandalas laranja.
  - **Corsário Estelar (`Corsario`)** — Dano: jaqueta vinho, máscara espacial com visor vermelho e pistolas elementais duplas.
  - **Arauto do Trovão (`Arauto`)** — Dano: armadura nórdica aço com discos prateados, capa vermelha e machado-martelo elétrico.
  - **Autômato Solar (`Automato`)** — Controle: corpo sintético verde/carmesim com gema solar na testa e capa dourada.
  - **Dama do Caos (`DamaDoCaos`)** — Controle: sobretudo escarlate, tiara pontiaguda e esferas de magia caótica nas mãos.
  - **Colosso de Aço (`Colosso`)** — Tanque em escala 1,35x (~7,3 studs): armadura pesada vermelho/dourado com grande reator e punhos colossais.
  - **Artilheiro Blindado (`Artilheiro`)** — Dano: armadura tática chumbo/prata com visor vermelho e canhão giratório no ombro.
  - **Olho de Rapina (`Rapina`)** — Dano: traje tático grafite e roxo, óculos táticos, aljava nas costas e arco composto com flecha.
  - **Fúria Esmeralda (`Furia`)** — Tanque em escala 1,45x (~8,7 studs): gigante musculoso verde com bermuda roxa rasgada e punhos colossais.
- **Scripts:**
  - `src/server/LobbyMonolitos.server.luau`: acende uma runa por jogador no servidor.
  - `src/client/LobbyAmbiente.client.luau`: anima as rochas flutuantes, o portal e a Fenda. Respeita a opção de movimento reduzido.
  - `src/server/Personagens/Dados.luau`: medidas exatas (centros, tamanhos, juntas e peças neon) geradas automaticamente a partir do Blender.
  - `src/server/Personagens/Montador.luau`: monta um `Model` jogável em rig R15 (`Humanoid`, `HumanoidRootPart`, `Motor6D`, `RigAttachment` e `WeldConstraint` para as peças neon) a partir das `MeshPart`s importadas do `.fbx`.

## Estrutura

```
place/                 o place do Roblox (.rbxl): mapa, modelos e iluminação
modelagem/             gerador Blender (.py), definição dos 8 personagens e saída (.fbx + prévias)
src/server/            scripts do servidor (ServerScriptService)
src/client/            scripts do cliente (StarterPlayerScripts)
default.project.json   mapeamento do Rojo
```

O mapa fica no arquivo `.rbxl` dentro de `place/`. Os scripts ficam em `src/` como texto, para dar para revisar e juntar as mudanças pelo Git.

## Como trabalhar

1. Clone o repositório.
2. Abra `place/Lobby.rbxl` no Roblox Studio.
3. Instale o [Rojo](https://rojo.space) (plugin no Studio e programa no computador) e rode `rojo serve` na pasta do projeto. Os scripts de `src/` passam a sincronizar com o Studio em tempo real.
4. Para mexer no mapa ao mesmo tempo, usem o **Team Create** do Studio. O Git não junta duas edições diferentes do mesmo `.rbxl`, então combinem quem salva o arquivo do place antes de fazer commit.

## Como importar e montar os personagens no Studio

1. No Roblox Studio, abra **Home > Import 3D** e importe cada arquivo de `modelagem/saida/fbx/<Id>.fbx` (os `.fbx` já saem orientados em `+Y` para cima, `-Z` frente, escala em studs e paleta embutida).
2. Coloque os 12 modelos importados dentro de uma pasta no Studio (por exemplo `ServerStorage.ModelosPersonagens`), mantendo o nome do ID (`Soberano`, `ForjaSolar`, `Tecelao`, `Cronomante`, `Corsario`, `Arauto`, `Automato`, `DamaDoCaos`, `Colosso`, `Artilheiro`, `Rapina`, `Furia`).
3. No servidor, use `Montador.montar(id, origem)` ou `Montador.aplicarNoJogador(player, id, pastaModelos, destinoChao)` para gerar o personagem R15 completo.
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
