# Tarefas do Mayron (para a IA dele executar)

> Leia o `AGENTS.md` antes. Ele explica o Rojo, o Team Create e o MCP do Studio.
> Estado de 05/12/2026, commit `c0b8673`. Faça `git pull origin main` antes de começar.

O combate está pronto: os 28 heróis com kit, joias do Titã, Ritual e Coroação do Soberano.
Faltam 4 partes que são do Mayron (Lobby, Partida e IA), em ordem de prioridade.

---

## 1. [FEITO] Levar o mapa do Lobby para o jogo do Team Create

**Problema:** o mapa do Lobby está só no `place/Lobby.rbxl` local. O jogo publicado (o do Team Create, dono HyDraaCria) não tem `Workspace.Lobby`. Três scripts ficam travados esperando por ele:

- `src/server/LobbyInteracoes.server.luau:130`: `workspace:WaitForChild("Lobby")`
- `src/server/LobbyMonolitos.server.luau:13`: `workspace:WaitForChild("Lobby"):WaitForChild("Marcos"):WaitForChild("Monolitos")`
- `src/client/LobbyAmbiente.client.luau:9`: `workspace:WaitForChild("Lobby")`

O Output do Play mostra `Infinite yield possible on 'Workspace:WaitForChild("Lobby")'`.

**Passos:**
1. Abra o `place/Lobby.rbxl` local no Studio.
2. Copie o `Workspace.Lobby` inteiro (e o que mais o mapa usar: iluminação, céu, `Atmosphere`).
3. Abra o jogo do Team Create (Arquivo → Abrir do Roblox) e cole em `Workspace`.
4. Dê Play e confira que o aviso `Infinite yield ... Lobby` sumiu.
5. Daqui em diante, mexa no mapa só no Team Create (ele salva sozinho na nuvem).

**Cuidado:** não copie scripts junto. Os scripts vêm do GitHub pelo Rojo.

---

## 2. [FEITO] IA do Soberano fazer o Ritual e a Coroação

**Problema:** quando o Soberano é da IA, ele só persegue heróis (loop da IA em `src/server/Partida/Partida.server.luau`, perto da linha 762, `for _, bot in ipairs(botsAtivos)`). Ele nunca vai até os altares nem até o trono, então o vilão da IA não consegue vencer pela Coroação.

**Como o Ritual funciona** (`src/server/Combate/Ritual.luau`, não precisa mexer nele):
- Começa sozinho quando o Soberano tem o atributo `FeiticeiroSupremo = true` (ele roubou o Cronomante).
- Cria 3 altares: `BasePart` chamadas `AltarRitual1`, `AltarRitual2` e `AltarRitual3` dentro de `workspace.Efeitos`. O altar ativado mostra "ALTAR ATIVADO" na placa.
- O Soberano precisa ficar a até 6 studs de cada altar por 8 s.
- Depois surge o `Model` `TronoCoroacao` em `workspace.Efeitos` (`PrimaryPart` = degrau). Ele precisa ficar a até 5 studs por 10 s.
- Coroado: `ReplicatedStorage:GetAttribute("CoroacaoConcluida") == true` (a Partida já lê isso e encerra com vitória do Tirano).
- Números em `Balanceamento.RITUAL` (`src/shared/Combate/Balanceamento.luau`).

**O que fazer na IA do Tirano (só o bot com `PersonagemId == "Soberano"`):**
1. **Roubar o Cronomante:** quando um herói morre perto, o Soberano jogador segura F. Para o bot, chame `require(ServerScriptService.Combate.Kits.Soberano).tentarAbsorver(modeloDoBot)` quando ele estiver a até 10 studs do corpo do Cronomante (vida 0). Devolve `true` se absorveu.
2. **Ritual:** se o bot tem `FeiticeiroSupremo == true` e existe algum `AltarRitualN` cujo texto não é "ALTAR ATIVADO", faça `Humanoid:MoveTo(altar.Position)` e pare em cima dele (não persiga heróis nesse tempo).
3. **Coroação:** se existe `workspace.Efeitos.TronoCoroacao`, vá até o `PrimaryPart` e fique lá.
4. Teste: Era Soberano, deixe o Tirano para a IA e confira que ele vai aos altares depois de roubar o Cronomante.

---

## 3. [FEITO] Trocar nomes de marca por nomes originais

