% logic.pl
% Логика анализа расписания учебных занятий
% Загрузка: ?- [logic].

:- consult('schedule.pl').

% ========================================
% УРОВЕНЬ 1: Базовый анализ
% ========================================

% занятие_группы/2
% ?- занятие_группы(b23_504, Info).
занятие_группы(Group, Subject-Type-Teacher-Day-Slot-Room) :-
    lesson(Group, Subject, Type, Teacher, Day, Slot, Room).

% когда_предмет/4
% ?- когда_предмет(b23_504, neural_networks, Day, Slot).
когда_предмет(Group, Subject, Day, Slot) :-
    lesson(Group, Subject, _Type, _Teacher, Day, Slot, _Room).

% свободна_аудитория/3
% ?- свободна_аудитория(k_923, 2, 3).
свободна_аудитория(Room, Day, Slot) :-
    room(Room, _, _),
    \+ lesson(_, _, _, _, Day, Slot, Room).

% все_свободные_аудитории/3
% ?- все_свободные_аудитории(3, 2, Rooms).
все_свободные_аудитории(Day, Slot, Rooms) :-
    findall(R, свободна_аудитория(R, Day, Slot), Rooms).

% занятия_преподавателя/2
% ?- занятия_преподавателя(rybina, Info).
занятия_преподавателя(Teacher, Group-Subject-Day-Slot) :-
    lesson(Group, Subject, _Type, Teacher, Day, Slot, _Room).

% свободные_дни_преподавателя/2
% ?- свободные_дни_преподавателя(trofimov, FreeDays).
свободные_дни_преподавателя(Teacher, FreeDays) :-
    findall(D,
        (member(D, [1,2,3,4,5,6]),
         \+ lesson(_, _, _, Teacher, D, _, _)),
        FreeDays).

% нагрузка_группы/2
% ?- нагрузка_группы(b23_504, N).
нагрузка_группы(Group, Count) :-
    findall(D-S, lesson(Group, _, _, _, D, S, _), All),
    list_to_set(All, Unique),
    length(Unique, Count).

% нагрузка_преподавателя/2
% ?- нагрузка_преподавателя(rybina, N).
нагрузка_преподавателя(Teacher, Count) :-
    findall(D-S, lesson(_, _, _, Teacher, D, S, _), All),
    list_to_set(All, Unique),
    length(Unique, Count).

% окна_в_расписании/2
% ?- окна_в_расписании(b23_504, W).
окна_в_расписании(Group, TotalWindows) :-
    findall(D-S, lesson(Group, _, _, _, D, S, _), Pairs0),
    list_to_set(Pairs0, Pairs),
    msort(Pairs, Sorted),
    подсчёт_окон(Sorted, TotalWindows).

подсчёт_окон([], 0).
подсчёт_окон([_], 0).
подсчёт_окон([D-S1, D-S2 | Rest], Windows) :-
    !,
    Gap is S2 - S1 - 1,
    подсчёт_окон([D-S2 | Rest], W1),
    Windows is W1 + Gap.
подсчёт_окон([D1-_, D2-S2 | Rest], Windows) :-
    D1 \= D2,
    !,
    подсчёт_окон([D2-S2 | Rest], Windows).

% ========================================
% УРОВЕНЬ 2: Проверка конфликтов
%
% ПРАВИЛА:
%   - Группа НЕ МОЖЕТ быть в двух разных аудиториях в один слот
%   - Преподаватель НЕ МОЖЕТ вести в двух разных аудиториях в один слот
%   - Поточное занятие (один преп, одна аудитория, несколько групп) = OK
%     независимо от типа (lecture / seminar / lab)
% ========================================

% нет_конфликтов_групп/0
% Группа не может быть в двух РАЗНЫХ аудиториях в один слот.
% ?- нет_конфликтов_групп.
нет_конфликтов_групп :-
    findall(G-D-S-R1-R2,
        (lesson(G, _, _, _, D, S, R1),
         lesson(G, _, _, _, D, S, R2),
         R1 @< R2),
        Conflicts),
    (Conflicts = []
    ->  write('OK: конфликтов групп нет'), nl
    ;   write('КОНФЛИКТЫ ГРУПП:'), nl,
        forall(member(G-D-S-R1-R2, Conflicts),
               format('  Группа ~w в день ~w слот ~w: аудитории ~w и ~w~n',
                      [G, D, S, R1, R2]))
    ).

% нет_конфликтов_преподавателей/0
% Преподаватель не может вести в двух разных аудиториях в один слот.
% Несколько групп с одним преподавателем в одной аудитории = OK.
% ?- нет_конфликтов_преподавателей.
нет_конфликтов_преподавателей :-
    findall(T-D-S-G1-G2-R1-R2,
        (lesson(G1, _, _, T, D, S, R1),
         lesson(G2, _, _, T, D, S, R2),
         G1 @< G2,
         R1 \= R2),
        Conflicts),
    (Conflicts = []
    ->  write('OK: конфликтов преподавателей нет'), nl
    ;   write('КОНФЛИКТЫ ПРЕПОДАВАТЕЛЕЙ:'), nl,
        forall(member(T-D-S-G1-G2-R1-R2, Conflicts),
               format('  ~w день ~w слот ~w: ~w (~w) и ~w (~w)~n',
                      [T, D, S, G1, R1, G2, R2]))
    ).

