# ZIM ROYALE

Battle Royale leve e original feito na **Godot 3.3**, pensado para rodar liso em PC fraco (testado pensando num Celeron antigo com 4 GB de RAM) e também ficar bonito em PC forte, com gráficos **Baixo / Médio / Alto**.

> Jogo original, criado do zero. Inspiração de gênero apenas — nenhum nome, desenho, som ou asset copiado de outro jogo. Todos os sons são sintetizados por código dentro do próprio jogo.

## Como jogar

1. Baixe a [Godot 3.3](https://godotengine.org/download) (a versão 3.x, não a 4.x).
2. Abra a Godot, clique em **Importar** e escolha o arquivo `project.godot` desta pasta.
3. Aperte **F5** ou o botão de play.

**Controles:** WASD anda (e guia o guarda-chuva na queda) · Mouse olha · Botão direito mira (câmera de ombro) · Clique atira · **1/2/3** troca de arma · **R** recarrega · **G** joga granada (**Q** troca o tipo) · **4** bandagem · **5** kit · **6** suco de escudo · **7** escudo cheio · **E** tirolesa · **F** coloca Mola de Circo · **V** skate · Shift corre · Espaço pula · Ctrl agacha · H troca o ombro · F3 desempenho · Esc menu. No menu dá para escolher a dificuldade dos bots (Treino/Normal/Lenda), sensibilidade, inverter Y, mira segurar/alternar, reduzir tremida, tamanho do HUD e cor da mira — tudo salvo.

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

### Etapa 4 — armas com nome, itens e eventos ✅
Da pesquisa de 100 ideias, entraram os itens da E4:

- **6 armas com nome próprio** (43): Pistola Piu (rápida, um tiro por clique), Sub Ligeirinha, Fuzil ZIM-1, Escopeta Trovão Curto (7 balins, dano cai com a distância), Rifle Olho Roxo (lento, zoom forte) e Arco de Bambu (silencioso, flecha voa e cai com a gravidade). Até 3 armas nos slots 1/2/3; pegar arma pior que a sua vira munição.
- **Raridades com nome e cor próprios** (44): Comum, Boa, Rara, Épica e **Lenda ZIM** dourada (só baú/caixa de suprimento/lugar rico). Cada nível dá mais dano, menos espalhamento, pente maior e recarga mais rápida; a cor aparece no loot, no HUD, no traçante e na arma da mão.
- **Acessórios visíveis na arma** (45): Mira Simples (mais zoom), Cano Longo (precisão), Pente Grande e Abafador de Lata (som menor e bot ouve menos, dano longe um pouco menor) — todos aparecem desenhados na arma; se a arma já tiver, o acessório fica guardado e instala na próxima arma nova.
- **Granadas originais** (46): Explosiva Estouro (apita antes), Fumaça Roxa (bloqueia a visão dos bots de verdade), Pimenta (visão turva/tosse 2 s, sem dano) e Gosma (gruda no chão e desacelera). G joga, Q troca o tipo.
- **Cura e escudo com tempo e barulho** (47): bandagem 3 s (+25), kit 6 s (vida cheia), Suco ZIM 2 s (escudo +25), Escudo Cheio 4 s (50). Barra de progresso na tela, som durante o uso entrega a posição, atirar cancela.
- **Itens de movimento** (48): Mola de Circo (F coloca, pulo alto), Skate de Madeira (V: rápido, barulhento, não atira) e 3 tirolesas (farol ↔ torre ↔ pedreira/porto, aperte E na ponta verde).
- **Munição e recarga claras** (50): 4 tipos com nome/cor (Leve, Pesada, Cartucho, Flecha), HUD mostra pente/reserva e nome+raridade da arma, recarga com barra e som em 2 tempos, arma vazia faz "clic" e tenta recarregar.
- **Rio raso que faz barulho** (29): Rio do Respingo corta a ilha — dentro dele você anda devagar, respinga, faz barulho que bot perto ouve; 3 pontes de tábua são a rota segura e silenciosa. Bot também atrasa no rio.
- **Eventos de mapa** (31): caixa de suprimento cai de paraquedas com fumaça laranja e loot raro; o sino do Farol do Zim toca de tempos em tempos e revela no minimapa quem está perto do farol por 3 s.
- **Bot esperto com item** (40): bot pega arma melhor, escudo e granada do chão (a arma da mão dele muda de cor/tamanho), usa escudo de verdade, joga granada raramente quando você está a média distância, agacha atrás de cobertura e espreita subindo/descendo, sofre com pimenta/gosma/rio e o dano/ritmo dele vem da arma que ele carrega (dentro do teto da dificuldade).
- **Anúncio com voz e legenda** (74) + **legenda de sons importantes** (85): "A zona está fechando!", "Restam 5!", caixa caindo e sino têm voz robótica sintetizada por código e legenda grande; tiros, explosão, granada, respingo e recarga viram legenda com direção ("[tiro à esquerda]"). Dá para desligar a legenda no menu.
- **Tutorial jogável** (86) e **treino de tiro** (88): botões no menu. Tutorial em 5 passos na ilha vazia (andar, mirar/atirar em alvo, pegar bandagem, curar com tempo, ver a zona encolher). Treino com 6 alvos (metade se mexendo, levantam de novo) e armas boas no chão para testar.
- **Pensando no celular** (87): botões de toque grandes (ATIRAR/MIRAR/PULAR/USAR), joystick virtual à esquerda e arrastar à direita para olhar; aparece sozinho em aparelho com toque ou pelo menu (auto/ligado/desligado). No PC não atrapalha.

**Ficou parcial / para depois (honesto):**
- A voz do anúncio (74) é robótica sintetizada por código, não é fala de verdade nem TTS — a legenda grande é quem garante o entendimento.
- Tutorial (86) é guiado por objetivo na tela, sem placas 3D em cada passo; treino (88) mostra dano no acerto, mas não tem placar de precisão.
- Toque (87) é básico: sem mira assistida, sem botão para trocar de arma/granada/cura na tela — é a base para o celular, não a versão de celular pronta.
- Fumaça da caixa de suprimento é uma esfera brilhante, não rastro de partículas; nadar no rio não existe (é raso de propósito).
- Bot ainda não usa acessório nem cura da mochila com item do chão (cura escondido como antes); granada do bot é só explosiva.
- Visual, FPS, sensação das armas e botões de toque ainda precisam do teste jogando de verdade no notebook/celular — headless não prova isso.

## Roteiro

O jogo está sendo construído por etapas, a partir de uma pesquisa com 100 ideias de melhoria aprovadas pelo dono do projeto:

- **E2** — Sensação do tiro, identidade visual, som, câmera de ombro, HUD limpo, performance medida ✅
- **E3** — Mapa com lugares nomeados, casas com interior, bots mais humanos ✅
- **E4** — Armas com nome próprio, raridades, acessórios, granadas, cura ✅
- **E5** — Lobby, moeda Zins (só jogando, sem dinheiro real), passe grátis, skins e emotes originais
- **E6** — Modos extras e um veículo leve
- **E7** — Online (parte difícil, por último)

## Regras do projeto

- Tudo original; sons e assets apenas livres (CC0) com crédito registrado
- Economia só com moeda ganha jogando — nada de pagar para vencer
- Leve de verdade: rodar liso no Baixo é requisito, não bônus

## Teste automático (desenvolvedor)

Com a Godot 3.3 headless: `godot --path . -- --zim-teste` entra na partida, confere lugares nomeados, parede/porta da casa, percepção do bot, atira num bot, força TOP 5, troca de arma/raridade/acessório, recarrega, explode granada, testa fumaça, cura com tempo, rio, caixa de suprimento, sino, anúncio/legenda, mola/skate/tirolesa e entra no tutorial, imprimindo `ZIM_TESTE_OK` antes de sair sozinho.

---

Feito com ajuda de IA, com as ideias, testes e cobranças do dono do projeto.