A regra do projeto é elenco e lugares 100% originais. Ainda há 12 ocorrências de **"Wakanda"** e **"Latvéria/Latveria"** em:

- `src/server/Partida/Partida.server.luau` (ids e nomes das Frentes)
- `src/client/Partida/PartidaHUD.client.luau`
- `src/client/UI/ElencoDados.luau`

**Passos:**
1. Escolha nomes novos e confirme com o João. Sugestões: Wakanda → **"Vale de Kiraha"**; Latvéria → **"Cidadela de Varnak"**.
2. Troque o texto visível **e** os ids das Frentes (`id = "Wakanda"`, `id = "Latveria"`) juntos, procurando com `grep -rn "Wakanda\|Latv" src`.
3. Dê Play numa partida de cada Era e confira os textos do HUD.

---

## 4. Afastar o jogo do Infinite Wrath (jogo de referência)

O João gravou uma partida do *Infinite Wrath* (Roblox, jogo de fã da Marvel). Vários pontos nossos estão iguais demais a ele, o que arrisca denúncia e foge da regra de projeto original. Os grupos do elenco já foram renomeados pelo Ryan ("Vanguarda", "Os Despertos", "Círculo dos Quatro").

Falta, na parte do Mayron:

1. **Moeda "Bilhetes"** (e "Melhores Bilhetes", "Bilheteria"): lá é igual. Trocar o nome da moeda (sugestão: **"Insígnias"**) em `LobbyHUD`, `PartidaHUD`, `UI/*`, `LobbyInteracoes`, `LobbyEmotesDados` e `Partida.server`. Atenção: se a moeda for salva no DataStore com a chave "Bilhetes", mantenha a chave e troque só o texto visível.
2. **"Armário"** (coleção de personagens): lá também se chama "Armário". Sugestão: **"Galeria"**.
3. **Joias e estalo do Titã: já trocados pelo Ryan.** Agora são 4 **Estilhaços do Núcleo** (ciano e branco), carregados por heróis sorteados; o fim é a **Ascensão [X]** (30 s; se o Titã sobreviver, `ReplicatedStorage.CoroacaoConcluida = true`, o mesmo sinal que a Partida já lê). Já foram trocados os textos da Era em `Partida.server` (`nomeEra`, `objetivosTirano`, `poderesTirano`), `ElencoDados` e `PartidaHUD`. Falta na parte do Mayron:
   - **Fluxo das frentes da Era do Titã** em `Partida.server`: hoje a Frente 1 acaba quando o Cronomante cai e o portal leva a "Wakanda" pelo Autômato. Com os Estilhaços, os portadores são sorteados; o avanço de fase deve seguir os estilhaços (ex.: Frente 2 abre quando o Titã tem 2).
   - **Manopla com 6 gemas coloridas** no `MontadorVoxel` (linha ~633): trocar por um núcleo ciano no peito ou na mão.
   - **Emote "Estalo Cósmico"** (`ElencoDados`, `LobbyEmotesDados`): renomear e trocar as 6 cores.
   - **IA do Titã**: andar até os portadores marcados (atributo `Estilhaco = true`) e apertar X quando tiver 4 (`Estilhacos == 4`).
4. **Visual Art Déco de cinema** (cortinas vermelhas e dourado): o Infinite Wrath usa o mesmo tema na loja e na coleção. Vale mudar a paleta ou o tema de pelo menos uma das telas.

Pode ficar (é comum no gênero): 1 vilão contra vários heróis, fases com tropas, "chance de ser o vilão" no lobby, espectador e recompensas no fim da rodada.

---

## Referências rápidas

- **Quem cuida do quê:** Mayron = Lobby, cenários, HUD/UI, Partida, IA. Ryan = personagens, kits, combate.
- **Teclas do combate:** Clique, Shift, Q, E, R, C, V, G, X, F (bloquear). **T é da Loja**; o Tocha Humano troca de forma no **C**.
- **Testar combate pelo MCP:** marque o jogador com `SetAttribute("Modo", "Treino")`, senão a rodada começa no meio do teste. Os robôs do Campo de Treino são do lado `Vilao`: para testar golpes do vilão neles, troque o `Lado` do robô para `Heroi`.
- **Commits:** sem co-autoria de IA. Rode `rojo build -o build/t.rbxl` antes.
