% export_html.pl
% Экспорт реального расписания в HTML и CSV
% Загрузка: ?- consult('export_html.pl').
%
% Использование:
%   ?- export_full_schedule_html('full_schedule.html').
%   ?- export_group_html(b23_504, 'b23_504.html').
%   ?- export_csv('schedule.csv').

:- consult('schedule.pl').
:- consult('logic.pl').

day_abbr(1, 'Пн').
day_abbr(2, 'Вт').
day_abbr(3, 'Ср').
day_abbr(4, 'Чт').
day_abbr(5, 'Пт').
day_abbr(6, 'Сб').

type_label(lecture, 'Лекция').
type_label(seminar, 'Семинар').
type_label(lab,     'Лаб').

% ----------------------------------------
% Полный HTML (все группы)
% ----------------------------------------
export_full_schedule_html(Filename) :-
    setup_call_cleanup(
        open(Filename, write, Stream),
        write_full_html(Stream),
        close(Stream)
    ),
    format('HTML сохранён: ~w~n', [Filename]).

write_full_html(Stream) :-
    write_html_header(Stream, 'Расписание учебных занятий'),
    write(Stream, '<h1>Расписание учебных занятий потока Б23</h1>\n'),
    forall(
        group(G),
        (   format(Stream, '<h2>Группа ~w</h2>\n', [G]),
            write_group_table(Stream, G)
        )
    ),
    write_stats_section(Stream),
    write_html_footer(Stream).

% ----------------------------------------
% HTML одной группы
% ----------------------------------------
export_group_html(Group, Filename) :-
    setup_call_cleanup(
        open(Filename, write, Stream),
        (   format(atom(Title), 'Расписание группы ~w', [Group]),
            write_html_header(Stream, Title),
            format(Stream, '<h1>Расписание группы ~w</h1>\n', [Group]),
            write_group_table(Stream, Group),
            write_html_footer(Stream)
        ),
        close(Stream)
    ),
    format('HTML группы ~w сохранён: ~w~n', [Group, Filename]).

% ----------------------------------------
% Таблица одной группы (слоты × дни)
% ----------------------------------------
write_group_table(Stream, Group) :-
    write(Stream, '<table>\n<thead><tr><th>Слот / Время</th>'),
    forall(
        member(D, [1,2,3,4,5,6]),
        (day_abbr(D, DA), format(Stream, '<th>~w</th>', [DA]))
    ),
    write(Stream, '</tr></thead>\n<tbody>\n'),
    forall(
        member(Slot, [1,2,3,4,5,6,7]),
        (   slot_time(Slot, Start, End),
            format(Stream,
                '<tr><td class="time"><b>~w</b><br>~w&ndash;~w</td>',
                [Slot, Start, End]),
            forall(
                member(Day, [1,2,3,4,5,6]),
                write_cell(Stream, Group, Day, Slot)
            ),
            write(Stream, '</tr>\n')
        )
    ),
    write(Stream, '</tbody>\n</table>\n').

write_cell(Stream, Group, Day, Slot) :-
    (   lesson(Group, Subject, Type, Teacher, Day, Slot, Room)
    ->  type_label(Type, TypeLabel),
        format(Stream,
            '<td class="~w"><b>~w</b><br><span class="tp">~w</span><br>~w<br><span class="room">~w</span></td>',
            [Type, Subject, TypeLabel, Teacher, Room])
    ;   write(Stream, '<td class="empty"></td>')
    ).

% ----------------------------------------
% Секция статистики
% ----------------------------------------
write_stats_section(Stream) :-
    write(Stream, '<h2>Статистика</h2>\n'),
    write(Stream, '<table>\n<thead><tr><th>Группа</th><th>Пар/неделю</th><th>Окон</th></tr></thead>\n<tbody>\n'),
    forall(
        group(G),
        (   нагрузка_группы(G, P),
            окна_в_расписании(G, W),
            format(Stream, '<tr><td>~w</td><td>~w</td><td>~w</td></tr>\n', [G, P, W])
        )
    ),
    write(Stream, '</tbody></table>\n'),
    write(Stream, '<h2>Нагрузка преподавателей</h2>\n'),
    write(Stream, '<table>\n<thead><tr><th>Преподаватель</th><th>Пар/неделю</th></tr></thead>\n<tbody>\n'),
    forall(
        teacher(T),
        (   нагрузка_преподавателя(T, N),
            N > 0,
            format(Stream, '<tr><td>~w</td><td>~w</td></tr>\n', [T, N])
        )
    ),
    write(Stream, '</tbody></table>\n').

% ----------------------------------------
% HTML шаблон
% ----------------------------------------
write_html_header(Stream, Title) :-
    format(Stream,
'<!DOCTYPE html>
<html lang="ru">
<head>
  <meta charset="UTF-8">
  <title>~w</title>
  <style>
    body{font-family:Arial,sans-serif;margin:20px;background:#f5f5f5}
    h1,h2{color:#2c3e50}
    table{border-collapse:collapse;width:100%;margin-bottom:30px;background:#fff;box-shadow:0 1px 4px rgba(0,0,0,.1)}
    th,td{border:1px solid #ccc;padding:5px 7px;text-align:center;vertical-align:top;font-size:12px}
    thead th{background:#2c3e50;color:#fff;font-size:13px}
    .time{background:#ecf0f1;font-size:11px;min-width:80px}
    .lecture{background:#d5e8d4}
    .seminar{background:#dae8fc}
    .lab{background:#fff2cc}
    .empty{background:#fafafa}
    .tp{font-size:10px;color:#666;font-style:italic}
    .room{font-size:10px;color:#999}
  </style>
</head>
<body>
', [Title]).

write_html_footer(Stream) :-
    write(Stream, '</body>\n</html>\n').

% ----------------------------------------
% Экспорт в CSV
% ----------------------------------------
export_csv(Filename) :-
    setup_call_cleanup(
        open(Filename, write, Stream),
        write_csv(Stream),
        close(Stream)
    ),
    format('CSV сохранён: ~w~n', [Filename]).

write_csv(Stream) :-
    write(Stream, 'Группа,Предмет,Тип,Преподаватель,День,Слот,Начало,Конец,Аудитория\n'),
    forall(
        lesson(G, Subj, Type, Teacher, Day, Slot, Room),
        (   day_name(Day, DayName),
            slot_time(Slot, Start, End),
            format(Stream, '~w,~w,~w,~w,~w,~w,~w,~w,~w\n',
                   [G, Subj, Type, Teacher, DayName, Slot, Start, End, Room])
        )
    ).
