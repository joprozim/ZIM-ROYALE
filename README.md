# ZIM RUNNER — Fuga nos Trilhos

Jogo de corrida infinita em 3 trilhas, original, feito na Godot 3.3
(GLES2) para rodar liso em PC fraco. A capivara guarda persegue o
personagem, que corre **de costas para a câmera** (mochila e parte de
trás do boné/gorro visíveis); no lobby ele fica de frente acenando.

## Compatibilidade

- Windows 7, 8, 8.1, 10 e 11 (64 bits; 32 bits de reserva no zip).
- Testado de verdade, até agora, no Windows 7 do Noob. Nos outros
  Windows a expectativa vem da engine (Godot 3.3 GLES2/OpenGL 2.1),
  sem promessa de teste que não foi feito.
- Gráficos Baixo/Médio/Alto nas Configurações, com diferenças reais:
  Baixo com textura simples de 64px e cores vivas (nunca cinza),
  sem sombra, pouca partícula e neblina curta; Médio com sombra suave, texturas normais e
  partículas médias; Alto com sombra mais longe, texturas com
  brilho/reflexo (metal, vidro, moeda, trem), muita partícula e
  distância de visão maior. A tela explica cada um.
- **Tela cheia de verdade**: F11, Alt+Enter ou botão nas
  Configurações (sem barrinhas do Windows), lembrada no save.
  Resolução da janela escolhível (1024x768, 1280x720, 1366x768,
  1920x1080), também salva.
- **Mapas** (botão MAPAS no lobby): Cidade dos Trilhos (sempre),
  Natal nos Trilhos (neve/pinheiros/luzinhas, só em dezembro) e
  Ano Novo 2027 (noite, fogos, estrelas cadentes e bandeirolas,
  janela exata de 30/12 a 01/01; antes disso a tela mostra o
  cronômetro para liberar).

## Novidades da 1.7.0 — Leva 1 das 250 ideias

O dono escolheu as 250 ideias da pagina de pesquisa; elas entram em
levas. Nesta primeira leva (corrida viva): linhas de vento em alta
velocidade, quase-bateu em camera lenta, camera inclina nas curvas,
tremorzinho ao pousar (desligavel nas Configuracoes), aviso ao passar
o recorde, olhar pra tras segurando C, tres distancias de camera nas
Configuracoes, poeirinha nos pes, velocimetro, passarinhos que voam,
cones que voam ao encostar, placa girando, portao que abre e fecha,
pilha de pneus, moeda subindo de tom na sequencia, simbolos nas
raridades, pausa automatica ao trocar de janela, medalha e resumo na
tela de resultados, tela "Quais as novidades?" ao atualizar e
presentinho de boas-vindas da temporada (+200 moedas).

## Novidades da 1.6.0

- **Tutorial na primeira corrida**: quem baixa o jogo e joga a
  primeira vez aprende jogando — dicas na parte de baixo da tela
  (trocar de trilha, pular, rolar) que avancam quando a pessoa faz
  a acao, corrida mais calma no comeco e nada de tela separada.
  Quem ja jogava nao ve o tutorial.
- **Aviso de missao completada** durante a corrida, rapidinho no
  topo, sem pausar o jogo.

## Novidades da 1.5.1

- **Câmera refeita depois do teste do Noob**: a 1.5.0 subiu a
  câmera demais (alta, longe, olhando de cima, personagem pequeno).
  Agora ela fica mais baixa e perto, personagem maior na parte de
  baixo da tela, horizonte visível, subida no teto do trem suave e
  pouca, e acompanhamento lateral atrasado e macio ao trocar de
  trilha. A curva da pista ficou mais de leve para não balançar.

## Novidades da 1.5.0

- **A pista agora faz curva**: o trilho dobra de leve para os lados
  e desce no horizonte, com neblina fechando antes do nascimento
  dos trechos — não dá mais para ver o mapa "gerando" no fim da
  pista reta. A jogabilidade continua nas 3 trilhas de sempre.
- **Jetpack de verdade**: ao pegar o foguete, o personagem ganha
  jetpack nas costas com chamas e fumacinha, voa inclinado para
  frente (sem correr no ar) e a câmera sobe junto.
