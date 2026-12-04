# Trabalho de IA: Solucionador de Sokoban em Prolog

Trabalho da disciplina de Inteligência Artificial (UFF, 2026.2, Professora Flavia).

Autor: Ismael Firmiano Mesquita Calixto

## O jogo

Sokoban é um quebra-cabeça em grade. Um boneco precisa empurrar caixas até posições-alvo.

Regras:

- O boneco anda nas 4 direções (cima, baixo, esquerda, direita), uma célula por movimento.
- O boneco só empurra, nunca puxa, e só uma caixa de cada vez.
- Não é possível empurrar uma caixa contra uma parede ou contra outra caixa.
- O jogo termina quando todas as caixas estão sobre alvos.

## Tema do trabalho

Modelar o Sokoban em Prolog e encontrar automaticamente a sequência de movimentos que resolve cada nível. O programa implementa duas buscas, para comparação:

- **A\*** (algoritmo principal), com heurística admissível.
- **BFS** (busca em largura), usada como referência de otimalidade e de custo.

## Modelagem

**Mapa (fatos).** Cada nível é carregado em fatos dinâmicos: `parede(L, C)`, `alvo(L, C)` e `dimensao(NL, NC)`.

**Estado.** `estado(Jogador, Caixas)`, onde `Jogador` é `Linha-Coluna` e `Caixas` é uma lista ordenada de `Linha-Coluna`. A ordenação dá uma única representação para estados equivalentes, o que permite detectar repetidos.

**Movimentos.** `sucessor(Estado, Direcao, NovoEstado)` gera os estados vizinhos. As direções são `c` (cima), `b` (baixo), `e` (esquerda) e `d` (direita). Se há caixa na célula de destino, o movimento só é válido quando a célula seguinte é livre, não tem caixa e não é um beco sem saída.

**Meta.** Todas as caixas em células de alvo.

**Custo.** Cada movimento do jogador custa 1. Os dois algoritmos devolvem, portanto, solução com o menor número de movimentos.

### Heurística

A heurística é calculada uma vez por nível, por propagação reversa a partir dos alvos. O custo de uma célula é o menor número de empurrões para levar uma caixa dali até algum alvo, ignorando as outras caixas. A heurística de um estado é a soma desses custos para todas as caixas.

- É **admissível**: cada caixa precisa de, no mínimo, esse número de empurrões, e cada empurrão é um movimento.
- É **consistente**: um movimento altera o custo de no máximo uma caixa em 1.
- Células que nunca recebem custo são becos sem saída (por exemplo, cantos sem alvo). Empurrar uma caixa para elas é descartado na geração dos sucessores, o que poda a busca.

### Estruturas

- BFS: fila funcional (duas listas) e conjunto de visitados em árvore AVL (`library(assoc)`).
- A\*: fila de prioridade em heap (`library(heaps)`), ordenada por F = G + H, com desempate pelo menor H. Um mapa guarda o menor G conhecido de cada estado.

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `sokoban.pl` | Modelagem, BFS, A*, execução e saída |
| `niveis.pl` | Os 7 níveis, em ordem crescente de dificuldade |

## Como executar

Requer SWI-Prolog.

```
swipl -l sokoban.pl
```

Dentro do interpretador:

```
?- resolver(3, astar).     % resolve o nível 3 com A*
?- resolver(3, bfs).       % resolve o nível 3 com BFS
?- comparar(6).            % tabela BFS x A* no nível 6
?- comparar_todos.         % tabela de todos os níveis
?- animar(1, astar).       % mostra a solução passo a passo
```

`resolver/2` desenha o nível, imprime a sequência de movimentos, o número de nós expandidos e gerados e o tempo, e valida a solução aplicando os movimentos ao estado inicial.

## Formato dos níveis

Cada nível é uma lista de átomos em `niveis.pl`, todos com o mesmo comprimento.

| Símbolo | Significado |
|---|---|
| `#` | parede |
| `@` | jogador |
| `+` | jogador sobre alvo |
| `$` | caixa |
| `*` | caixa sobre alvo |
| `.` | alvo |
| espaço | chão |

Para adicionar um nível, basta incluir um novo fato `nivel(N, [...])`. O mapa deve ser fechado por paredes.

## Níveis e soluções ótimas

Número mínimo de movimentos de cada nível, igual para BFS e A\*:

| Nível | Caixas | Movimentos |
|---|---|---|
| 1 | 1 | 3 |
| 2 | 2 | 4 |
| 3 | 2 | 11 |
| 4 | 4 | 12 |
| 5 | 4 | 14 |
| 6 | 4 | 22 |
| 7 | 4 | 26 |

O A\* expande bem menos nós que a BFS nos níveis maiores. Os números exatos de nós expandidos, gerados e o tempo de cada execução saem em `?- comparar_todos.` e estão no relatório.

## Limitações

- A heurística soma as distâncias de cada caixa e ignora a interação entre caixas, então não detecta travamentos entre duas ou mais caixas (por exemplo, duas caixas lado a lado junto a uma parede).
- A busca anda uma célula por movimento. Em níveis grandes o número de estados cresce rápido, e o uso de memória é o fator limitante.
