:- dynamic plateau/1.
%%% permet l'assertion et le retrait de faits plateau/1

%CHAZARD Louan, ID HAMMOUCHE Reda, WANG Jiayi, DUMAN Gamze-Nur, VUILLET-PETITE Castille



% Pas d'argument, on va chercher le plateau en base. On pourrait le passer en argument. 

move(Move,Plateau,New_plateau) :-
    coup_valide(Move,Plateau), 
    New_plateau is Plateau-Move,
    !.

affichePlateau :-
    plateau(N),
 	foreach(between(1,N,_),write('|')).

afficheLigne([X|Plateau]) :-
    afficheCase(X),
    forall(member(Y,Plateau), (write(' | '), afficheCase(Y))),
    nl.

afficheCase(C) :- var(C), write('|'). 
afficheCase(C) :- nonvar(C), write(C).

changer(j1, j2).
changer(j2, j1).

ia(Plateau, Coup, _Joueur) :-
    findall(I, (nth0(I, Plateau, C), var(C)), Libres),  
    random_member(Coup, Libres).

ia1(Plateau, Coup, Joueur):-
    minmax(0, Plateau, Joueur, Best_move, Score, Joueur).

coup_valide(Coup,Plateau):-
    member(Coup,[1,2,3]),
    Plateau - Coup >= 0.

filtrer_coup_valide([],_,[]).
filtrer_coup_valide([C|Liste_move],Plateau,[C|Valide_coup]):-
    Plateau - C >=0,
    filtrer_coup_valide(Liste_move,Plateau,Valide_coup).
filtrer_coup_valide([C|Liste_candidat_move],Plateau,Valide_coup):-
     Plateau - C <0,
     filtrer_coup_valide(Liste_candidat_move,Plateau,Valide_coup).
    
moves(List_move, Plateau) :-
    filtrer_coup_valide([1,2,3],Plateau,List_move).

score(1,-1,Joueur).

score(0,1,Joueur).

score(Plateau,0,Joueur) :-
    Plateau > 1,
    !.
    
         
minmax(Depth, Plateau, Joueur, Best_move, Score, Maximize) :-
    Depth>7, %%% cuts the search tree at a depth of 6
    New_depth is Depth + 1,
    moves(Moves,Plateau),          %%% get the list of available moves
    !,
    best(New_depth,Plateau,Joueur,Moves,Best_move, Score, Maximize),  %%% recursively determine the best available move
    !
    .

minmax(_, Plateau, Joueur, _, Score, _) :-
    score(Plateau,Score,Joueur).
    
%.......................................
% best
%.......................................
% determines the best move in a given list of moves by recursively calling minimax
%

best(Depth,Plateau,J1,[Moves],Best_move, Score, Maximize) :-
    move(Plateau,Move,New_plateau),        %%% apply that move to the board,
    changer(J1,J2), 
    !,  
    minmax(Depth, New_plateau, J2, _Best_move, Score, Maximize),  %%% then recursively search for the utility value of that move.
    Best_move = Moves, !,
    output_value(Depth,Best_move,Score),
    !
    .

% if there is more than one move in the list...

best(Depth,Plateau,J1,[Moves|T],Best_move,Score, Maximize) :-
    move(Plateau,Move,New_plateau),             %%% apply the first move (in the list) to the board,
    changer(J1,J2), 
    !,
    minmax(Depth,New_plateau,J2,_Best_move,Score1, Maximize),      %%% recursively search for the utility value of that move,
    best(Depth,Plateau,J1,T,S2,Score2,Maximize),         %%% determine the best move of the remaining moves,
    output_value(Depth,S1,Score1),      
    better(Depth,J1,S1,Score1,S2,Score2,Best_move,Score, Maximize)  %%% and choose the better of the two moves (based on their respective utility values)
    .

output_value(Depth,Move,Score) :-
    Depth == 1,
    nl,
    write('Number of sticks '),
    write(Move),
    write(', score: '),
    write(Score), !
    .

output_value(Depth,Move,Score) :- 
    true
    .

better(Depth,J1,S1,U1,S2,U2,Move,Score,J1) :-    %%% if the player is maximizing
    U1 > U2,                           %%% then greater is better.
    Move = S1,
    Score = U1,
    !
    .

better(Depth,J1,S1,U1,S2,U2,Move,Score,J2) :-
    J1 \= J2,                     %%% if the player is minimizing,
    U1 < U2,                           %%% then lesser is better.
    Move = S1,
    Score = U1, 
    !
    .

better(Depth,J1,S1,U1,S2,U2,Move,Score,_) :-
    U1 == U2,                          %%% if moves have equal utility,
    max_list([S1,S2],Move),
    Score=U1,
    !
    .

better(Depth,J1,S1,U1,S2,U2,Move,Score,_) :-        %%% otherwise, second move is better
    Move = S2,
    Score = U2,
    !
    .
% better2
%.......................................
% randomly selects two squares of the same utility value given a single probability
%