- **Câmera mais alta**, que sobe de verdade ao correr no teto do
  trem e volta ao descer.
- **Celebração ao comprar**: "NOVO PERSONAGEM LIBERADO!" com
  confetes, nome, raridade e o personagem já equipado (vale também
  para estilo novo e para o Papai Noel de graça).
- **Estilos arrumados**: achamos o bug (o jogo lia o material do
  lugar errado e nenhuma cor mudava); agora cada personagem tem
  estilos próprios que mudam de verdade.
- **Lobby sem bagunça**: botões nas laterais, meio livre para o
  personagem e a capivara.

## O que tem no jogo

- **Lobby limpo (estação detalhada)**: barra fininha com moedas,
  estrelas/chaves e nível; título, botões nas laterais e um
  cartãozinho com personagem/estilo, recorde e mapa — sem pilha de
  textos no meio da tela. Moedas sempre visíveis,
  recorde, nível/XP, estatísticas (partidas, distância total e
  conquistas), botões grandes (Personagens, Passe de Natal, Missões,
  Skates/Loja, Mapas, Emote e Modo Foto) e cenário de estação:
  plataforma com faixa amarela, placa "ESTACAO ZIM", banco, poste de
  luz aceso, relógio funcionando com a hora de verdade, sinal dos
  trilhos, caixas, barris, mural de grafite, segundo vagão ao fundo e
  o vagão principal. O personagem picha o Z em destaque no centro e
  a capivara fica visível ao lado dele, fora dos botões. **Emote**
  faz a dancinha no lobby (tecla E também) e o **Modo Foto** esconde
  os botões, gira a câmera devagar e salva a foto em PNG.
- **Tela de personagens profissional**: 29 personagens originais
  **ordenados por raridade** (do Comum ao Eterno, e dentro da
  raridade do mais barato ao mais caro) em
  **cartões grandes paginados** (12 por página, 3 páginas, botões
  Anterior/Próxima e setas do teclado), cada cartão com nome,
  raridade colorida e preço/OK/USANDO em linhas separadas — nada
  grudado nem cortado em 1280x720, 1024x768 ou tela cheia. À
  esquerda, o selecionado grande num palquinho girando, com anel na
  cor da raridade, nome, selo de raridade, explicação do preço/
  temporada, 3 estilos próprios de cada personagem (Original, um
  neon com nome e cores dele — ex.: "Grafite Neon" do Zeca, com
  visor brilhante — e um de festa de Natal dele) com
  preço claro e botão EQUIPAR / COMPRAR / PEGAR DE GRAÇA /
  "FALTAM X MOEDAS" bem explícito. Sazonais fora da janela aparecem
  apagados com o aviso da temporada (Rena só no Natal de 2026, Ano
  Novo só de 30/12 a 01/01, Noel PEGAR DE GRAÇA em 25/12).
- **Passe de batalha da temporada "Natal nos Trilhos"**: 800 moedas
  do jogo (nunca dinheiro real), 20 níveis com moedas, estilos,
  pranchas, personagem e dancinha; progresso jogando e em missões.
  A aba do passe é uma trilha visual em cartões (5x4) com ícone,
  nome legível da recompensa (ex.: "Estilo Festa de Natal do Zeca"),
  selo RESGATADO/PRONTO!/bloqueado e barra de progresso do nível,
  sem texto cortado nem botão sobre o conteúdo.
- **Tema de Natal**: luzinhas, guirlandas, pinheiros enfeitados,
  neve caindo e nos telhados, presentes, trenó de detalhe nos
  vagões (guirlanda/luzes/neve), gorro e cachecol no personagem,
  moedas viram enfeites dourados. Liga sozinho em dezembro e dá
  para ligar/desligar no lobby.
- **Pranchas/skates**: 4 pranchas; equipada, dá uma segunda chance
  por corrida e aparece sob os pés com cor/efeito próprio.
