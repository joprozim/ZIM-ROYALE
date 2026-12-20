# ZIM RUNNER: Fuga nos Trilhos

Runner 3D leve e **original** feito na **Godot 3.3** (GLES2), pensado para rodar liso em PC fraco com Windows 7 ou 10. Corra em 3 trilhas, desvie de trens e barreiras, pule, role, suba no teto do vagão e colete moedas — fugindo da capivara guarda da estação!

> Jogo original, criado do zero. Só o gênero (runner de 3 trilhas) é referência: personagem, nomes, cores, sons e arte são nossos, sem copiar nenhum jogo conhecido.

## Nota sobre este repositório

Este repositório antes guardava o **ZIM ROYALE** (Battle Royale). No teste no notebook do dono, o mundo 3D não renderizou (só céu azul e HUD), e ele decidiu apagar tudo e fazer este runner no mesmo repositório. O histórico do jogo antigo continua nos commits anteriores.

### O bug da tela azul — causa encontrada

Reproduzimos o problema aqui e isolamos a causa: o `project.godot` antigo tinha a linha `quality/intended_usage/framebuffer_allocation=0`, que configura o framebuffer para **2D** e impede o mundo 3D de desenhar (o HUD 2D continuava aparecendo, igual ao print). Removendo essa linha, o 3D volta. Este jogo não usa essa configuração. Além disso, por segurança em PC antigo, usamos câmera simples e fixa atrás do jogador, céu por cor sólida, névoa leve, uma luz só e nada de resolução dinâmica.

## Como jogar

Baixe o zip do executável, extraia e clique duas vezes em `ZIM-RUNNER.exe`. Não precisa instalar nada. No notebook fraco, use o gráfico **Baixo**.

Para abrir o projeto: Godot 3.3, **Importar**, escolha `project.godot`, aperte F5.

## Controles

- **← →** ou **A/D**: trocar de trilha
- **Espaço / W / ↑**: pular
- **S / ↓**: rolar por baixo da placa
- **Esc / P**: pausar
- **F3**: mostra FPS
- Celular: deslize para os lados/cima/baixo, toque para pular

## O que tem no jogo

- Menu com personagem visível acenando, JOGAR gigante, recorde, moedas e gráficos Baixo/Médio/Alto salvos
- Personagem original modelado por código (cabeça, boné, mochila, braços e pernas articulados) com corrida, pulo e rolamento animados por código
- Capivara guarda da estação perseguindo no começo
- Trens parados (suba pela rampa e corra no teto) e trens vindo de frente com aviso
- Cavalete para pular, placa alta para rolar, moedas em fileira e arco
- Ímã de moedas e tênis de pulo alto temporários
- Velocidade aumenta com o tempo; pontos, moedas e recorde salvos
- 4 skins originais compráveis só com moedas ganhas jogando (nada de dinheiro real)
- Cenário com trilhos, dormentes, postes, prédios coloridos, árvores e nuvens, reciclado em segmentos para rodar liso
- Sons sintetizados por código (moeda, pulo, rolamento, batida, trem chegando)

## Créditos

- Fonte Lilita One (SIL Open Font License 1.1), em `fontes/` com a licença.
- Todo o resto (código, personagem, cenário e sons) é original deste projeto.

Feito com ajuda de IA, com as ideias, testes e cobranças do dono do projeto.
