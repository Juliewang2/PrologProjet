:- dynamic plateau/1.
%%% permet l'assertion et le retrait de faits plateau/1

%CHAZARD Louan, ID HAMMOUCHE Reda, WANG Jiayi, DUMAN Gamze-Nur, VUILLET-PETITE Castille



% Pas d'argument, on va chercher le plateau en base. On pourrait le passer en argument.

move(Move, Plateau, New_plateau) :-
    coup_valide(Move, Plateau),
    New_plateau is Plateau-Move,
    !.

affichePlateau :-
    plateau(N),
    foreach(between(1, N, _),write('|')).

afficheLigne([X|Plateau]) :-
    afficheCase(X),
    forall(member(Y, Plateau), (write(' | '), afficheCase(Y))),
    nl.

afficheCase(C) :- var(C), write('|').
afficheCase(C) :- nonvar(C), write(C).

changer(j1, j2).
changer(j2, j1).

ia(Plateau, Coup, _Joueur) :-
    moves(Liste, Plateau),
    random_member(Coup, Liste).

ia1(Plateau, Coup, Joueur):-
    minmax(0, Plateau, Joueur, Coup, _Score, Joueur).

coup_valide(Coup, Plateau):-
    member(Coup, [1,2,3]),
    Plateau - Coup >= 0.

filtrer_coup_valide([], _, []).
filtrer_coup_valide([C|Liste_move], Plateau, [C|Valide_coup]):-
    Plateau - C >= 0,
    filtrer_coup_valide(Liste_move, Plateau, Valide_coup).
filtrer_coup_valide([C|Liste_candidat_move], Plateau, Valide_coup):-
     Plateau - C < 0,
     filtrer_coup_valide(Liste_candidat_move, Plateau, Valide_coup).

moves(List_move, Plateau) :-
    filtrer_coup_valide([1,2,3], Plateau, List_move).

% score(+Plateau, +Joueur, +Maximize, -Score)
% Joueur : celui qui doit jouer ; Score vu par Maximize
% Plateau = 0 : l'adversaire vient de prendre le dernier -> Joueur gagne
% Plateau = 1 : Joueur est obligé de prendre le dernier -> Joueur perd
score(0, Joueur, Maximize,  1) :- Joueur == Maximize, !.
score(0, _,      _,        -1) :- !.
score(1, Joueur, Maximize, -1) :- Joueur == Maximize, !.
score(1, _,      _,         1) :- !.
score(_, _,      _,         0).   % profondeur max atteinte, on ne sait pas


minmax(Depth, Plateau, Joueur, Best_move, Score, Maximize) :-
    Depth < 7, %%% cuts the search tree at a depth of 7
    Plateau > 1, %%% sinon la partie est finie -> on évalue
    New_depth is Depth + 1,
    moves(Moves, Plateau),          %%% get the list of available moves
    !,
    best(New_depth, Plateau, Joueur, Moves, Best_move, Score, Maximize),  %%% recursively determine the best available move
    !
    .

minmax(_, Plateau, Joueur, _, Score, Maximize) :-
    score(Plateau, Joueur, Maximize, Score).

%.......................................
% best
%.......................................
% determines the best move in a given list of moves by recursively calling minimax

best(Depth, Plateau, J1, [Move], Best_move, Score, Maximize) :-
    move(Move, Plateau, New_plateau),        %%% apply that move to the board,
    changer(J1, J2),
    !,
    minmax(Depth, New_plateau, J2, _Best_move, Score, Maximize),  %%% then recursively search for the utility value of that move.
    Best_move = Move, !,
    output_value(Depth, Best_move, Score),
    !
    .

% if there is more than one move in the list...

best(Depth, Plateau, J1, [Move|T], Best_move, Score, Maximize) :-
    move(Move, Plateau, New_plateau),             %%% apply the first move (in the list) to the board,
    changer(J1, J2),
    !,
    minmax(Depth, New_plateau, J2, _Best_move, Score1, Maximize),      %%% recursively search for the utility value of that move,
    best(Depth, Plateau, J1, T, Best_move2, Score2, Maximize),         %%% determine the best move of the remaining moves,
    output_value(Depth, Best_move2, Score2), %%% not that useful outputs the best move excluding the current Move
    better(Depth, J1, Move, Score1, Best_move2, Score2, Best_move, Score, Maximize)  %%% and choose the better of the two moves (based on their respective utility values)
    .