- **Tela de resultados da partida**: ao bater, personagem equipado
  em destaque, pontuação grande, moedas da corrida, recorde (com
  aviso de novo recorde), distância, multiplicador, missões que
  progrediram, ranking local das 5 melhores corridas e botões
  Continuar (com chave), Jogar de novo, Lobby e Personagens.
- **Estrelas e multiplicador**: cada missão diária resgatada dá
  1 estrela; completar o conjunto de 3 dá estrela bônus, caixa
  misteriosa e +1 no multiplicador permanente de pontuação
  (até x10), mostrado no lobby e no HUD. O power-up de pontos
  em dobro multiplica esse valor durante a corrida.
- **Chaves**: aparecem raramente na pista, em caixas e na loja
  (500 moedas). Na tela de resultados, continuar a corrida custa
  1 chave, depois 2, depois 4, e assim por diante.
- **Caixas misteriosas**: na pista, na loja (300 moedas), na caixa
  do dia gratuita e ao completar o conjunto de missões; prêmios
  surpresa só do jogo (moedas, chaves, estrela).
- **Palavra do dia Z-I-M**: letras aparecem na pista; juntar as
  três dá 250 moedas e uma caixa misteriosa.
- **Power-ups**: ímã, tênis de pulo alto, pontos em dobro, escudo
  (segunda chance), moeda grande e **foguete** (voa por cima de
  tudo por alguns segundos). Ímã, tênis, pontos x2 e foguete têm
  **melhorias na loja** (5 níveis, duram mais a cada nível).
- **Missões diárias** em conjunto de 3 cartões com barra de
  progresso e estrelas, **caixa do dia** e **15 conquistas**
  (recorde, moedas/distância na vida, partidas, personagens, nível
  e palavra da estação), tudo com prêmio em moedas do jogo; a tela
  de missões mostra a próxima conquista e o lobby mostra o total.
- **Música de fundo** original sintetizada em loop + sons em
  16 bits com envelopes suaves (sem chiado nem clique).
- **Configurações completas, tudo salvo e aplicado**: volume da
  música e volume dos efeitos separados (barrinhas), sensibilidade
  dos controles (50% a 200%, vale para troca de trilha e arrastar),
  inverter esquerda/direita, partículas liga/desliga (neve/fogos),
  qualidade gráfica, resolução, tela cheia, tema de Natal e
  verificar atualizações (com painel que explica tudo antes de
  baixar). Cenário mais detalhado: trem com portas/maçanetas/
  letreiro/truques/ar no teto, prédios com ar-condicionado e
  antenas, cerca, arbustos, obstáculos com refletores e moeda com
  miolo e brilho — detalhe extra some no gráfico Baixo (textura
  simples de 64px, colorida e leve) e aparece no Médio/Alto.
- Obstáculos variados: cavalete, placa alta, pilha de presentes,
  boneco de neve, cone, trem parado e trem vindo de frente.
- **Trem só pela rampa frontal**: do chão, subir no teto só vindo
  pela rampa/escada da frente na mesma trilha, com a frente do trem
  encostada no topo da rampa (sem vão para cair dentro). Trocar de
  trilha no chão para cima de um vagão bate na lateral, sem entrar
  dentro. Já no teto, pode trocar de trilha para o teto do trem
  vizinho mesmo sem escada nele. A câmera sobe junto no teto e
  volta ao descer.

## Personagens (29) e raridades

Todos originais nossos, comprados só com moedas ganhas jogando.
Cada um tem 3 estilos (Original, Noite Neon, Festa de Natal; estilo
pago com moedas) e modelo próprio em `modelos/personagens/`.
A raridade aparece na grade (cor do botão) e na informação do
personagem selecionado (nome tingido com a cor da raridade).

### As 10 raridades (nomes, cores e preços nossos)

Inspirado no gênero (jogos como Brawl Stars têm escada de raridade
com preço crescente), mas nomes, cores e valores são nossos. Cada
raridade é mais cara que a anterior; quem já comprou um personagem
não perde nada quando o preço sobe — preço novo vale só para quem
ainda não tem. Únicas exceções: o Zeca (inicial) e o Papai Noel
(grátis no dia certo) custam 0.