% нет_конфликтов_аудиторий/0
% Конфликт = два РАЗНЫХ преподавателя в одной аудитории в один слот.
% Поточное занятие (разные группы, один преп, одна аудитория) = OK.
% ?- нет_конфликтов_аудиторий.
нет_конфликтов_аудиторий :-
    findall(R-D-S-T1-G1-T2-G2,
        (lesson(G1, _, _, T1, D, S, R),
         lesson(G2, _, _, T2, D, S, R),
         G1 @< G2,
         T1 \= T2),
        Conflicts),
    (Conflicts = []
    ->  write('OK: конфликтов аудиторий нет'), nl
    ;   write('КОНФЛИКТЫ АУДИТОРИЙ (разные преподаватели в одной аудитории):'), nl,
        forall(member(R-D-S-T1-G1-T2-G2, Conflicts),
               format('  ~w день ~w слот ~w: ~w (~w) и ~w (~w)~n',
                      [R, D, S, T1, G1, T2, G2]))
    ).

% проверка_всех_конфликтов/0
% ?- проверка_всех_конфликтов.
проверка_всех_конфликтов :-
    write('=== Проверка корректности расписания ==='), nl,
    (нет_конфликтов_групп         -> true ; true),
    (нет_конфликтов_преподавателей -> true ; true),
    (нет_конфликтов_аудиторий      -> true ; true),
    write('=== Проверка завершена ==='), nl.

% ========================================
% УРОВЕНЬ 2: Оптимизационные запросы
% ========================================

% день_с_минимумом_пар/2
% ?- день_с_минимумом_пар(b23_504, Day).
день_с_минимумом_пар(Group, BestDay) :-
    findall(D, lesson(Group, _, _, _, D, _, _), AllDays),
    list_to_set(AllDays, Days),
    Days \= [],
    maplist(
        [D, Count-D]>>(
            findall(S, lesson(Group, _, _, _, D, S, _), Slots),
            list_to_set(Slots, Unique),
            length(Unique, Count)
        ),
        Days,
        Pairs
    ),
    msort(Pairs, [_-BestDay | _]).

% список_перегруженных/2
% ?- список_перегруженных(10, List).
список_перегруженных(Threshold, List) :-
    findall(T-C,
        (teacher(T),
         нагрузка_преподавателя(T, C),
         C > Threshold),
        List).

% перегруженные_преподаватели/2
% ?- перегруженные_преподаватели(10, Who).
перегруженные_преподаватели(Threshold, Teacher-Count) :-
    teacher(Teacher),
    нагрузка_преподавателя(Teacher, Count),
    Count > Threshold.

% можно_переставить/2
% Пары группы, которые можно поменять местами без конфликтов
% ?- можно_переставить(b23_504, Swap).
можно_переставить(Group, swap(Sub1-D1-S1, Sub2-D2-S2)) :-
    lesson(Group, Sub1, _Tp1, Teach1, D1, S1, Room1),
    lesson(Group, Sub2, _Tp2, Teach2, D2, S2, Room2),
    Sub1 @< Sub2,
    D1-S1 \= D2-S2,
    Room1 \= Room2,
    \+ (lesson(_, _, _, _, D2, S2, Room1),
        \+ lesson(Group, Sub1, _, _, D2, S2, Room1)),
    \+ (lesson(_, _, _, _, D1, S1, Room2),
        \+ lesson(Group, Sub2, _, _, D1, S1, Room2)),
    \+ (lesson(_, _, _, Teach1, D2, S2, _),
        \+ lesson(Group, Sub1, _, Teach1, D2, S2, _)),
    \+ (lesson(_, _, _, Teach2, D1, S1, _),
        \+ lesson(Group, Sub2, _, Teach2, D1, S1, _)).

% ========================================
% ДОПОЛНИТЕЛЬНО: красивый вывод
% ========================================

% статистика_группы/1
% ?- статистика_группы(b23_504).
статистика_группы(Group) :-
    нагрузка_группы(Group, Pairs),
    окна_в_расписании(Group, Windows),
    format('Группа ~w: ~w пар/неделю, ~w окон~n', [Group, Pairs, Windows]).

% полная_статистика/0
% ?- полная_статистика.
полная_статистика :-
    write('=== Статистика по группам ==='), nl,
    forall(group(G), статистика_группы(G)).

% расписание_группы_по_дням/1
% ?- расписание_группы_по_дням(b23_504).
расписание_группы_по_дням(Group) :-
    format('=== Расписание группы ~w ===~n', [Group]),
    forall(
        member(D, [1,2,3,4,5,6]),
        (   findall(S-Sub-Type-Teach-Room,
                    lesson(Group, Sub, Type, Teach, D, S, Room),
                    Lessons),
            Lessons \= []
        ->  day_name(D, DayName),
            format('~w:~n', [DayName]),
            msort(Lessons, Sorted),
            forall(
                member(S-Sub-Type-Teach-Room, Sorted),
                (slot_time(S, Start, End),
                 format('  ~w-~w (~w) ~w [~w] - ~w, ауд. ~w~n',
                        [Start, End, S, Sub, Type, Teach, Room]))
            )
        ;   true
        )
    ).