output_value(Depth, Move, Score) :-
    Depth == 1,
    nl,
    write('Number of sticks '),
    write(Move),
    write(', score: '),
    write(Score), !
    .

output_value(_Depth, _Move, _Score) :-
    true
    .

better(_Depth, J1, M1, S1, _M2, S2, Move, Score, J1) :-    %%% if the player is maximizing
    S1 > S2,                           %%% then greater is better.
    Move = M1,
    Score = S1,
    !
    .

better(_Depth, J1, M1, S1, _M2, S2, Move, Score, J2) :-
    J1 \= J2,                     %%% if the player is minimizing,
    S1 < S2,                           %%% then lesser is better.
    Move = M1,
    Score = S1,
    !
    .

better(_Depth, _J1, M1, S1, M2, S2, Move, Score, _Maximize) :-
    S1 == S2,                          %%% if moves have equal utility,
    max_list([M1,M2],Move),
    Score=S1,
    !
    .

better(_Depth, _J1, _M1, _S1, M2, S2, Move, Score, _Maximize) :-        %%% otherwise, second move is better
    Move = M2,
    Score = S2,
    !
    .
% better2
%.......................................
% randomly selects two squares of the same utility value given a single probability
%

better2(_Depth, R, _J1, M1, S1, _M2, _S2, Move, Score) :-
    R < 6,
    Score = M1,
    Move = S1,
    !
    .

better2(_Depth, _R, _J1, _M1, _S1, M2, S2, Move, Score) :-
    Move = M2,
    Score = S2,
    !
    .

choisir_coup(minmax,    Plateau, Joueur, Coup) :-
    ia1(Plateau, Coup, Joueur).
choisir_coup(aleatoire, Plateau, Joueur, Coup) :-
    ia(Plateau, Coup, Joueur).

% Prédicat principal
% jouer(+Plateau, +IAJoueur, +IAAutre, +Joueur, -Win)
jouer(Plateau, IAJoueur, IAAutre, Joueur, Win) :-
     choisir_coup(IAJoueur, Plateau, Joueur, Coup),      % utilise l'IA du joueur courant
     move(Coup, Plateau, NouveauPlateau),
     changer(Joueur, NouveauJoueur),
     (   NouveauPlateau =:= 0
      ->  Win = NouveauJoueur          % Joueur a pris le dernier -> il perd
      ;   jouer(NouveauPlateau, IAAutre, IAJoueur, NouveauJoueur, Win)   % on échange les IA
     ).

% ancienne version : minmax contre minmax
jouer(Plateau, Joueur, Win) :-
    jouer(Plateau, minmax, minmax, Joueur, Win).


go:-retractall(plateau(_)), % permet de relancer go plusieurs fois
    assert(plateau(20)),
    affichePlateau.

stat(Compteur, Percentage, 0, Nbr_victoire,_) :-
    P is Nbr_victoire/Compteur,
    Percentage=P.

stat(Compteur, Pourcentage, Nbr_partie, Nbr_victoire,Plateau):-
    Nbr_partie > 0,
    N is Compteur+1,
    M is Nbr_partie-1,
    jouer(Plateau,j1, Win),
    ( Win=j1
    -> L is Nbr_victoire+1
    ; L = Nbr_victoire),
    stat(N, Pourcentage, M, L,Plateau).

decideQuiGagne(j1,j2,Gagnant,Plateau):-
    jouer(Plateau,j1,Win),
    ( Win=j1
    -> Gagnant=j1
    ; Gagnant=j2).

point(j1, 1).
point(j2, 0).

% une_partie(+Plateau, +IA1, +IA2, -Point) : IA1 joue j1, IA2 joue j2
une_partie(Plateau, IA1, IA2, Point) :-
    jouer(Plateau, IA1, IA2, j1, Gagnant),
    !,
    point(Gagnant, Point).

% minmax contre minmax
une_partie(Plateau, Point) :-
    une_partie(Plateau, minmax, minmax, Point).

