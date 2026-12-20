# ZIM ROYALE

Battle Royale leve e original feito na **Godot 3.3**, pensado para rodar liso em PC fraco (testado pensando num Celeron antigo com 4 GB de RAM) e também ficar bonito em PC forte, com gráficos **Baixo / Médio / Alto**.

> Jogo original, criado do zero. Inspiração de gênero apenas — nenhum nome, desenho, som ou asset copiado de outro jogo. Todos os sons são sintetizados por código dentro do próprio jogo.

## Como jogar

1. Baixe a [Godot 3.3](https://godotengine.org/download) (a versão 3.x, não a 4.x).
2. Abra a Godot, clique em **Importar** e escolha o arquivo `project.godot` desta pasta.
3. Aperte **F5** ou o botão de play.

**Controles:** WASD anda · Mouse olha · Botão direito mira (câmera de ombro) · Clique atira (segure para rajada) · Shift corre · Espaço pula · Ctrl agacha · H troca o ombro da câmera · F3 mostra o desempenho · Esc volta ao menu.

## O que já tem

### Etapa 1 — fundação jogável
- Menu com JOGAR e escolha de gráficos Baixo/Médio/Alto (salva a escolha)
- Ilha com casas, árvores e pedras
- Jogador em terceira pessoa, 19 bots
- Loot espalhado pelo mapa, tiro, zona segura que encolhe
- Tela de vitória e de derrota

### Etapa 2 — sensação, identidade e som ✅
Da pesquisa de 100 ideias aprovada pelo dono, entraram os itens da E2:

- **Pacote de impacto do tiro** (1, 11–18): hitmarker branco/amarelo na cabeça/vermelho na eliminação, dano flutuante agrupado, traçante, flash na ponta da arma, cápsula caindo, impacto com cor por material (terra/areia/pedra/madeira/água), recuo controlável que volta sozinho, mira que abre na rajada, tremida de tela com peso, hit-stop curtinho só na eliminação, bot pisca branco, amassa e leva empurrãozinho. Tiro na cabeça dá dano maior.
- **Direção do dano e vida baixa** (19, 20): arco vermelho na tela apontando de onde veio o tiro; com pouca vida, bordas vermelhas pulsando e som de coração.
- **Movimento com perdão** (21): coyote time, buffer de pulo, corrida abre o campo de visão, pouso com poeira e som, agachar (Ctrl) espalha menos o tiro.
- **Identidade visual fechada** (2, 59, 60, 63–65, 67): paleta fixa verde-lima/roxo/areia/coral/azul-céu, céu com gradiente, nuvens em bloco andando, névoa da cor do horizonte, árvores/pedras/casas com variação de artista, sombra de contato falsa, logo ZIM com raio no menu, menu sobre a ilha 3D com botões animados e som ao passar o mouse.
- **Som para tudo, com variação de tom** (3, 72): tiro, acerto, eliminação, pegar item, passos, pulo, pouso, clique, zona, dano, coração, vitória, derrota, vento ambiente e passarinho — tudo sintetizado por código, sem arquivo externo.
- **Câmera de ombro de verdade** (4): mirar aproxima e estreita o campo de visão, H troca o ombro, a câmera não atravessa parede.
- **HUD limpo e completo** (8, 68): vida/escudo em barras embaixo, munição grande, vivos/abates no topo, bússola, minimapa com a zona e o próximo círculo, feed de eliminações que some sozinho.
- **Zona em fases claras** (30): aviso com som, tempo no HUD, parede roxa translúcida com borda brilhante pulsando, dano crescente por fase (1→2→4→7→10→12/s).
- **Derrota leve e engraçada** (98): mostra a posição (#), frase engraçada original, abates e tempo, botão JOGAR DE NOVO gigante.
- **Performance medida e presets honestos** (9, 75, 78–80): pooling de traçantes/impactos/cápsulas/sons/dano (nada é criado no meio do tiroteio), uma luz só (o sol), tecla **F3** mostra FPS, desenhos e objetos. Presets: **Baixo** sem sombra real (só sombra falsa), sem brilho, névoa perto, partículas em 35%, menos detalhes; **Médio** sombra curta, antisserrilhado 2x, partículas em 70%; **Alto** sombra mais longe, antisserrilhado 4x, brilho leve, tudo visível.

**Ficou parcial / para depois (honesto):**
- Fonte de título própria (66): ainda usa a fonte padrão da Godot em negrito por contorno; baixar uma fonte livre (ex.: Lilita One, licença OFL) fica para uma próxima leva.
- Sons de biblioteca CC0 (70, 71): não foram usados; todos os sons atuais são sintetizados (72). Se um dia entrar arquivo externo, será só CC0 com crédito registrado aqui.
- Lobby com personagem 3D (10): o menu já mostra a ilha 3D ao fundo; o personagem no lobby é da E5.
- Resolução interna dinâmica (76) é da E3; os presets ainda não mexem na resolução.
- A meta de desenhos por quadro ainda precisa ser medida no PC fraco de verdade (F3 na vila, no meio do tiroteio).

## Roteiro

O jogo está sendo construído por etapas, a partir de uma pesquisa com 100 ideias de melhoria aprovadas pelo dono do projeto:

- **E2** — Sensação do tiro, identidade visual, som, câmera de ombro, HUD limpo, performance medida ✅
- **E3** — Mapa com lugares nomeados, casas com interior, bots mais humanos
- **E4** — Armas com nome próprio, raridades, acessórios, granadas, cura
- **E5** — Lobby, moeda Zins (só jogando, sem dinheiro real), passe grátis, skins e emotes originais
- **E6** — Modos extras e um veículo leve
- **E7** — Online (parte difícil, por último)

## Regras do projeto

- Tudo original; sons e assets apenas livres (CC0) com crédito registrado
- Economia só com moeda ganha jogando — nada de pagar para vencer
- Leve de verdade: rodar liso no Baixo é requisito, não bônus

## Teste automático (desenvolvedor)

Com a Godot 3.3 headless: `godot --path . -- --zim-teste` entra na partida, atira num bot, força a zona e imprime `ZIM_TESTE_OK` antes de sair sozinho.

---

Feito com ajuda de IA, com as ideias, testes e cobranças do dono do projeto.
