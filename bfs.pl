:- encoding(utf8).

:- ensure_loaded(definicoes).

:- use_module(library(assoc)).

%  ---- bfs(+Inicial, -Resultado): Inicial é o estado inicial; Resultado é resultado(Movimentos, Expandidos, Gerados) ---- 
bfs(Inicial, R) :-
    list_to_assoc([Inicial-1], Vistos),
    Fila = [no(Inicial, [])|Fim],
    bfs(Fila, Fim, Vistos, 0, 1, R).

% ---- bfs(+Fila, +Fim, +Vistos, +Exp, +Ger, -Resultado) ---- 
% Fila é a lista aberta de no(Estado, Caminho)
% Fim é a cauda dela
% Vistos é a árvore AVL de estados vistos
% Exp e Ger são os contadores.
bfs(Fila, Fim, _, _, _, _) :- Fila == Fim, !, fail.
bfs([no(E, Caminho)|Resto], Fim, Vistos, Exp, Ger, R) :-
    (   meta(E)
    ->  reverse(Caminho, Movs),
        R = resultado(Movs, Exp, Ger)
    ;   findall(Dir-Prox, sucessor(E, Dir, Prox), Sucessores),
        foldl(visitar(Caminho), Sucessores, Vistos-Fim-Ger, Vistos2-Fim2-Ger2),
        Exp1 is Exp + 1,
        bfs(Resto, Fim2, Vistos2, Exp1, Ger2, R)
    ).

%  ---- visitar(+Caminho, +Dir-Estado, +Vistos0-Fim0-Ger0, -Vistos-Fim-Ger) ---- 
% Caminho sao os movimentos até o nó atual (ordem inversa)
% Dir-Estado é o sucessor
% os dois trios são vistos, cauda da fila e gerados antes e depois.
visitar(Caminho, Dir-E, Vistos0-Fim0-Ger0, Vistos-Fim-Ger) :-
    (   get_assoc(E, Vistos0, _)
    ->  Vistos0-Fim0-Ger0 = Vistos-Fim-Ger
    ;   put_assoc(E, Vistos0, 1, Vistos),
        Fim0 = [no(E, [Dir|Caminho])|Fim],
        Ger is Ger0 + 1
    ).