% j1GagneCombiendeJeu(+Nbr_partie, +Plateau, +IA1, +IA2, -Nbr_victoire)
j1GagneCombiendeJeu(0, _, _, _, 0).
j1GagneCombiendeJeu(Nbr_partie, Plateau, IA1, IA2, Nbr_victoire) :-
    Nbr_partie > 0,
    M is Nbr_partie - 1,
    une_partie(Plateau, IA1, IA2, Point),
    j1GagneCombiendeJeu(M, Plateau, IA1, IA2, V),
    Nbr_victoire is V + Point.

% minmax contre minmax
j1GagneCombiendeJeu(Nbr_partie, Plateau, Nbr_victoire) :-
    j1GagneCombiendeJeu(Nbr_partie, Plateau, minmax, minmax, Nbr_victoire).

statMinMaxAleatoire(Nbr_partie, Plateau, Pourcentage) :-
    j1GagneCombiendeJeu(Nbr_partie, Plateau, minmax, aleatoire, V),
    Pourcentage is V / Nbr_partie.

statAleatoireAleatoire(Nbr_partie, Plateau, Pourcentage) :-
    j1GagneCombiendeJeu(Nbr_partie, Plateau, aleatoire, aleatoire, V),
    Pourcentage is V / Nbr_partie.

statMinmaxMinmax(Nbr_partie, Plateau, Pourcentage) :-
    j1GagneCombiendeJeu(Nbr_partie, Plateau, minmax, minmax, V),
    Pourcentage is V / Nbr_partie.


%=======================================================
% TESTS
%=======================================================

%test_move :-
    %move valide
    %move(1, 20, 19),
    %move(2, 20, 18),
    %move(3, 20, 17),

    %move invalide
    %\+move(4, 20, _),
    %\+move(0, 20, _),
    %\+move(2.5, 20, _),

    %dernier move
    %move(1, 1, 0),
    %move(2, 2, 0),
    %move(3, 3, 0),

    %move invalide car trop grand pour le plateau
    %\+move(3, 2, _),
    %\+move(3, 1, _),
    %\+move(3, 0, _),
    %\+move(2, 1, _),
    %\+move(2, 0, _),
    %\+move(1, 0, _),

    %move renvoie le mauvais résultat de plateau
    %\+move(1, 20, 18),
    %\+move(2, 20, 19),
    %\+move(3, 3, 6).


%test_coup_valide :-
    %move valide
    %coup_valide(1, 20),
    %coup_valide(2, 20),
    %coup_valide(3, 20),

    %move invalide
    %\+coup_valide(4, 20),
    %\+coup_valide(0, 20),
    %\+coup_valide(2.5, 20),

    %dernier move
    %coup_valide(1, 1),
    %coup_valide(2, 2),
    %coup_valide(3, 3),

    %move invalide car trop grand pour le plateau
    %\+coup_valide(3, 2),
    %\+coup_valide(3, 1),
    %\+coup_valide(3, 0),
    %\+coup_valide(2, 1),
    %\+coup_valide(2, 0),
    %\+coup_valide(1, 0).


%test_filtrer_coup_valide :-
    %liste vide
    %filtrer_coup_valide([], 5, L1), L1 == [],
    %tous les coups sont valides
    %filtrer_coup_valide([1,2,3], 5, L2), L2 == [1,2,3],
    %on enlève les coups trop grands
    %filtrer_coup_valide([1,2,3], 2, L3), L3 == [1,2],
    %filtrer_coup_valide([1,2,3], 1, L4), L4 == [1],
    %plus aucun coup possible
    %filtrer_coup_valide([1,2,3], 0, L5), L5 == [].


%test_moves :-
    %Tous les moves possibles
    %moves(L1, 20), L1 == [1,2,3],
    %Quand le plateau est réduit au plus grand move
    %moves(L2, 3), L2 == [1,2,3],
    % 1, 2 sont les seuls moves possibles
    %moves(L3, 2), L3 == [1,2],
    %1 est le seul move possible (boooouuuuuuuh)
    %moves(L4, 1), L4 == [1],
    %partie finie : aucun move
    %moves(L5, 0), L5 == [].


