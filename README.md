# ZIM ROYALE

Battle Royale leve e original feito na **Godot 3.3**, pensado para rodar liso em PC fraco (testado pensando num Celeron antigo com 4 GB de RAM) e também ficar bonito em PC forte, com gráficos **Baixo / Médio / Alto**.

> Jogo original, criado do zero. Inspiração de gênero apenas — nenhum nome, desenho, som ou asset copiado de outro jogo. Todos os sons são sintetizados por código dentro do próprio jogo.

## Como jogar

1. Baixe a [Godot 3.3](https://godotengine.org/download) (a versão 3.x, não a 4.x).
2. Abra a Godot, clique em **Importar** e escolha o arquivo `project.godot` desta pasta.
3. Aperte **F5** ou o botão de play.

**Controles:** WASD anda (e guia o guarda-chuva na queda) · Mouse olha · Botão direito mira (câmera de ombro) · Clique atira · **1/2/3** troca de arma · **R** recarrega · **G** joga granada (**Q** troca o tipo) · **4** bandagem · **5** kit · **6** suco de escudo · **7** escudo cheio · **E** tirolesa ou entra/sai do Buggy · **X** buzina do Buggy (Espaço freia dirigindo) · **F** coloca Mola de Circo · **V** skate · **B** roda de emotes · Shift corre · Espaço pula · Ctrl agacha · H troca o ombro · F3 desempenho · Esc menu. No menu dá para escolher a dificuldade dos bots (Treino/Normal/Lenda), sensibilidade, inverter Y, mira segurar/alternar, reduzir tremida, tamanho do HUD e cor da mira — tudo salvo.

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
- Fonte de título própria (66): entrou na E5 (Lilita One, licença OFL, em `fontes/`).
- Sons de biblioteca CC0 (70, 71): não foram usados; todos os sons atuais são sintetizados (72). Se um dia entrar arquivo externo, será só CC0 com crédito registrado aqui.
- Lobby com personagem 3D (10): entrou na E5.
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
- Sons CC0 de biblioteca (70, 71) seguem sem uso; todos os sons continuam sintetizados. A fonte própria (66) entrou na E5.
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

### Etapa 5 — lobby, Zins, Trilha, loja, skins e emotes ✅
Da pesquisa de 100 ideias, entraram os itens da E5 (e a fonte pendente da E2):

- **Lobby que é o jogo** (10): personagem visível num palquinho roxo na ilha, girando devagar com a skin equipada, câmera em arco lento, JOGAR gigante, saldo de Zins e nível/título sempre visíveis, botões LOJA / TRILHA ZIM / MISSÕES / PERFIL.
- **Moeda Zins só jogando** (51): toda partida rende — 20 de participação + 15 por abate + bônus de posição (150 vitória, 70 TOP 5, 35 TOP 10). Tela de fim mostra a conta animada de Zins e XP. **Nada de dinheiro real, nunca.**
- **Nível, título e estatísticas** (52): XP vira nível (200 XP por nível) e título, de "Novato da Ilha" até "Lenda do Farol". Tela de perfil com partidas, vitórias, TOP 5, abates, dano, baús e cura no total.
- **Trilha ZIM** (53): passe 100% grátis com 30 níveis e recompensa visível (Zins, skins e emotes). **Não expira e não apaga** — continue quando quiser, sem pressão. As skins/emotes da Trilha também estão na loja pelo preço normal, então ninguém fica refém de prazo. Missão semanal simples incluída.
- **Loja só com Zins, sem armadilha** (54): loja permanente, preço fixo, sem caixa aleatória, sem escassez falsa e sem item que some. Clique numa skin para **experimentar no personagem do lobby** antes de comprar; clique de novo para comprar e equipar.
- **Skins originais da ilha** (55): Aventureiro da Ilha, Pescador de Rio, Festa Junina, Exploradora do Cerrado, Robô de Lata, Pirata de Lago e Astronauta de Papelão — só cor/forma (chapéu de palha, antena, capacete de vidro...), mesma caixa de colisão, nenhuma dá vantagem.
- **Emotes simples e originais** (56): acenar (grátis), sentar e descansar, mostrar coração e dança de 2 tempos com som. Roda de emotes na tecla **B** (teclas 1–4 ou clique); dá para testar no personagem do lobby pela loja.
- **Missões diárias e conquista secreta** (57): 3 missões por dia (abates, baús, TOP 5, cura, partidas, dano) + 1 da semana, resgate manual em Zins. Perdeu um dia? Sem dívida e sem punição. Conquista secreta engraçada com dica no painel de missões (+100 Zins).
- **Progresso salvo com backup** (58): tudo em `user://zim_progresso.json`, com cópia `zim_progresso.json.bak` gravada antes de cada sobrescrita; se o arquivo principal corromper, o jogo recupera do backup sozinho.
- **Ícones desenhados no mesmo estilo** (69): moeda, coração, escudo, bala, baú, granada, estrela e troféu desenhados por código (contorno grosso, 2 cores) — usados no lobby, HUD e tela de fim. Nada de emoji solto.
- **Fonte própria** (66, pendente da E2): **Lilita One** em títulos, botões, HUD e placas do mundo.

**Ficou parcial / para depois (honesto):**
- A dança gira e pula no personagem do lobby; na partida, o emote mexe os braços (a rotação do corpo é da mira), e "sentar" na partida abaixa só os braços — sentar de verdade no chão fica para uma próxima leva.
- Ícones (69) entraram nos lugares principais (moeda/coração/escudo); bala/baú/granada/estrela/troféu já estão desenhados no código, mas ainda não aparecem em todos os lugares do HUD/loja.
- Missões diárias são sorteadas pela data do PC (sem servidor): trocar a data do relógio troca as missões — como é tudo grátis e local, não há o que proteger.
- Visual do lobby, skins e emotes ainda precisam do teste jogando de verdade no notebook — headless não prova isso.

### Etapa 6 — buggy, modos, evento, desafio e tela dividida ✅
Da pesquisa de 100 ideias, entraram os itens da E6 (botão **MODOS** no menu):

- **Buggy de Praia** (49): 3 buggies abertos espalhados (pracinha, Porto das Latas e Vila Barro Alto), com gaiola, tetinho de palha, faróis e placa. **E** entra/sai, WASD dirige, Espaço freia/derrapa, **X** buzina (e entrega sua posição, igual tiro). Física simples e divertida: acelera, vira pior em alta velocidade, rio segura o buggy, batida forte machuca a lataria, fumaça quando está quase quebrando e ele quebra de vez com tiro/explosão/batida. A lataria segura parte do tiro em quem dirige, atropelar em velocidade dá dano, som do motor acompanha a velocidade e **bot fugindo da zona pode pegar um buggy livre** e dirigir até a zona.
- **Corrida da Zona** (89): zona já nasce menor (110 m) e fecha rápido, você começa com Fuzil ZIM-1 bom e 25 de escudo — partida de uns 4 minutos.
- **Só Escopeta / Só Arco** (90): você, os 19 bots e todo o loot de arma do chão usam só a Escopeta Trovão Curto ou só o Arco de Bambu.
- **Zumbis de Lata** (90): modo cooperativo de ondas na Vila Barro Alto — 5 ondas de robôs de lata com antena e olhos vermelhos que perseguem, gemem, balançam andando e batem de perto. Onda limpa devolve vida e munição; recompensa em Zins/XP pelas ondas e abates. Dá para jogar de tela dividida junto? Ainda não: zumbis perseguem o jogador mais perto se o Jogador 2 existir, mas o modo é pensado para 1 jogador por vez.
- **Evento pela data do PC** (91): Festa Junina em junho (bandeirinhas e fogueira), Festa das Luzes em dezembro (pinheiro com luzinhas), Aniversário do ZIM em 19/12 (bolo gigante no farol), Noite Roxa no fim de outubro (abóboras roxas) e Carnaval da Pracinha em fevereiro (confete). Só decoração e mensagem no menu/partida, sem servidor.
- **Desafio do Dia** (92): a semente é a data de hoje — mesmo loot (posição e arma), mesmos bots, baús e ponto de queda para todo mundo no mesmo dia. Pontos por abates e posição, recorde salvo no progresso e mostrado no painel de modos e na tela de fim.
- **Tela dividida local** (97): 2 jogadores no mesmo PC/teclado, metade direita da tela com câmera própria no mesmo mundo. Jogador 1 no mouse/WASD; **Jogador 2 nas setas** (cima/baixo anda, esquerda/direita vira), **Enter atira** e **/** pula. Quem cai volta perto do amigo. Recompensa normal da partida, mais bônus de modo (+20 Zins em qualquer modo extra).

**Ficou parcial / para depois (honesto):**
- Tela dividida (97) é a base jogável, não a versão completa: o Jogador 2 não pega loot, não cura, não usa granada/buggy/tirolesa e não tem mira de ombro; os bots rivais focam o Jogador 1 (os zumbis perseguem o mais perto). HUD principal continua do Jogador 1, com a vida do Jogador 2 no canto da metade dele. Em PC fraco, jogue no gráfico Baixo: são duas câmeras desenhando o mundo.
- Bot de buggy (49) só pega o carro para fugir da zona e desce ao chegar; ele não atira dirigindo, não buzina e não escolhe rota esperta (vai reto ao alvo, pode enroscar em casa/árvore).
- Zumbis de Lata (90) não têm chefão nem tipos diferentes ainda: cada onda é mais zumbis, mais vida, mais velocidade e mais dano. A zona não aperta nesse modo.
- Evento por data (91) é decoração + mensagem; missão especial de evento ainda não entrou. Trocar a data do PC troca o evento e o Desafio do Dia — como é tudo grátis e local, não há o que proteger.
- Desafio do Dia (92) fixa loot/bots/baús/queda, mas o comportamento dos bots durante a partida continua com sorteio normal: a comparação é do recorde, não uma partida idêntica segundo a segundo.
- Visual, sensação de dirigir, ondas e tela dividida ainda precisam do teste jogando de verdade no notebook — headless não prova isso.

## Créditos

- **Fonte Lilita One** © Juan Montoreano, licença SIL Open Font License 1.1 — arquivo e licença em `fontes/`.
- Sons: todos sintetizados por código dentro do jogo (nenhum arquivo externo).
- Modelos/texturas: gerados por código; nenhum asset copiado de outro jogo.

## Roteiro

O jogo está sendo construído por etapas, a partir de uma pesquisa com 100 ideias de melhoria aprovadas pelo dono do projeto:

- **E2** — Sensação do tiro, identidade visual, som, câmera de ombro, HUD limpo, performance medida ✅
- **E3** — Mapa com lugares nomeados, casas com interior, bots mais humanos ✅
- **E4** — Armas com nome próprio, raridades, acessórios, granadas, cura ✅
- **E5** — Lobby, moeda Zins (só jogando, sem dinheiro real), passe grátis, skins e emotes originais ✅
- **E6** — Modos extras e um veículo leve ✅
- **E7** — Online (parte difícil, por último)

## Regras do projeto

- Tudo original; sons e assets apenas livres (CC0) com crédito registrado
- Economia só com moeda ganha jogando — nada de pagar para vencer
- Leve de verdade: rodar liso no Baixo é requisito, não bônus

## Teste automático (desenvolvedor)

Com a Godot 3.3 headless: `godot --path . -- --zim-teste` entra na partida, confere lugares nomeados, parede/porta da casa, percepção do bot, atira num bot, força TOP 5, troca de arma/raridade/acessório, recarrega, explode granada, testa fumaça, cura com tempo, rio, caixa de suprimento, sino, anúncio/legenda, mola/skate/tirolesa e entra no tutorial, confere também a E5 (ganhar Zins, comprar/equipar skin, emote, missão, Trilha, salvar/recarregar e recuperar do backup com o arquivo principal corrompido, usando save de teste separado) e a E6 (evento por data simulada, mesma semente do desafio, entrar/dirigir/buzinar/sair do buggy, modos corrida/escopeta/arco, tela dividida com Jogador 2 andando e atirando, onda de zumbis perseguindo e morrendo), imprimindo `ZIM_TESTE_OK` antes de sair sozinho.

---

Feito com ajuda de IA, com as ideias, testes e cobranças do dono do projeto.
