% generator.pl
% Генерация расписания с использованием CLP(FD)
% Уровень 3 — экспертный
%
% Использование:
%   ?- print_generated_schedule.
%   ?- export_schedule_html('generated.html').

:- use_module(library(clpfd)).
:- consult('schedule.pl').

% ----------------------------------------
% Параметры сетки
% ----------------------------------------
days_count(5).
slots_per_day(6).
total_slots(N) :- days_count(D), slots_per_day(P), N is D * P.

slot_to_day_pair(Slot, Day, Pair) :-
    slots_per_day(P),
    Day  is (Slot - 1) // P + 1,
    Pair is (Slot - 1) mod P + 1.

% ----------------------------------------
% Мини-задачи для генератора
% ----------------------------------------
mini_task(g1, math,    t1).
mini_task(g1, physics, t2).
mini_task(g1, cs,      t3).
mini_task(g2, math,    t1).
mini_task(g2, history, t4).
mini_task(g2, cs,      t3).
mini_task(g3, physics, t2).
mini_task(g3, history, t4).
mini_task(g3, english, t5).

mini_room(r1).
mini_room(r2).
mini_room(r3).

% ----------------------------------------
% Основная процедура генерации
% ----------------------------------------
generate_schedule(Tasks, Slots, RoomIdxs) :-
    % 1. Собрать задачи
    findall(task(G,S,T), mini_task(G,S,T), Tasks),
    length(Tasks, N),
    findall(R, mini_room(R), Rooms),
    length(Rooms, NumRooms),
    total_slots(Total),

    % 2. Создать переменные CLP(FD)
    length(Slots,    N),
    length(RoomIdxs, N),
    Slots    ins 1..Total,
    RoomIdxs ins 1..NumRooms,

    % 3. Ограничение: одна группа — один слот
    findall(G, mini_task(G,_,_), AllG0),
    list_to_set(AllG0, Groups),
    forall(
        member(Gr, Groups),
        (   findall(Sl,
                (nth1(I, Tasks, task(Gr,_,_)), nth1(I, Slots, Sl)),
                GSlots),
            all_different(GSlots)
        )
    ),

    % 4. Ограничение: один преподаватель — один слот
    findall(T, mini_task(_,_,T), AllT0),
    list_to_set(AllT0, Teachers),
    forall(
        member(Tr, Teachers),
        (   findall(Sl,
                (nth1(I, Tasks, task(_,_,Tr)), nth1(I, Slots, Sl)),
                TSlots),
            all_different(TSlots)
        )
    ),

    % 5. Ограничение: аудитория в слот — только одна группа
    % Кодируем пару (Slot, Room) как уникальное число: Slot*(NumRooms+1)+Room
    NumRoomsP1 is NumRooms + 1,
    encode_pairs(Slots, RoomIdxs, NumRoomsP1, Encoded),
    all_different(Encoded),

    % 6. Решение
    append(Slots, RoomIdxs, AllVars),
    labeling([ff, bisect], AllVars).

% encode_pairs/4: кодирует списки слотов и аудиторий в уникальные числа
encode_pairs([], [], _, []).
encode_pairs([S|Ss], [R|Rs], M, [E|Es]) :-
    E #= S * M + R,
    encode_pairs(Ss, Rs, M, Es).

% ----------------------------------------
% Вывод сгенерированного расписания
% ----------------------------------------
print_generated_schedule :-
    write('=== Сгенерированное расписание (CLP) ==='), nl,
    (   generate_schedule(Tasks, Slots, RoomIdxs)
    ->  findall(R, mini_room(R), Rooms),
        print_schedule_rows(Tasks, Slots, RoomIdxs, Rooms),
        write('=== Готово ==='), nl
    ;   write('Решение не найдено'), nl
    ).

print_schedule_rows([], [], [], _).
print_schedule_rows([Task|Ts], [Slot|Ss], [RIdx|Rs], Rooms) :-
    Task = task(G, Subj, Teacher),
    nth1(RIdx, Rooms, RoomName),
    slot_to_day_pair(Slot, Day, Pair),
    day_name(Day, DayName),
    format('Группа ~w | ~w | Преп: ~w | ~w пара ~w | Ауд: ~w~n',
           [G, Subj, Teacher, DayName, Pair, RoomName]),
    print_schedule_rows(Ts, Ss, Rs, Rooms).

% ----------------------------------------
% Экспорт в HTML
% ----------------------------------------
export_schedule_html(Filename) :-
    (   generate_schedule(Tasks, Slots, RoomIdxs)
    ->  findall(R, mini_room(R), Rooms),
        setup_call_cleanup(
            open(Filename, write, Stream),
            write_generated_html(Stream, Tasks, Slots, RoomIdxs, Rooms),
            close(Stream)
        ),
        format('HTML сохранён: ~w~n', [Filename])
    ;   write('Генерация не удалась'), nl
    ).

write_generated_html(Stream, Tasks, Slots, RoomIdxs, Rooms) :-
    write(Stream, '<!DOCTYPE html>\n<html lang="ru">\n<head>\n'),
    write(Stream, '<meta charset="UTF-8"><title>Сгенерированное расписание</title>\n'),
    write(Stream, '<style>body{font-family:Arial,sans-serif;margin:20px}'),
    write(Stream, 'table{border-collapse:collapse;width:100%}'),
    write(Stream, 'th,td{border:1px solid #ccc;padding:6px 10px;text-align:center}'),
    write(Stream, 'th{background:#4a6fa5;color:#fff}'),
    write(Stream, 'tr:nth-child(even){background:#f2f2f2}</style>\n</head>\n<body>\n'),
    write(Stream, '<h2>Сгенерированное расписание (CLP(FD))</h2>\n'),
    write(Stream, '<table>\n<tr><th>Группа</th><th>Предмет</th><th>Преподаватель</th>'),
    write(Stream, '<th>День</th><th>Пара</th><th>Аудитория</th></tr>\n'),
    write_html_rows(Stream, Tasks, Slots, RoomIdxs, Rooms),
    write(Stream, '</table>\n</body>\n</html>\n').

write_html_rows(_, [], [], [], _).
write_html_rows(Stream, [Task|Ts], [Slot|Ss], [RIdx|Rs], Rooms) :-
    Task = task(G, Subj, Teacher),
    nth1(RIdx, Rooms, RoomName),
    slot_to_day_pair(Slot, Day, Pair),
    day_name(Day, DayName),
    format(Stream,
        '<tr><td>~w</td><td>~w</td><td>~w</td><td>~w</td><td>~w</td><td>~w</td></tr>\n',
        [G, Subj, Teacher, DayName, Pair, RoomName]),
    write_html_rows(Stream, Ts, Ss, Rs, Rooms).