%test_changer :-
    %du joueur 1 au joueur 2
    %changer(j1, X), X == j2,
    %du joueur 2 au joueur 1
    %changer(j2, Y), Y == j1.


%test_go :-
    %go met le plateau à 20 dans la base
    %go,
    %plateau(N), N =:= 20.


%test_score :-
    %0 bâton : l'adversaire a pris le dernier, le joueur courant gagne
    %score(0, j1, j1, S1), S1 =:= 1,
    %score(0, j2, j1, S2), S2 =:= -1,
    %1 bâton : le joueur courant doit prendre le dernier, il perd
    %score(1, j1, j1, S3), S3 =:= -1,
    %score(1, j2, j1, S4), S4 =:= 1,
    %profondeur max atteinte : on ne sait pas
    %score(10, j1, j1, S5), S5 =:= 0.


%test_better :-
    %j1 maximise, scores égaux -> le plus grand coup
    %better(0, j1, 2, 0, 3, 0, M1, S1, j1), M1 == 3, S1 =:= 0,
    %j1 maximise, le premier coup est meilleur
    %better(0, j1, 2, 1, 3, 0, M2, S2, j1), M2 == 2, S2 =:= 1,
    %j1 maximise, le deuxième coup est meilleur
    %better(0, j1, 2, 0, 3, 1, M3, S3, j1), M3 == 3, S3 =:= 1,
    %j2 minimise (j1 maximise), le premier coup est plus petit -> meilleur pour j2
    %better(0, j2, 2, 0, 3, 1, M4, S4, j1), M4 == 2, S4 =:= 0,
    %j2 minimise, le deuxième coup est plus petit -> meilleur pour j2
    %better(0, j2, 2, 1, 3, 0, M5, S5, j1), M5 == 3, S5 =:= 0.


%test_best :-
    %3 bâtons : prendre 2 laisse 1 à j2 -> gagnant
    %best(1, 3, j1, [1,2,3], M1, S1, j1), M1 == 2, S1 =:= 1,
    %un seul coup dans la liste : prendre 3 = prendre le dernier -> perdant
    %best(1, 3, j1, [3], M2, S2, j1), M2 == 3, S2 =:= -1.


%test_minmax :-
    %3 est le coup gagnant pour j1
    %minmax(0, 8, j1, M1, S1, j1), M1 == 3, S1 =:= 1,
    %2 est le coup gagnant pour j1
    %minmax(0, 7, j1, M2, S2, j1), M2 == 2, S2 =:= 1,
    %1 est le coup gagnant pour j1
    %minmax(0, 6, j1, M3, S3, j1), M3 == 1, S3 =:= 1,
    %2 est le coup gagnant pour j1
    %minmax(0, 3, j1, M4, S4, j1), M4 == 2, S4 =:= 1,
    %j1 est condamné
    %minmax(0, 5, j1, _, S5, j1), S5 < 0,
    %partie finie : on évalue directement
    %minmax(0, 1, j1, _, S6, j1), S6 =:= -1,
    %minmax(0, 0, j1, _, S7, j1), S7 =:= 1.


%test_ia1 :-
    %ia1(8, C1, j1), C1 == 3,
    %ia1(7, C2, j1), C2 == 2,
    %ia1(3, C3, j1), C3 == 2.


%test_ia :-
    %le coup choisi est toujours valide
    %ia(20, C1, j1), member(C1, [1,2,3]),
    %ia(2, C2, j1),  member(C2, [1,2]),
    %un seul coup possible
    %ia(1, C3, j1),  C3 =:= 1.


%test_choisir_coup :-
    %choisir_coup(minmax, 3, j1, C1), C1 == 2,
    %choisir_coup(aleatoire, 2, j1, C2), member(C2, [1,2]).


