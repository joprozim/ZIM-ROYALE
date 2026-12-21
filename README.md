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
- Gráficos Baixo/Médio/Alto no lobby; o Baixo é pensado para notebook
  antigo (sem sombra real, neve reduzida).

## O que tem no jogo

- **Lobby completo**: moedas sempre visíveis, recorde, nível/XP,
  botões grandes (Personagens, Passe de Natal, Missões, Pranchas/Loja),
  personagem equipado em destaque e cenário natalino atrás.
- **Tela de personagens** (original nossa): 6 personagens originais,
  cada um com 3 estilos (Original, Noite Neon, Festa de Natal),
  personagem grande girando/acenando, preço em moedas do jogo,
  botão EQUIPAR/COMPRAR e voltar mantendo o equipado no lobby.
- **Passe de batalha da temporada "Natal nos Trilhos"**: 800 moedas
  do jogo (nunca dinheiro real), 20 níveis com moedas, estilos,
  pranchas, personagem e dancinha; progresso jogando e em missões.
- **Tema de Natal**: luzinhas, guirlandas, pinheiros enfeitados,
  neve caindo e nos telhados, presentes, trenó de detalhe nos
  vagões (guirlanda/luzes/neve), gorro e cachecol no personagem,
  moedas viram enfeites dourados. Liga sozinho em dezembro e dá
  para ligar/desligar no lobby.
- **Pranchas/skates**: 4 pranchas; equipada, dá uma segunda chance
  por corrida e aparece sob os pés com cor/efeito próprio.
- **Power-ups**: ímã, tênis de pulo alto, pontos em dobro, escudo
  (segunda chance) e moeda grande.
- **Missões diárias** (3 por dia) e **conquistas**, tudo com prêmio
  em moedas do jogo.
- **Música de fundo** original sintetizada em loop + sons, com
  botão liga/desliga.
- Obstáculos variados: cavalete, placa alta, pilha de presentes,
  boneco de neve, cone, trem parado e trem vindo de frente.
- **Trem só pela rampa frontal**: subir no teto só vindo pela
  rampa/escada da frente na mesma trilha; trocar de trilha para
  cima de um vagão sem rampa bate na parede, nunca teleporta.

## Modelos (Blender)

Personagem e capivara foram modelados no Blender (headless, na
máquina de desenvolvimento) por script Python, com partes
articuladas separadas para a animação procedural da Godot:

- Script: `modelos/blender/modelar_personagens.py`
- Exportados: `modelos/personagem.glb` (~8,4 mil triângulos) e
  `modelos/capivara.glb` (~3,6 mil triângulos), simplificados com
  `modelos/blender/simplificar_modelos.py` sem mudar a aparência, materiais nomeados
  (`camisa`, `bone`, `mochila`...) que a Godot recolore por
  personagem/estilo. Gorro/cachecol são malhas separadas, mostradas
  só no tema de Natal (o boné some quando o gorro aparece).
- Regenerar: `blender -b --factory-startup -P modelos/blender/modelar_personagens.py`
  e depois abrir o projeto no editor da Godot 3.3 para reimportar.

## Trocar de temporada (atualização sazonal)

1. Em `main.gd`, mude `TEMPORADA` (id novo, nome e preço em moedas).
2. Ajuste a tabela `recompensa_passe(nivel)` com os prêmios novos.
3. Troque a decoração/tema se quiser (função `criar_decor_natal`).
4. O save guarda o id da temporada: id novo zera passe/progresso da
   temporada antiga sem apagar moedas, personagens e recorde.

## Controles

Setas ou A/D trocam de trilha, seta para cima/W/Espaço pula,
seta para baixo/S rola, P/Esc pausa, F3 mostra FPS. Toque/arrastar
também funciona.

## Testes

`--zim-teste` roda o teste automático headless (corrida, trem pelo
lado bate e não sobe, rampa sobe ao teto, lobby/moedas, selecionar
personagem/estilo/comprar/equipar, comprar e resgatar o passe,
missões e prancha). `--zim-foto`, `--zim-foto-lobby` e
`--zim-foto-personagens` capturam fotos reais para conferência.

## O que fica para a próxima atualização sazonal

- Modelos Blender únicos por personagem (hoje são variações
  caprichadas de cor/cabelo/roupa sobre o mesmo modelo articulado).
- Mais trechos de cenário (túnel, ponte, estação coberta) e
  trenó/reno como detalhe maior.
- Emotes selecionáveis além da dancinha e trilha gratuita do passe.

## Se o jogo fechar sozinho ao abrir

O jogo grava `zim-log.txt` ao lado do executável marcando cada etapa
da inicialização; a última linha diz onde parou. O zip traz também
`ZIM-RUNNER-SEGURO.exe` (mesmo jogo, gráfico Baixo forçado, sem neve
e sem música no início) só como diagnóstico: se o normal fechar,
abra o SEGURO e envie o `zim-log.txt`.