| Raridade | Cor | Faixa de preço (moedas) |
|----------|-----|--------------------------|
| Comum | cinza | 0–900 |
| Raro | azul | 1000–1600 |
| Super Raro | verde-água | 1800–2500 |
| Épico | roxo | 2800–3800 |
| Mítico | rosa-choque | 4200–5500 |
| Lendário | dourado | 6000–8000 |
| Ultra Raro | ciano brilhante | 9000–11500 |
| Cromático | magenta | 12000–14000 |
| Cósmico | violeta profundo | 14500–16500 |
| Eterno | branco-dourado | 17500–20000 |

| # | Personagem | Raridade | Preço | Modelo |
|---|------------|----------|-------|--------|
| 0 | Zeca do Trilho | Comum | 0 (grátis) | `zeca.glb` |
| 1 | Bia Grafiteira | Comum | 600 | `bia.glb` |
| 2 | Robô de Lata | Raro | 1300 | `robo.glb` |
| 3 | Nina Ninja | Épico | 3200 | `nina.glb` |
| 4 | Rafa Skatista | Comum | 800 | `rafa.glb` |
| 5 | Capitão Respingo | Raro | 1500 | `capitao.glb` |
| 6 | Luna Astronauta | Mítico | 4800 | `luna.glb` |
| 7 | Zumbi do Beco | Super Raro | 1900 | `zumbi.glb` |
| 8 | Rei do Trilho | Lendário | 7000 | `rei.glb` |
| 9 | Senhor Orelha | Épico | 3400 | `coelho.glb` |
| 10 | DJ Neon | Super Raro | 2100 | `dj.glb` |
| 11 | Lili Lutadora | Épico | 3100 | `lili.glb` |
| 12 | Vampiro Vini | Mítico | 4600 | `vampiro.glb` |
| 13 | Alien Zorp | Cósmico | 15000 | `alien.glb` |
| 14 | Bombeira Bela | Raro | 1200 | `bombeira.glb` |
| 15 | Capivara Guarda | Eterno | 18000 | `capivara_jogavel.glb` |
| 16 | Papai Noel | Lendário | grátis em 25/12 (ver abaixo) | `papainoel.glb` |
| 17 | Otavio Maquinista | Super Raro | 2000 | `maquinista.glb` |
| 18 | Lia do Apito | Comum | 900 | `lia.glb` |
| 19 | Elfo Ajudante | Épico | 3300 | `elfo.glb` |
| 20 | Boneco de Neve | Lendário | 6800 | `boneco_neve.glb` |
| 21 | Rena do Nariz Brilhante | Ultra Raro sazonal | 10000 | `rena.glb` |
| 22 | Festa do Ano Novo 2026 | Ultra Raro sazonal | 11000 | `ano_novo_2026.glb` |
| 23 | Marina Sereia | Mítico | 5000 | `sereia.glb` |
| 24 | Sir Trilho Cavaleiro | Super Raro | 2400 | `cavaleiro.glb` |
| 25 | Violeta Bruxinha | Épico | 3600 | `bruxinha.glb` |
| 26 | Capitão Raio Herói | Lendário | 7500 | `heroi.glb` |
| 27 | Bao Panda | Raro | 1600 | `panda.glb` |
| 28 | Faraó do Trilho | Cromático | 13000 | `farao.glb` |

**Papai Noel de graça no Natal:** no dia 25 de dezembro (da
meia-noite do dia 24 para o 25 até o fim do dia 25, fuso local), vá
em **Personagens** e clique **PEGAR DE GRAÇA** — só abrir o jogo
não libera; tem que clicar. Clicou, é seu para sempre (fica no
save). Fora dessa janela ele não vende por moedas. No dia 24 o
lobby avisa que ele chega depois da meia-noite; no dia 25 o lobby
avisa para pegar em Personagens.

**Ultra raros sazonais (somem da loja):**

- **Rena do Nariz Brilhante**: só aparece para comprar neste Natal
  (dezembro de 2026). Depois some da loja para sempre — quem
  comprou continua tendo e equipando; quem não comprou nunca mais
  consegue essa.
