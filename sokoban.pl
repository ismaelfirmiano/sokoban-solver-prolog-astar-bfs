:- encoding(utf8).

:- ensure_loaded(definicoes).
:- ensure_loaded(bfs).
:- ensure_loaded(astar).

% executar(+Alg, +Inicial, -Movimentos, -Exp, -Ger, -Tempo)
% Alg é bfs ou astar; Inicial é o estado inicial
% Movimentos é a solução
% Exp e Ger são nós expandidos e gerados
% Tempo é o CPU em segundos.
executar(Alg, Inicial, Movimentos, Exp, Ger, Tempo) :-
    statistics(cputime, T0),
    once(call(Alg, Inicial, resultado(Movimentos, Exp, Ger))),
    statistics(cputime, T1),
    Tempo is T1 - T0.

% aplicar(+Movimentos, +Estado0, -Estado): Movimentos é a lista de c, b, e, d; Estado0 é o estado de partida; Estado é o estado final.
aplicar([], E, E).
aplicar([D|Ds], E0, E) :-
    sucessor(E0, D, E1), !,
    aplicar(Ds, E1, E).

% validar(+Movimentos, +Inicial): Movimentos é a solução a conferir; Inicial é o estado inicial (verdadeiro se chega à meta).
validar(Movimentos, Inicial) :-
    aplicar(Movimentos, Inicial, Final),
    meta(Final).

% resolver(+N, +Alg): N é o número do nível; Alg é bfs ou astar (mostra mapa, solução, contadores e tempo).
resolver(N, Alg) :-
    carregar_nivel(N, Inicial),
    format("~nNível ~w, algoritmo ~w~n", [N, Alg]),
    desenhar(Inicial),
    (   \+ heuristica(Inicial, _)
    ->  writeln('Sem solução: há caixa em posição sem saída.')
    ;   executar(Alg, Inicial, Movimentos, Exp, Ger, Tempo)
    ->  length(Movimentos, Passos),
        atomic_list_concat(Movimentos, Texto),
        format("Movimentos (~w): ~w~n", [Passos, Texto]),
        format("Nós expandidos: ~w, gerados: ~w, tempo: ~3f s~n", [Exp, Ger, Tempo]),
        (   validar(Movimentos, Inicial)
        ->  writeln('Solução validada.')
        ;   writeln('Erro: a sequência não resolve o nível.')
        )
    ;   writeln('Sem solução.')
    ).

% comparar(+N): N é o número do nível (mostra uma linha da tabela para a BFS e outra para o A*).
comparar(N) :-
    carregar_nivel(N, Inicial),
    format("~nNível ~w~n", [N]),
    format("~w~t~10|~w~t~18|~w~t~32|~w~t~46|~w~n",
           ['Algoritmo', 'Passos', 'Expandidos', 'Gerados', 'Tempo (s)']),
    forall(member(Alg, [bfs, astar]),
           (   executar(Alg, Inicial, Movimentos, Exp, Ger, Tempo)
           ->  length(Movimentos, Passos),
               format("~w~t~10|~w~t~18|~w~t~32|~w~t~46|~3f~n",
                      [Alg, Passos, Exp, Ger, Tempo])
           ;   format("~w~t~10|sem solução~n", [Alg])
           )).

comparar_todos :-
    forall(nivel(N, _), comparar(N)).

% animar(+N, +Alg): N é o número do nível; Alg é bfs ou astar (mostra o mapa a cada movimento).
animar(N, Alg) :-
    carregar_nivel(N, Inicial),
    executar(Alg, Inicial, Movimentos, _, _, _),
    nl,
    desenhar(Inicial),
    animar_passos(Movimentos, Inicial).

% animar_passos(+Movimentos, +Estado): Movimentos são os que faltam mostrar; Estado é o estado antes do primeiro deles.
animar_passos([], _).
animar_passos([D|Ds], E0) :-
    sucessor(E0, D, E1),
    format("~n~w~n", [D]),
    desenhar(E1),
    animar_passos(Ds, E1).

% desenhar(+Estado): Estado é estado(Jogador, Caixas); escreve o mapa na tela.
desenhar(estado(Jogador, Caixas)) :-
    dimensao(NL, NC),
    forall(between(1, NL, L),
           (   forall(between(1, NC, C),
                      (   simbolo(L, C, Jogador, Caixas, S),
                          write(S)
                      )),
               nl
           )).

% simbolo(+Linha, +Coluna, +Jogador, +Caixas, -Simbolo): Linha e Coluna sao a célula; Jogador é a posição Linha-Coluna dele; Caixas é a lista de Linha-Coluna; Simbolo é o caractere da célula.
simbolo(L, C, Jogador, Caixas, S) :-
    (   parede(L, C)
    ->  S = '#'
    ;   Jogador == L-C
    ->  (   alvo(L, C) -> S = '+' ; S = '@' )
    ;   memberchk(L-C, Caixas)
    ->  (   alvo(L, C) -> S = '*' ; S = '$' )
    ;   alvo(L, C)
    ->  S = '.'
    ;   S = ' '
    ).