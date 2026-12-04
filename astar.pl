:- encoding(utf8).

:- ensure_loaded(definicoes).

:- use_module(library(assoc)).
:- use_module(library(heaps)).

% astar(+Inicial, -Resultado)
%   Inicial é o estado inicial
%   Resultado é resultado(Movimentos, Expandidos, Gerados)
astar(Inicial, R) :-
    heuristica(Inicial, H),
    prioridade(0, H, P),
    list_to_heap([P-no(Inicial, 0, [])], Heap),
    list_to_assoc([Inicial-0], Melhor),
    astar(Heap, Melhor, 0, 1, R).

% astar(+Heap, +Melhor, +Exp, +Ger, -Resultado)
%   Heap é a fila de no(Estado, G, Caminho)
%   Melhor é a árvore AVL com o menor G de cada estado
%   Exp e Ger são os contadores

astar(Heap, Melhor, Exp, Ger, R) :-
    get_from_heap(Heap, _, no(E, G, Caminho), Heap1),
    (   get_assoc(E, Melhor, Gmin), G > Gmin
    ->  astar(Heap1, Melhor, Exp, Ger, R)
    ;   meta(E)
    ->  reverse(Caminho, Movs),
        R = resultado(Movs, Exp, Ger)
    ;   findall(Dir-Prox, sucessor(E, Dir, Prox), Sucessores),
        G1 is G + 1,
        foldl(inserir(G1, Caminho), Sucessores, Heap1-Melhor-Ger, Heap2-Melhor2-Ger2),
        Exp1 is Exp + 1,
        astar(Heap2, Melhor2, Exp1, Ger2, R)
    ).

% inserir(+G1, +Caminho, +Dir-Estado, +Heap0-Melhor0-Ger0, -Heap-Melhor-Ger)
%   G1 é o G do sucessor
%   Caminho sao os movimentos até o nó atual (ordem inversa)
%   Dir-Estado é o sucessor
%   os dois trios são heap, menores G e gerados antes e depois


inserir(G1, Caminho, Dir-E, Heap0-Melhor0-Ger0, Heap-Melhor-Ger) :-
    (   get_assoc(E, Melhor0, Gk), Gk =< G1
    ->  Heap0-Melhor0-Ger0 = Heap-Melhor-Ger
    ;   put_assoc(E, Melhor0, G1, Melhor),
        heuristica(E, H),
        prioridade(G1, H, P),
        add_to_heap(Heap0, P, no(E, G1, [Dir|Caminho]), Heap),
        Ger is Ger0 + 1
    ).

% prioridade(+G, +H, -P): G são os movimentos feitos; H é a estimativa do que falta; P ordena o heap (F = G + H decide e H desempata).
prioridade(G, H, P) :-
    P is (G + H) * 100000 + H.