- **Festa do Ano Novo 2026**: camisa com **"2026"** grande nas
  costas (o ano que está acabando). Só aparece de **30/12/2026 a
  01/01/2027**; depois de 1º de janeiro some da loja para sempre
  para quem não comprou. A cada ano um personagem de Ano Novo
  diferente, com o ano daquele ano nas costas.

Save antigo (6/16/19 personagens) é migrado ao carregar: os
comprados salvos são mantidos e a lista é completada até 29 sem
apagar moedas, recorde ou passe.

## Modelos (Blender)

Os 29 personagens partem de uma base corporal livre de licença
**CC0 1.0** (Boy Base Body Mesh, de Mint), vestida e modificada por
nós no Blender para cada personagem original; a capivara guarda que
persegue o jogador é o modelo `modelos/capivara.glb`. As partes
articuladas são separadas (pivôs `corpo`, `quadril`, `tronco`,
`cabeca`, `ombro_esq`/`ombro_dir`, `cotovelo_esq`/`cotovelo_dir`,
`perna_esq`/`perna_dir`, `joelho_esq`/`joelho_dir`) para a animação
procedural da Godot, e os materiais nomeados (`camisa`, `calca`,
`bone`, `mochila`, `pele`, `cabelo`, `tenis`, `acento`) são
recoloridos pela Godot por personagem/estilo — material com outro
nome mantém a cor própria do modelo. Gorro/cachecol são malhas
separadas (`gorro_mesh`/`cachecol_mesh`), mostradas só no tema de
Natal (o boné `bone_mesh` some quando o gorro aparece), quando o
modelo tem essas malhas.

- Modelo antigo `modelos/personagem.glb` continua no projeto como
  reserva: se o modelo de um personagem ainda não existir ou não
  carregar, o jogo usa ele em vez de fechar.
- Scripts dos modelos antigos: `modelos/blender/modelar_personagens.py`
  e `modelos/blender/simplificar_modelos.py`. Depois de trocar um
  `.glb`, abrir o projeto no editor da Godot 3.3 para reimportar.

## Trocar de temporada (atualização sazonal)

1. Em `main.gd`, mude `TEMPORADA` (id novo, nome e preço em moedas).
2. Ajuste a tabela `recompensa_passe(nivel)` com os prêmios novos.
3. Troque a decoração/tema se quiser (função `criar_decor_natal`).
4. O save guarda o id da temporada: id novo zera passe/progresso da
   temporada antiga sem apagar moedas, personagens e recorde.

## Controles

Setas ou A/D trocam de trilha, seta para cima/W/Espaço pula,
seta para baixo/S rola, P/Esc pausa, F3 mostra FPS, F11/Alt+Enter
tela cheia, E faz emote no lobby. Na tela de personagens, setas
trocam de página, Enter equipa/compra e Esc volta. Toque/arrastar
também funciona. Sensibilidade e inverter esquerda/direita ficam
nas Configurações.

## Testes

`--zim-teste` roda o teste automático headless (corrida, lateral do
trem bate sem entrar, rampa sobe ao teto sem cair dentro, teto para
teto trocando de trilha, câmera sobe no teto e volta, lobby/moedas,
selecionar
personagem/estilo/comprar/equipar, comprar e resgatar o passe,
missões/estrelas/multiplicador, caixa do dia, loja/melhorias,
tela de resultados, revive com chave, prancha, cartões/páginas da
tela de personagens, configurações novas salvando/aplicando e
lobby detalhado/emote/foto/conquistas). `--zim-foto`,
`--zim-foto-lobby`, `--zim-foto-personagens`, `--zim-foto-passe`,
`--zim-foto-resultados`, `--zim-foto-missoes` e `--zim-foto-loja`
capturam fotos reais para conferência.

## O que fica para a próxima atualização sazonal

- Mais estilos/emotes por personagem e foto de cada um na grade.
- Mais trechos de cenário (túnel, ponte, estação coberta) e
  trenó/reno como detalhe maior.
- Emotes selecionáveis além da dancinha e trilha gratuita do passe.

## Se o jogo fechar sozinho ao abrir

