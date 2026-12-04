# jogoroblox

Jogo de Roblox assimétrico: um jogador sorteado vira o tirano cósmico e os outros são heróis. As vagas vazias viram bots.

## Estado atual

- **Lobby "O Último Bastião":** ilha flutuante com céu estrelado, a Fenda no céu, praça circular, 8 monólitos (um por vaga), portal central, escadaria até o Trono Vazio, gárgulas aladas, colunata com estandartes, braseiros e um castelo em ruínas ao fundo.
- **Scripts:**
  - `src/server/LobbyMonolitos.server.luau`: acende uma runa por jogador no servidor.
  - `src/client/LobbyAmbiente.client.luau`: anima as rochas flutuantes, o portal e a Fenda. Respeita a opção de movimento reduzido.

## Estrutura

```
place/                 o place do Roblox (.rbxl): mapa, modelos e iluminação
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

## Regras do projeto

- Nada de personagens, nomes ou cenários de outras marcas (Marvel, etc.). Todo o elenco é original.
- Modelos da Creator Store só de criadores verificados e sempre sem scripts. Já apareceu um skybox grátis com código malicioso escondido.
