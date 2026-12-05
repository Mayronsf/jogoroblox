# Instruções para IAs (Claude, Codex, Cursor, Gemini etc.)

Leia isto antes de mexer no projeto. Vale para a IA do Mayron e para a do Ryan.

## 1. Antes de começar

1. Rode `git pull origin main`. Os dois commitam todo dia.
2. Rode `rojo serve` na pasta do projeto (porta 34872) e deixe rodando.
3. No Studio, abra o jogo publicado **pelo Team Create** (Arquivo → Abrir do Roblox → "Experiência sem título", dono HyDraaCria). Não use o `place/Lobby.rbxl` local: nele os 30 modelos `.fbx` e os 39 sons não carregam, porque o Roblox só libera assets privados no lugar do mesmo dono.
4. No plugin do Rojo dentro do Studio, clique em **Connect**.

## 2. Rojo: o que fica onde

- **Scripts** vivem em `src/` e chegam no Studio pelo Rojo. Nunca edite script direto no Studio: o Rojo sobrescreve, e o Git não vê.
  - `src/shared` → `ReplicatedStorage`
  - `src/server` → `ServerScriptService`
  - `src/client` → `StarterPlayer.StarterPlayerScripts`
- **Coisas 3D** (mapa, Lobby, modelos em `ServerStorage.ModelosPersonagens`) vivem no jogo publicado e são salvas pelo Team Create.
- O Rojo só sincroniza o modo Edição. Depois de mudar um script, **pare e inicie o Play de novo** para testar.

## 3. MCP do Roblox Studio (deixa a IA controlar o Studio)

1. No Studio, ligue o servidor MCP: **Assistente → ⋯ → Gerenciar servidores MCP → "Studio como servidor MCP"** (o nome do menu pode mudar entre versões do Studio).
2. No Claude Code, rode uma vez:

   ```
   claude mcp add --scope user --transport stdio Roblox_Studio -- cmd.exe /c "cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat"
   ```

   Em outra IA, aponte o MCP para o mesmo `%LOCALAPPDATA%\Roblox\mcp.bat`.
3. Reinicie a IA e confira com a ferramenta `list_roblox_studios`. O id do Studio muda a cada vez que ele abre.

Dicas de uso:
- `execute_luau` roda numa VM separada: um `require` feito por ele é outra cópia do módulo. Para medir o jogo, use eventos de instância (`HealthChanged`) e atributos.
- Para testar combate, use os bonecos do Campo de Treino ("Robô Chefão"). Eles regeneram vida e são ancorados, então some só as quedas de vida.
- Antes de testar, marque o jogador com `SetAttribute("Modo", "Treino")`. Sem isso, a rodada começa no meio do teste e leva o jogador pro Lobby (ou o transforma no Tirano).

## 4. Quem cuida do quê

- **Mayron:** Lobby, cenários, HUD/UI, fluxo de rodadas (`LobbyHUD`, `PartidaHUD`, `Partida.server`, `UI/`, `MontadorVoxel`).
- **Ryan:** personagens, kits, combate, física (`src/server/Combate`, `src/shared/Combate`, `Personagens/Montador`).
- Precisa mexer no arquivo do outro? Mude o mínimo e diga no commit.

## 5. Regras

- Elenco, nomes e lugares 100% originais. Nada de nomes de marcas (Marvel etc.).
- Chaves de API e segredos nunca no código nem no Git.
- Antes de commitar: `rojo build -o build/t.rbxl` precisa passar (a pasta `build/` está no `.gitignore`).
- Sem co-autoria de IA nos commits.
- Veja o `ROADMAP.md` e o `LOG.md` para o que já foi feito, e o `TAREFAS-MAYRON.md` para o que é do Mayron.