O jogo grava `zim-log.txt` ao lado do executável marcando cada etapa
da inicialização; a última linha diz onde parou. O zip traz também
`ZIM-RUNNER-SEGURO.exe` (mesmo jogo, gráfico Baixo forçado, sem neve
e sem música no início) só como diagnóstico: se o normal fechar,
abra o SEGURO e envie o `zim-log.txt`.

## Novidades desta leva (codigo)

- **Historia**: o lobby ja e a cena — o personagem picha um Z no vagao
  com lata de spray na mao. Ao clicar JOGAR, a Capivara Guarda,
  zeladora dos trilhos, aparece apitando; ele se assusta e sai
  correndo (pulavel). Telinha HISTORIA no lobby e em Configuracoes.
- **Lobby limpo**: personagem equipado grande e central, capivara ao
  lado. Graficos/musica/Natal sairam da tela principal e foram para
  CONFIGURACOES. Botoes/paineis com textura, sombra e animacao de
  hover/clique; transicoes suaves entre telas.
- **Texturas por codigo** (128px, em cache): trem com grafite e
  ferrugem leve, predios com janelas/tijolinho/grafite, brita, grama,
  madeira, metal, vidro, placas, moedas com estrela, caixa misteriosa.
- **Bug da rampa corrigido**: pular subindo a rampa nunca mata (graca
  da rampa), mesmo com engasgo de frame no PC fraco. Teste em matriz
  de 13 cenarios (velocidades/posicoes/trilhas/engasgos): 0 mortes.
- **Palavra da estacao**: minimo 5 letras, troca a cada 5 dias
  (palavras de Natal so em dezembro). O HUD mostra so as letras ja
  coletadas; completar mostra selo verde e some ate a proxima.
- **Novidades de runner** (originais): bolha elastica (escudo + pulo
  alto), placa de impulso, estrela secreta no teto do trem (+1 de
  multiplicador) e dronezinho fiscal para rolar por baixo.
- **8 skates** com shape curvado, grafismo embaixo, trucks e rodas:
  Madeira, Foguete, Gelo, Dourado, Grafite Neon, Capivara, do Noel e
  Arco-Iris.
- **Otimizacao**: cache de malhas/materiais/texturas, pool de itens
  (moedas/barreiras/impulso/drone reaproveitam nos), menos nos por
  segmento de cenario (188 -> 153) e camera sem desenhar alem da
  neblina. Nenhum conteudo removido.

## Atualização dentro do jogo

Em **Configurações → Verificar atualizações**, o jogo consulta o
arquivo `versao.json` da branch `main` deste repositório
(`raw.githubusercontent.com/joprozim/ZIM-ROYALE/main/versao.json`),
compara com `VERSAO_JOGO` (constante em `main.gd`) e, se houver
versão maior, mostra o changelog em português simples e explica o
que vai acontecer **antes** de baixar. Ao clicar **Baixar e
atualizar**, o zip é baixado (só aceita URL deste repositório) com
progresso na tela; ao terminar, um atualizador auxiliar espera o
jogo fechar, extrai o zip numa pasta temporária, copia os arquivos
novos por cima dos velhos, apaga o zip e abre o jogo novo sozinho.
Nada de extrair na mão. O save (`user://zim_runner.json`, fora da
pasta do jogo) não é tocado: moedas, personagens e recorde
continuam.

### Como publicar uma atualização nova

1. Suba `VERSAO_JOGO` em `main.gd` (ex.: `1.4.0`) e exporte o zip
   Windows normalmente.
2. Crie uma **Release** no GitHub com a tag `v1.4.0` e anexe o
   `ZIM-RUNNER-Windows.zip`.
3. Atualize `versao.json` na `main`: `versao` maior que a anterior,
   `titulo`, `novidades` (lista em português simples, é o texto que
   o jogador lê antes de baixar), `tamanho_mb` aproximado e
   `zip_url` apontando para o zip da Release.
4. Pronto: quem estiver numa versão menor vê o aviso ao tocar em
   Verificar atualizações. Nunca diminua a versão do `versao.json`.
