:- encoding(utf8).

:- use_module(library(lists)).
:- ensure_loaded(niveis).

% Fatos do nível atual: parede(Linha, Coluna), alvo(Linha, Coluna), dimensao(NumLinhas, NumColunas) e custo_caixa(Linha, Coluna, Custo), com Custo sendo os empurrões mínimos até algum alvo.
:- dynamic parede/2, alvo/2, dimensao/2, custo_caixa/3.

% direcao(?Nome, ?DeltaLinha, ?DeltaColuna): Nome é c, b, e ou d; DeltaLinha e DeltaColuna são quanto a linha e a coluna mudam ao andar nessa direção.
direcao(c, -1,  0).
direcao(b,  1,  0).
direcao(e,  0, -1).
direcao(d,  0,  1).

% carregar_nivel(+N, -Estado): N é o número do nível em niveis.pl; Estado é o estado(Jogador, Caixas) inicial, com Caixas ordenada.
carregar_nivel(N, estado(Jogador, Caixas)) :-
    nivel(N, Linhas),
    limpar_mapa,
    length(Linhas, NL),
    Linhas = [Primeira|_],
    atom_length(Primeira, NC),
    assertz(dimensao(NL, NC)),
    celulas_do_mapa(Linhas, Celulas),
    forall(member(Cel, Celulas), registrar_celula(Cel)),
    posicoes(Celulas, ['@', '+'], [Jogador]),
    posicoes(Celulas, ['$', '*'], Posicoes),
    msort(Posicoes, Caixas),
    calcular_custos.

limpar_mapa :-
    retractall(parede(_, _)),
    retractall(alvo(_, _)),
    retractall(dimensao(_, _)),
    retractall(custo_caixa(_, _, _)).

% celulas_do_mapa(+Linhas, -Celulas): Linhas é a lista de átomos do mapa; Celulas é a lista de cel(Linha, Coluna, Simbolo).
celulas_do_mapa(Linhas, Celulas) :-
    findall(cel(L, C, S),
            (   nth1(L, Linhas, Linha),
                atom_chars(Linha, Simbolos),
                nth1(C, Simbolos, S)
            ),
            Celulas).

% registrar_celula(+Celula): Celula é cel(Linha, Coluna, Simbolo); registra parede ou alvo conforme o símbolo.
registrar_celula(cel(L, C, S)) :-
    (   S == '#'
    ->  assertz(parede(L, C))
    ;   true
    ),
    (   memberchk(S, ['.', '*', '+'])
    ->  assertz(alvo(L, C))
    ;   true
    ).

% posicoes(+Celulas, +Simbolos, -Posicoes): Celulas é a lista de cel/3; Simbolos são os símbolos procurados; Posicoes é a lista de Linha-Coluna que combinam.
posicoes(Celulas, Simbolos, Posicoes) :-
    findall(L-C,
            (   member(cel(L, C, S), Celulas),
                memberchk(S, Simbolos)
            ),
            Posicoes).

% livre(+Linha, +Coluna): verdadeiro se a célula está dentro do mapa e não é parede.
livre(L, C) :-
    dimensao(NL, NC),
    L >= 1, L =< NL,
    C >= 1, C =< NC,
    \+ parede(L, C).

calcular_custos :-
    findall(L-C, alvo(L, C), Alvos),
    forall(member(L-C, Alvos), assertz(custo_caixa(L, C, 0))),
    propagar(Alvos, 0).

% propagar(+Fronteira, +Distancia): Fronteira é a lista de Linha-Coluna da camada atual; Distancia é o custo dela (a próxima camada recebe Distancia + 1).
propagar([], _) :- !.
propagar(Fronteira, D) :-
    D1 is D + 1,
    findall(L-C,
            (   member(RL-RC, Fronteira),
                direcao(_, DL, DC),
                L is RL - DL,
                C is RC - DC,
                PL is RL - 2*DL,
                PC is RC - 2*DC,
                livre(L, C),
                livre(PL, PC),
                \+ custo_caixa(L, C, _)
            ),
            Novas0),
    sort(Novas0, Novas),
    forall(member(L-C, Novas), assertz(custo_caixa(L, C, D1))),
    propagar(Novas, D1).

% heuristica(+Estado, -H): Estado é estado(Jogador, Caixas); H é a soma dos custos das caixas (falha se alguma está em beco sem saída).
heuristica(estado(_, Caixas), H) :-
    soma_custos(Caixas, 0, H).

% soma_custos(+Caixas, +Acumulador, -Soma): Caixas é a lista de Linha-Coluna; Acumulador é a soma parcial (começa em 0); Soma é o total.
soma_custos([], H, H).
soma_custos([L-C|Resto], Acc, H) :-
    custo_caixa(L, C, D),
    Acc1 is Acc + D,
    soma_custos(Resto, Acc1, H).

% meta(+Estado): Estado é estado(Jogador, Caixas); verdadeiro se todas as caixas estão sobre alvos.
meta(estado(_, Caixas)) :-
    forall(member(L-C, Caixas), alvo(L, C)).

% sucessor(+Estado, ?Direcao, -NovoEstado): Estado é o estado atual; Direcao é c, b, e ou d; NovoEstado é o estado após o movimento (falha se for inválido).
sucessor(estado(L-C, Caixas), Dir, estado(L2-C2, Caixas2)) :-
    direcao(Dir, DL, DC),
    L2 is L + DL,
    C2 is C + DC,
    livre(L2, C2),
    (   memberchk(L2-C2, Caixas)
    ->  L3 is L2 + DL,
        C3 is C2 + DC,
        livre(L3, C3),
        \+ memberchk(L3-C3, Caixas),
        custo_caixa(L3, C3, _),
        select(L2-C2, Caixas, Resto),
        msort([L3-C3|Resto], Caixas2)
    ;   Caixas2 = Caixas
    ).
