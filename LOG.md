# Log do projeto

Tudo o que já foi feito, em ordem. Commits entre parênteses.

## 04/12/2026

### Mayron: Lobby
- Lobby "O Último Bastião": scripts dos monólitos e do ambiente, projeto Rojo e README (`d9ce920`).
- Lobby "Dia do Juízo": concepts, texturas, scripts de interação e HUD Art Déco (`b81a221`).

### Ryan: personagens
- Modelagem em Blender (`modelagem/gerar.py`) dos 30 personagens originais em voxel, exportados em FBX com prévias e `Dados.luau` (`f8fa1bc`, `14ef9a9`, `2d9b6ea`).
- Armadura quebrável, rasgos e ferimentos em 3 estágios; Titã Eterno e Tocha Humano (`d254802`).
- Montador R15: monta o modelo FBX no jogador.

### Ryan: combate
- Base do combate: golpe, pesado, esquiva, bloqueio (F) com guarda, carregar segurando, combos de sequência, status (lento, preso, atordoado, suspenso, marcado, invertido), escudo, cura, voo com propulsores, Campo de Treino com robôs, câmera em primeira pessoa e 39 sons (`538c119`).
- Soberano de Ferro: kit completo, servos, 4 fases da armadura (75/50/25%) e roubo de poderes (derrota um herói, segura F, o R dele vira o seu V) (`73e63da`).
- Animações dos golpes no código (`7a6fd43`).
- 30 modelos enviados por Open Cloud e colocados em `ServerStorage.ModelosPersonagens`; câmera na altura dos olhos (`6cd8512`).
- Kits do lote 1: Tecelão, Corsário, Arauto, Garra e Rocha (`1c0d855`).
- Kits do lote 2: Autômato, Dama do Caos, Colosso, Artilheiro e Rapina; empurrões para baixo encurtados, porque atravessavam o chão (`79f3d92`).

## 05/12/2026

### Mayron: Lobby, HUD e Partida
- Lobby integrado ao combate: portal 3D para a Arena de Treino, elenco e Eras (`7f0db9d`).
- Mapa 3D do Lobby Catedral em `place/Lobby.rbxl` (`ad76923`).
- 30 modelos voxel para HUD e gameplay (`MontadorVoxel`) e o loop completo da Partida: Frentes, tela do Tirano, IA, 4 arenas e elenco pós-jogo (`6f092db`).
- Emotes 3D, skins, DataStore e Placar de Líderes (`316ee17`); placas dos bonecos corrigidas (`357aa4a`).

### Ryan: kits e vitória dos vilões
- Lote 3: Estrela, Asa Estelar, Raio Rubi, Tempesta e Magnético. Banner de combo abaixo da mira e faixa da Era mais legível. Criado o `AGENTS.md` com Rojo, Team Create e MCP (`1a0c385`).
- Lote 4: Saltador, Mentor, Baralho, Fênix e Sifão. Investidas (Sifão, Asa Estelar) passam a acertar alvos grandes no caminho (`8fd9057`).
- Lote 5: Camaleão, Elástico, Invisível e Tocha Humano. A forma Chama Viva entra na tecla **C** (o T é da Loja). Módulos `TrocaForma` e `Visual` (invisibilidade) (`515988c`).
- Joias do Titã: Era (Cronomante) e Pensamento (Autômato) caem no chão quando o portador morre; o Titã encosta para pegar e libera o V e o G. Corrigida a Partida, que trocava as joias por ids errados e desligava os golpes do Titã (`3c78097`).
- Ritual Arcano (3 altares, 8 s cada, 80 de dano zera) e Coroação (10 s no trono, herói perto pausa) com vitória do Tirano na Partida (`b544ed1`).
- Roubo do Cronomante vale também com golpe final das tropas do vilão; janela de 10 s; a batalha ganha +60 s quando o Ritual começa (`c0b8673`). **Testado numa partida inteira: o Soberano venceu pela Coroação.**
- `LOG.md` e `TAREFAS-MAYRON.md` (`1004c95`).
- Kit do Fúria Esmeralda (Tanque): Pancada / Onda de choque, Salto / Salto altíssimo e Fúria; combos TERREMOTO e ESMAGA. Com ele, os 28 heróis têm kit.

### Outros
- Mayron virou colaborador do jogo publicado (Team Create).
- O Rojo do Ryan fica ligado; o Mayron mexe no 3D pelo Team Create.

## 06/12/2026

### Ryan: afastar do jogo de referência
- Contador de dano total no combo (`4bdb316`) e barra de efeitos ativos acima da vida (`6c647d9`), ideias tiradas de uma partida gravada do *Infinite Wrath*.
- Grupos do elenco com nome de marca renomeados: Vanguarda, Os Despertos, Círculo dos Quatro (`87ec022`).
- Joias do Titã substituídas pelos **Estilhaços do Núcleo** e pela **Ascensão [X]**, no lugar das 6 joias coloridas e do estalo (`8e20b53`, `9b007b4`).

### Mayron: Lobby no Team Create, IA do Soberano, câmera 3ª pessoa e nomes originais
- Mapa 3D do Lobby Catedral (`Workspace.Lobby`, `SpawnLocation`, `Lighting`/`Atmosphere`/`Bloom`/`ColorCorrection`) levado para o jogo do Team Create (salvo na nuvem), eliminando o `Infinite yield ... Lobby`.
- IA do Soberano em `Partida.server.luau`: etiqueta `Personagem` nos bots para integração com `Alvos.todos()` / `Ritual.luau`, foco e absorção do Cronomante caído (`Soberano.tentarAbsorver`), ativação dos 3 altares do Ritual Arcano e permanência no `TronoCoroacao` até a Coroação; corrigido também o respawn de heróis para voltarem à Arena em vez do Lobby durante a batalha.
- Câmera do combate (`Camera.client.luau`): padrão em **3ª pessoa** (~12 studs) com zoom livre via scroll para **1ª pessoa** quando o jogador preferir.
- Iluminação adaptativa no cliente (`LobbyAmbiente.client.luau`): luz clara nas Arenas de Batalha e Treino, mantendo a atmosfera sombria da Catedral no Lobby.
- Nomes de marca removidos em `src/`: **Wakanda** → **Vale de Kiraha** (`ValeDeKiraha`) e **Latvéria** → **Cidadela de Varnak** (`CidadelaDeVarnak`) em `Partida.server.luau`, `PartidaHUD.client.luau` e `ElencoDados.luau`.

## O que falta

| Parte | Quem | Onde |
|---|---|---|
| Testar a partida do Soberano IA (Ritual/Coroação) e do Titã até pegar as joias | Mayron / Ryan | Play no Team Create |
| Modelagem detalhada das Arenas de Batalha e portais de transição entre frentes | Mayron | `Partida.server.luau` / Team Create |