%test_jouer :-
    %minmax contre minmax : résultat déterministe
    %jouer(3, minmax, minmax, j1, W1), W1 == j1,
    %jouer(5, minmax, minmax, j1, W2), W2 == j2,
    %jouer(20, minmax, minmax, j1, W3), W3 == j1,
    %j1 obligé de prendre le dernier
    %jouer(1, minmax, minmax, j1, W4), W4 == j2,
    %minmax contre aléatoire en position gagnante : j1 gagne
    %jouer(20, minmax, aleatoire, j1, W5), W5 == j1,
    %aléatoire : le gagnant est j1 ou j2
    %jouer(20, aleatoire, aleatoire, j1, W6), member(W6, [j1, j2]),
    %ancienne version jouer/3
    %jouer(3, j1, W7), W7 == j1.


%test_decideQuiGagne :-
    %decideQuiGagne(j1, j2, G1, 9),  G1 == j2.
    %decideQuiGagne(j1, j2, G2, 10), G2 == j1,
    %decideQuiGagne(j1, j2, G3, 3),  G3 == j1,
    %decideQuiGagne(j1, j2, G4, 1),  G4 == j2.


%test_point :-
    %point(j1, P1), P1 =:= 1,
    %point(j2, P2), P2 =:= 0.


%test_une_partie :-
    %minmax contre minmax
    %une_partie(3, P1), P1 =:= 1.
    %une_partie(8, P2), P2 =:= 1,
    %une_partie(1, P3), P3 =:= 0,
    %une_partie(5, P4), P4 =:= 0,
    %avec le choix des IA
    %une_partie(20, minmax, aleatoire, P5), P5 =:= 1,
    %une_partie(1, aleatoire, aleatoire, P6), P6 =:= 0,
    %une_partie(20, aleatoire, aleatoire, P7), member(P7, [0, 1]).


%test_j1GagneCombiendeJeu :-
    %0 partie -> 0 victoire
    %j1GagneCombiendeJeu(0, 20, V0), V0 =:= 0.
    %positions gagnantes pour j1
    %j1GagneCombiendeJeu(10, 2, V1), V1 =:= 10,
    %j1GagneCombiendeJeu(10, 3, V2), V2 =:= 10,
    %j1GagneCombiendeJeu(10, 4, V3), V3 =:= 10,
    %j1GagneCombiendeJeu(10, 7, V4), V4 =:= 10,
    %j1GagneCombiendeJeu(10, 20, V5), V5 =:= 10,
    %positions perdantes (4k+1)
    %j1GagneCombiendeJeu(10, 1, V6), V6 =:= 0,
    %j1GagneCombiendeJeu(10, 5, V7), V7 =:= 0,
    %j1GagneCombiendeJeu(10, 9, V8), V8 =:= 0,
    %j1GagneCombiendeJeu(10, 13, V9), V9 =:= 0,
    %le nombre de victoires suit le nombre de parties
    %j1GagneCombiendeJeu(3, 6, V10), V10 =:= 3,
    %avec le choix des IA
    %j1GagneCombiendeJeu(10, 20, minmax, aleatoire, V11), V11 =:= 10,
    %j1GagneCombiendeJeu(10, 1, aleatoire, aleatoire, V12), V12 =:= 0,
    %j1GagneCombiendeJeu(10, 20, aleatoire, aleatoire, V13), V13 >= 0, V13 =< 10.


%test_stat :-
    %stat(0, P1, 10, 0, 20), P1 =:= 1.
    %stat(0, P2, 10, 0, 13), P2 =:= 0.
    %stat(0, P3, 10, 0, 3),  P3 =:= 1.
    %stat(0, P4, 10, 0, 5),  P4 =:= 0.


%test_statMinmaxMinmax :-
    %statMinmaxMinmax(10, 20, P1), P1 =:= 1.
    %statMinmaxMinmax(10, 5, P2),  P2 =:= 0.


%test_statMinMaxAleatoire :-
    %position gagnante : j1 gagne toujours
    %statMinMaxAleatoire(20, 20, P1), P1 =:= 1.
    %position perdante : j1 ne gagne que si l'aléatoire se trompe
    %statMinMaxAleatoire(20, 5, P2), P2 >= 0, P2 =< 1.


%test_statAleatoireAleatoire :-
    %statAleatoireAleatoire(50, 20, P1), P1 >= 0, P1 =< 1.
    %j1 obligé de prendre le dernier
    %statAleatoireAleatoire(10, 1, P2), P2 =:= 0.



