# ZIM ROYALE

Battle Royale leve e original feito na **Godot 3.3**, pensado para rodar liso em PC fraco (testado pensando num Celeron antigo com 4 GB de RAM) e também ficar bonito em PC forte, com gráficos **Baixo / Médio / Alto**.

> Jogo original, criado do zero. Inspiração de gênero apenas — nenhum nome, desenho, som ou asset copiado de outro jogo. Todos os sons são sintetizados por código dentro do próprio jogo.

## Como jogar

1. Baixe a [Godot 3.3](https://godotengine.org/download) (a versão 3.x, não a 4.x).
2. Abra a Godot, clique em **Importar** e escolha o arquivo `project.godot` desta pasta.
3. Aperte **F5** ou o botão de play.

**Controles:** WASD anda (e guia o guarda-chuva na queda) · Mouse olha · Botão direito mira (câmera de ombro) · Clique atira (segure para rajada) · Shift corre · Espaço pula · Ctrl agacha · H troca o ombro da câmera · F3 mostra o desempenho · Esc volta ao menu. No menu dá para escolher a dificuldade dos bots (Treino/Normal/Lenda), sensibilidade, inverter Y, mira segurar/alternar, reduzir tremida, tamanho do HUD e cor da mira — tudo salvo.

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

### Etapa 3 — mundo com nome e bots humanos ✅
Da pesquisa de 100 ideias, entraram os itens da E3:

- **5 lugares com nome** (6, 25): Farol do Zim (torre alta no centro, loot ótimo e perigoso), Vila Barro Alto (casas), Porto das Latas (contêineres), Mata Fechada (árvores densas, loot fraco e seguro) e Pedreira Roxa (degraus de pedra, tiro longo). Placa com o nome no mundo, nome grande no HUD ao entrar, ponto colorido no minimapa e **loot proporcional ao risco** — lugar rico tem mais arma/escudo, mata tem mais cura/munição.
- **Casas com interior** (7, 33): 3 plantas reutilizáveis (quarto+sala, cozinha+caixas, sala aberta), porta que abre com som quando você chega perto, janela lateral para pular, móveis bloco como cobertura, loot dentro de casa, caixas do lado de fora para subir no telhado e **telhado que some quando você entra**.
- **Bots humanos** (5, 34–42): atraso de reação, percepção honesta (cone de visão + parede bloqueia, ouve tiro a 60 m e passo a 12 m, perde você atrás da parede e vai à última posição), mira com erro que encolhe e piora se você corre/pula/agacha, rajadas curtas com pausa, estados de partida (lootear, rotacionar, caçar som, combater, curar escondido, fugir da zona), 4 personalidades (agressivo, medroso, caçador, lootador), nomes brasileiros originais, **brigam entre si** perto (tiro visível) e longe (resolução simplificada, com feed), dificuldade Treino/Normal/Lenda transparente (muda atraso/erro/rajada, nunca vida escondida) e pensar em turnos para não pesar no Celeron.
- **Momentos** (22–24, 99, 100): item voa para você encolhendo com o nome na tela, baú nos lugares ricos abre com tampa girando e luz, eliminação com nome grande, corpo que cai girando e caixa de loot no chão, aviso de **TOP 5** com a zona apertando, vitória com confete, dancinha e foto salva em `user://zim_vitoria.png`. Assinatura do jogo: cada eliminação solta um **"ZIM!"** grave e a zona se chama **Maré Roxa**.
- **Queda inicial** (26): cada partida começa caindo de guarda-chuva colorido de um de 4 pontos da ilha; WASD guia a queda.
- **Mapa vivo** (27, 28, 32, 61, 62): torre de madeira de 2 andares com rampas, plataformas no farol, cobertura a cada ~25 m (pedra, fardo, tronco, cerca, carro quebrado), fogueira apagada com placa "não alimente as capivaras", barco encalhado "S.S. ZIM", grafite ZIM, água com anel de espuma pulsante e texturas procedurais pequenas desenhadas por código (telhado, tábua, pedra, grama).
- **Performance e conforto** (73, 76, 77, 81–84, 93): mixagem por importância (tiro longe abafado), resolução dinâmica automática (FPS baixo por 3 s baixa a resolução interna até 60%, sobe de volta quando sobra), grama em MultiMesh (500 tufos, 1 desenho, só Médio/Alto), textura pequena compartilhada, física só de caixa/cápsula e loot sem física, controles/conforto configuráveis no menu e entrada separada da simulação (jogador e bot geram o mesmo "comando", preparando o online da E7).

**Ficou parcial / para depois (honesto):**
- MultiMesh (77) entrou só na grama; árvores/pedras/casas ainda são nós individuais (esconder por quadrante fica para quando medir no PC fraco).
- Resolução dinâmica (76) usa o stretch de viewport da Godot 3.3: baixa o jogo e o HUD juntos; funciona, mas não é resolução interna separada do HUD.
- A queda inicial (26) é guarda-chuva guiado, sem balão/dirigível atravessando a ilha.
- Bot "lootear caixa do morto" (34) ainda não pega a caixa de verdade; ele rotaciona/looteia lugares, e a caixa fica para você.
- Fonte de título própria (66) e sons CC0 de biblioteca (70, 71) seguem pendentes da E2; todos os sons continuam sintetizados.
- Visual, FPS e sensação no notebook fraco ainda precisam do teste jogando de verdade — headless não prova isso.

## Roteiro

O jogo está sendo construído por etapas, a partir de uma pesquisa com 100 ideias de melhoria aprovadas pelo dono do projeto:

- **E2** — Sensação do tiro, identidade visual, som, câmera de ombro, HUD limpo, performance medida ✅
- **E3** — Mapa com lugares nomeados, casas com interior, bots mais humanos ✅
- **E4** — Armas com nome próprio, raridades, acessórios, granadas, cura
- **E5** — Lobby, moeda Zins (só jogando, sem dinheiro real), passe grátis, skins e emotes originais
- **E6** — Modos extras e um veículo leve
- **E7** — Online (parte difícil, por último)

## Regras do projeto

- Tudo original; sons e assets apenas livres (CC0) com crédito registrado
- Economia só com moeda ganha jogando — nada de pagar para vencer
- Leve de verdade: rodar liso no Baixo é requisito, não bônus

## Teste automático (desenvolvedor)

Com a Godot 3.3 headless: `godot --path . -- --zim-teste` entra na partida, confere lugares nomeados, parede/porta da casa, percepção do bot com atraso, atira num bot, força TOP 5 e a zona, e imprime `ZIM_TESTE_OK` antes de sair sozinho.

---

Feito com ajuda de IA, com as ideias, testes e cobranças do dono do projeto.