better2(Depth,R,J1,S1,U1,S2,U2, Move, Score) :-
    R < 6,
    Score = S1,
    Move = U1, 
    !
    .

better2(Depth,R,J1,S1,U1,S2,U2, Move,Score) :-
    Move = S2,
    Score = U2,
    !
    .

% Prédicat principal
jouer(Joueur,Win) :-
    plateau(Plateau),
    affichePlateau,
    ia1(Plateau, Coup, Joueur),
    move(K, Plateau, NouveauPlateau),
    (   NouveauPlateau==0
    ->  affichePlateau, Win=Gagnant;   
       changer(Joueur, NouveauJoueur),
        jouer(NouveauJoueur,Win)
    
    ).

go:-retractall(plateau(_)), % permet de relancer go plusieurs fois          % tableau de 9 variables
    assert(plateau(20)),
    move(2),
    affichePlateau.


test_move :- 
    %move valide
    move(1,20,19),
    move(2,20,18),
    move(3,20,17),
    
    %move invalide
    \+move(4,20,_),
    \+move(0,20,_),
    \+move(2.5,20,_),

    %dernier move
    move(1,1,0),
    move(2,2,0),
    move(3,3,0), 

    %move invalide car trop grand pour le plateau
    \+move(3,2,_),
    \+move(3,1,_),
    \+move(3,0,_),
    \+move(2,1,_),
    \+move(2,0,_),
    \+move(1,0,_).

    %move renvoie le mauvais résultat de plateau
    \+move(1,20,18),
    \+move(2,20,19),
    \+move(3,3,6).


test_moves :-
    %Tous les moves possibles
    moves(L1,20), L1==[1,2,3],
    %Quand le plateau est réduit au plus grand move
    moves(L2,3), L2==[1,2,3],
    % 1, 2 sont les seuls moves possibles
    moves(L3,2), L3==[1,2],
    %1 est le seul move possible (boooouuuuuuuh)
    moves(L4,1), L4==[1].


test_coup_valide :-
    %move valide
    coup_valide(1,20),
    coup_valide(2,20),
    coup_valide(3,20),
    
    %move invalide
    \+coup_valide(4,20),
    \+coup_valide(0,20),
    \+coup_valide(2.5,20),

    %dernier move
    coup_valide(1,1),
    coup_valide(2,2),
    coup_valide(3,3), 

    %move invalide car trop grand pour le plateau
    \+coup_valide(3,2),
    \+coup_valide(3,1),
    \+coup_valide(3,0),
    \+coup_valide(2,1),
    \+coup_valide(2,0),
    \+coup_valide(1,0).


test_changer :-
    %du joueur 1 au joueur 2
    changer(j1,X), X=j2,
    
    %du joueur 2 au joueur 1 
    changer(j2,Y), Y=j1.
    
test_minmax :- 
    %3 est le coup gagnat pour J1
    minmax(0,8,J1,Best_Move,_,_),Best_Move=3,

    %2 est le coup gagnant pour J1
    minmax(0,7,J1,Best_Move,_,_),Best_Move=2,

    %1 est le coup gagnant pour J1
    minmax(0,6,J1,Best_Move,_,_),Best_Move=1,


    %J1 est comdamné
    minmax(0,5,_,_,S,_), S<0 .


test_better :-
    better(0,J1,2,0,3,0,3,0,J1).
    better(0,J1,2,1,3,0,2,1,J1).
    better(0,J1,2,0,3,1,3,1,J1).
    better(0,J1,2,0,3,1,3,1,_).
    better2(0,3,J1,3,1,2,0,3,1).
    better2(0,9,J1,3,1,2,0,2,0).





stat(Compteur,Percentage,0,Nbr_victoire) :-
    P is Nbr_victoire/Compteur,
    Percentage=P.

stat(Compteur,_,Nbr_partie,Nbr_victoire):-
    N is Compteur+1,
    M is Nbr_partie-1,
    jouer(j1,Win), 
    ( Win=j1 
    -> L is Nbr_victoire+1
    ; L = Nbr_victoire),
    stat(N,_,M,L).

compteVide([],0).
compteVide([_|T],N):-
    compteVide(T,N),
    N is N+1.
compteVide([H|T],N):-
    var(H),
    compteVide(T,N1),
    N is N1+1.


joue([],_,_,_).
joue(Plateau, Case, Joueur, NouveauPlateau):-
    coup_valide(Case,Plateau),
    move(Case,Plateau,NouveauPlateau),
    changer(Joueur,NouveauJoueur).
joue([H|T],Case,Joueur,NouveauPlateau):-
    var(H),
    joue(T,Case,Joueur,NouveauPlateau).

coupPossibles([],0).
coupsPossibles(Plateau,L):-
    compteVide(Plateau,N),
    ( N = 0
    ->L=[]
    ; coupsPossibles([H|Plateau],L)
    ).
coupsPossibles([H|T],L):-
    var(H),
    coupsPossibles(T,L1),
    L=[L1|L2].



    