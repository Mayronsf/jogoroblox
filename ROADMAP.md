# Roadmap do Projeto — Dia do Juízo / Guerra das Joias

Checklist vivo das entregas do projeto para coordenação entre **Mayron** (Lobby, Cenários, HUD/UI, Fluxo de Rodadas) e **Ryan** (Personagens, Kits, Combate, Física/Animações).

> Regra do projeto: inspiração fiel à narrativa e escala cinematográfica, mantendo nomes e modelos 100% originais para evitar problemas de direitos autorais no Roblox.

---

## 1. Lobby & Experiência Inicial
- [x] **Salão do Trono 3D ("O Último Bastião")**: arquitetura gótico–Art Déco em obsidiana e bronze, vitrais escalonados, raios volumétricos, escadaria octogonal, Trono Vazio, 6 braseiros, 8 monólitos rúnicos, 4 vitrines de relíquias, 2 esferas armilares e estantes arcanas.
- [x] **Mosaico circular com Runa Verde Central** vetorial + 8 placas rúnicas externas.
- [x] **Spawn no centro do círculo verde brilhante**: Trono à frente, Placar de Líderes à esquerda, Painel de Chance de Tirano à direita e Portal da Arena de Treino atrás.
- [x] **Abertura automática do Tutorial / Como Jogar** ao logar no jogo.
- [x] **Portal da Arena de Treino atrás do Spawn**: opções `[E] Treinar Solo` e `[F] Treinar com Amigo` (convite + duelo amistoso no Campo de Provas).
- [ ] **Salvar `place/Lobby.rbxl`** e manter sincronizado via Rojo / Team Create.

## 2. HUD, Coleção, Loja & Progressão
- [x] **Design System Art Déco (Zero AI Slop)**: `src/client/UI/TemaJuizo.luau`.
- [x] **HUD Persistente do Lobby**: Topbar expansível, timer `PRÓXIMA RODADA` segmentado, badge clicável da Era Atual (`Soberano de Ferro` ↔ `Titã Eterno`), `[M] Armário` e ingresso `[T] LOJA | SEUS BILHETES`.
- [x] **Telas do Lobby**: `Configurações` (5 abas + qualidade gráfica real), `O Que Há de Novo`, `Jogadores [P]`, `Como Jogar [?]`, `Armário / Minha Coleção [M]` (integrado aos 29 personagens reais) e `Loja / Bilheteira [T]`.
- [x] **Desbloqueio de Personagens**: 23/29 já liberados por padrão; os demais desbloqueáveis jogando (Bilhetes) ou adiantando via Bilheteira (Robux).
- [x] **Catálogo de Emotes & Poses** (alguns por Bilhetes, alguns exclusivos por Robux).
- [ ] **Integração real com `MarketplaceService` (Developer Products)** para pacotes de Bilhetes e Emotes/Poses exclusivos de Robux.
- [ ] **Persistência em `DataStoreService`** (Bilhetes, personagens/skins/emotes desbloqueados, vitórias e ranking global real no Quadro de Líderes).
- [ ] **Animações reais de Emotes & Poses** no Rig R15 (ao ativar no Lobby e na tela de Pós-Partida).
- [ ] **Tela de Seleção de Rodada (com sorteio do Tirano)** e **Tela de Pós-Partida (`ELENCO` / `MELHOR JOGADOR`)**.

## 3. Personagens, Combate, Poderes & IA
- [x] **30 Personagens modelados (FBX + Montador R15 + Armadura quebrável em 3 estágios)** — feito pelo Ryan.
- [x] **Kits de Combate e Combos**: Soberano de Ferro, Titã Eterno, Forja Solar, Cronomante, Tecelão, Corsário, Arauto, Garra, Rocha, Autômato, Dama do Caos, Colosso, Artilheiro, Rapina, Estrela, Asa Estelar, Raio Rubi, Tempesta, Magnético, Saltador, Mentor, Baralho, Fênix, Sifão, Camaleão, Elástico, Invisível, Tocha Humano (com a forma Chama Viva na tecla C). 27 de 28 heróis têm kit; falta o Fúria Esmeralda.
- [x] **Coleta de Joias do Titã** (`Combate/Joias.luau`): quando o Cronomante (Era) ou o Autômato (Pensamento) morre, a joia cai no chão brilhando; o Titã encosta para pegar e libera o V (parar o tempo / voltar a vida) ou o G (confundir / revelar heróis). O Titã da IA puxa a joia sozinho.
- [x] **Ritual Arcano e Coroação do Soberano** (`Combate/Ritual.luau`): depois de roubar o Cronomante, 3 altares surgem em volta (8 s em cada; 80 de dano zera o altar). Depois, um trono surge no meio: 10 s sentado, e herói perto pausa a contagem. Coroado, a Partida encerra com vitória do Tirano (`ReplicatedStorage.CoroacaoConcluida`).
- [ ] **Kits restantes do elenco** (Fúria, Estrela, Asa Estelar, Raio Rubi, Tempesta, Magnético, Saltador, Mentor, Baralho, Fênix, Sifão, Camaleão, Elástico, Invisível, Tocha Humano).
- [ ] **Roupas e Skins 3D aplicáveis** para heróis e vilões (trocando malha/paleta via `Montador`).
- [ ] **Sistema de Bots / IA para vagas vazias**: completar o esquadrão automaticamente quando não fechar 8 jogadores, preservando a narrativa e o ritmo da partida.
- [ ] **Catálogo completo de efeitos sonoros** (`SonsIds.luau` — lobby, vitrais, passos, golpes, especiais, joias e vozes/alertas).

## 4. Eras, Objetivos da Lore & Arenas de Batalha
- [x] **Alternância de Era no Lobby**: revezamento automático entre **Dia do Juízo (`Soberano de Ferro`)** e **Guerra das Joias (`Titã Eterno`)** com objetivos exibidos no HUD.
- [ ] **Loop completo de Partida (Lobby → Seleção → Batalha → Pós-Partida → Lobby)**.
- [ ] **Modo Guerra das Joias (Titã Eterno — 2 Frentes Simultâneas)**:
  - **Arena 1 — Titã**: 3 heróis seguram o Titã para impedir que ele roube a **Joia do Tempo** do Cronomante.
  - **Arena 2 — Wakanda**: restante dos heróis enfrenta o exército do Titã para proteger o Autômato e a **Joia da Mente**.
  - **Transição fiel à lore**: ao pegar a Joia do Tempo em Titã, o Titã abre o portal para a Terra (Wakanda) para tentar completar as 6 Joias.
- [ ] **Modo Dia do Juízo (Soberano de Ferro — Arenas & Objetivos)**:
  - **Arenas planejadas**: **Cidadela de Latvéria**, **Terra dos Mutantes (Mansão)** e **Nova York**.
  - **Objetivo do Soberano**: derrotar os defensores, roubar o poder do Cronomante e concluir o Cataclismo Arcano.
  - **Objetivo dos Heróis**: proteger o Cronomante e derrubar o Soberano antes do Cataclismo.
