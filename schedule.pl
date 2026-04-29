% schedule.pl
% База знаний расписания учебных занятий
% Формат lesson:
% lesson(Group, Subject, Type, Teacher, Day, Slot, Room)
% Day: 1-Пн, 2-Вт, 3-Ср, 4-Чт, 5-Пт, 6-Сб
% Slot: 1..7
% Type: lecture | seminar | lab

% slot_time(Slot, StartTime, EndTime)
slot_time(1, '08:30', '10:05').
slot_time(2, '10:15', '11:50').
slot_time(3, '12:45', '14:20').
slot_time(4, '14:30', '16:05').
slot_time(5, '16:15', '17:50').
slot_time(6, '17:55', '18:40').
slot_time(7, '18:45', '20:20').

% day_name(Day, Name)
day_name(1, 'Понедельник').
day_name(2, 'Вторник').
day_name(3, 'Среда').
day_name(4, 'Четверг').
day_name(5, 'Пятница').
day_name(6, 'Суббота').

% ------------------ ГРУППЫ ------------------
group(b23_504).
group(b23_514).
group(b23_524).
group(b23_534).
group(b23_554).

% ------------------ ПРЕДМЕТЫ ------------------
subject(research_cybernetic).        % Учебно-исследовательская работа (кибернетика)
subject(research_intelligent).       % Учебно-исследовательская работа (интеллект.)
subject(neural_networks).            % Введение в теорию нейронных сетей
subject(life_safety).                % Безопасность жизнедеятельности
subject(automated_it).               % Основы автоматизированных информационных технологий
subject(military_training).          % Основы военной подготовки
subject(dialog_systems).             % Интеллектуальные диалоговые системы
subject(academic_communication).     % Основы коммуникации в академической среде
subject(semantic_technologies).      % Семантические технологии в ИС
subject(audiovisual_processing).     % Обработка аудиовизуальной информации
subject(physical_education).         % Физкультура
subject(foreign_language_comm).      % Основы профессиональной коммуникации на иностр. языке
subject(leadership_psychology).      % Психология лидерства

% ------------------ ПРЕПОДАВАТЕЛИ ------------------
teacher(mirkasimov).
teacher(rybina).
teacher(trofimov).
teacher(pashutin).
teacher(samusev).
teacher(kosterev).
teacher(dedushkina).
teacher(kuranaev).
teacher(trebushuk).
teacher(stroilova).
teacher(martynovich).
teacher(bandurist).
teacher(kusmaul).
teacher(demidov).
teacher(esaulov).
teacher(tikhomirov).
teacher(zaitsev).
teacher(petrovskaya).
teacher(sadofyev).
teacher(bukvalen).

% ------------------ АУДИТОРИИ ------------------
% Формат: room(Name, Capacity, Equipment)
room(kafedra_22, 40, []).
room(kafedra_52, 40, []).
room(kafedra_15_3, 30, []).
room(g_402, 150, [projector]).
room(k_310, 30, []).
room(k_207, 30, []).
room(k_923, 30, []).
room(k_315, 30, []).
room(k_914, 30, []).
room(k_210, 30, []).
room(b_100, 100, [projector]).
room(b_221, 50, [projector]).
room(a_212, 30, []).
room(a_210, 30, []).
room(a_301, 30, []).
room(a_306, 30, []).
room(e_220, 30, []).

% ------------------ РАСПИСАНИЕ ------------------
% Все занятия по группам
% Формат: lesson(Group, Subject, Type, Teacher, Day, Slot, Room)

% ----- Б23-504 -----
% Понедельник
lesson(b23_504, research_cybernetic, seminar, mirkasimov, 1, 2, kafedra_22).
lesson(b23_504, research_intelligent, seminar, rybina, 1, 3, kafedra_22).
lesson(b23_504, neural_networks, lecture, trofimov, 1, 4, g_402).
lesson(b23_504, neural_networks, seminar, trofimov, 1, 5, k_310).
lesson(b23_504, neural_networks, seminar, trofimov, 1, 6, k_310).
lesson(b23_504, leadership_psychology, seminar, pashutin, 1, 7, k_207).

% Вторник
lesson(b23_504, research_cybernetic, seminar, mirkasimov, 2, 2, kafedra_22).
lesson(b23_504, automated_it, lab, samusev, 2, 3, k_923).
lesson(b23_504, life_safety, lecture, kosterev, 2, 4, b_100).
lesson(b23_504, foreign_language_comm, seminar, dedushkina, 2, 5, a_212).

% Среда
lesson(b23_504, military_training, seminar, bandurist, 3, 2, kafedra_52).
lesson(b23_504, dialog_systems, lecture, rybina, 3, 3, k_914).
lesson(b23_504, life_safety, seminar, kosterev, 3, 4, e_220).
lesson(b23_504, life_safety, lecture, kosterev, 3, 5, b_100).

% Четверг
lesson(b23_504, research_cybernetic, seminar, mirkasimov, 4, 2, kafedra_22).
lesson(b23_504, physical_education, lecture, esaulov, 4, 3, kafedra_15_3).
lesson(b23_504, academic_communication, lecture, kusmaul, 4, 4, b_221).
lesson(b23_504, dialog_systems, lecture, rybina, 4, 5, k_914).

% Суббота
lesson(b23_504, audiovisual_processing, seminar, demidov, 6, 1, k_923).
lesson(b23_504, audiovisual_processing, lab, demidov, 6, 2, k_923).
lesson(b23_504, audiovisual_processing, lecture, demidov, 6, 3, k_210).

% ----- Б23-514 -----
% Понедельник
lesson(b23_514, research_intelligent, seminar, rybina, 1, 3, kafedra_22).
lesson(b23_514, neural_networks, lecture, trofimov, 1, 4, g_402).
lesson(b23_514, physical_education, lecture, esaulov, 1, 5, kafedra_15_3).
lesson(b23_514, neural_networks, seminar, trofimov, 1, 6, k_310).
lesson(b23_514, neural_networks, lab, trofimov, 1, 7, k_310).

% Вторник
lesson(b23_514, research_intelligent, seminar, rybina, 2, 1, kafedra_22).
lesson(b23_514, research_cybernetic, seminar, petrovskaya, 2, 2, k_207).
lesson(b23_514, physical_education, lecture, esaulov, 2, 3, kafedra_15_3).
lesson(b23_514, life_safety, lecture, kosterev, 2, 4, b_100).
lesson(b23_514, foreign_language_comm, seminar, kuranaev, 2, 5, a_306).

% Среда
lesson(b23_514, automated_it, lab, samusev, 3, 2, k_315).
lesson(b23_514, dialog_systems, lecture, rybina, 3, 3, k_914).
lesson(b23_514, life_safety, seminar, kosterev, 3, 4, e_220).
lesson(b23_514, life_safety, lecture, kosterev, 3, 5, b_100).

% Четверг
lesson(b23_514, military_training, seminar, bandurist, 4, 2, kafedra_52).
lesson(b23_514, semantic_technologies, lab, zaitsev, 4, 3, k_315).
lesson(b23_514, academic_communication, lecture, kusmaul, 4, 4, b_221).
lesson(b23_514, dialog_systems, lecture, rybina, 4, 5, k_914).
lesson(b23_514, leadership_psychology, seminar, pashutin, 4, 6, k_207).

% Суббота
lesson(b23_514, audiovisual_processing, seminar, demidov, 6, 1, k_923).
lesson(b23_514, audiovisual_processing, lab, demidov, 6, 2, k_923).
lesson(b23_514, audiovisual_processing, lecture, demidov, 6, 3, k_210).

% ----- Б23-524 -----
% Понедельник
lesson(b23_524, research_intelligent, seminar, rybina, 1, 3, kafedra_22).
lesson(b23_524, neural_networks, lecture, trofimov, 1, 4, g_402).
lesson(b23_524, physical_education, lecture, esaulov, 1, 5, kafedra_15_3).
lesson(b23_524, neural_networks, seminar, trofimov, 1, 6, k_310).
lesson(b23_524, neural_networks, lab, trofimov, 1, 7, k_310).

% Вторник
lesson(b23_524, research_intelligent, seminar, rybina, 2, 1, kafedra_22).
lesson(b23_524, automated_it, lab, tikhomirov, 2, 2, k_315).
lesson(b23_524, life_safety, lecture, kosterev, 2, 4, b_100).
lesson(b23_524, foreign_language_comm, seminar, trebushuk, 2, 5, a_210).

% Среда
lesson(b23_524, military_training, seminar, bandurist, 3, 1, kafedra_52).
lesson(b23_524, research_cybernetic, seminar, mirkasimov, 3, 2, kafedra_22).
lesson(b23_524, dialog_systems, lecture, rybina, 3, 3, k_914).
lesson(b23_524, physical_education, lecture, esaulov, 3, 4, kafedra_15_3).
lesson(b23_524, life_safety, lecture, kosterev, 3, 5, b_100).

% Четверг
lesson(b23_524, life_safety, seminar, sadofyev, 4, 2, e_220).
lesson(b23_524, automated_it, lab, samusev, 4, 3, k_923).
lesson(b23_524, academic_communication, lecture, kusmaul, 4, 4, b_221).
lesson(b23_524, dialog_systems, lecture, rybina, 4, 5, k_914).
lesson(b23_524, leadership_psychology, seminar, pashutin, 4, 6, k_207).

% Суббота
lesson(b23_524, research_cybernetic, seminar, bukvalen, 6, 1, kafedra_22).
lesson(b23_524, audiovisual_processing, lab, demidov, 6, 2, k_923).
lesson(b23_524, audiovisual_processing, lecture, demidov, 6, 3, k_210).
lesson(b23_524, audiovisual_processing, seminar, demidov, 6, 4, k_923).

% ----- Б23-534 -----
% Понедельник
lesson(b23_534, neural_networks, lecture, trofimov, 1, 4, g_402).
lesson(b23_534, automated_it, lab, samusev, 1, 5, k_923).
lesson(b23_534, neural_networks, seminar, trofimov, 1, 6, k_310).
lesson(b23_534, neural_networks, lab, trofimov, 1, 7, k_310).

% Вторник
lesson(b23_534, physical_education, lecture, esaulov, 2, 3, kafedra_15_3).
lesson(b23_534, life_safety, lecture, kosterev, 2, 4, b_100).
lesson(b23_534, foreign_language_comm, seminar, stroilova, 2, 5, a_301).

% Среда
lesson(b23_534, military_training, seminar, bandurist, 3, 1, kafedra_52).
lesson(b23_534, research_cybernetic, seminar, bukvalen, 3, 2, k_310).
lesson(b23_534, dialog_systems, lecture, rybina, 3, 3, k_914).
lesson(b23_534, life_safety, seminar, kosterev, 3, 4, e_220).
lesson(b23_534, life_safety, lecture, kosterev, 3, 5, b_100).

% Четверг
lesson(b23_534, academic_communication, lecture, kusmaul, 4, 4, b_221).
lesson(b23_534, dialog_systems, lecture, rybina, 4, 5, k_914).
lesson(b23_534, leadership_psychology, seminar, pashutin, 4, 6, k_207).

% Суббота
lesson(b23_534, research_cybernetic, seminar, bukvalen, 6, 1, kafedra_22).
lesson(b23_534, audiovisual_processing, lab, demidov, 6, 2, k_923).
lesson(b23_534, audiovisual_processing, lecture, demidov, 6, 3, k_210).
lesson(b23_534, audiovisual_processing, seminar, demidov, 6, 4, k_923).

% ----- Б23-554 -----
% Понедельник
lesson(b23_554, neural_networks, lecture, trofimov, 1, 4, g_402).
lesson(b23_554, neural_networks, seminar, trofimov, 1, 5, k_310).
lesson(b23_554, neural_networks, seminar, trofimov, 1, 6, k_310).
lesson(b23_554, neural_networks, lab, trofimov, 1, 7, k_310).

% Вторник
lesson(b23_554, research_intelligent, seminar, rybina, 2, 1, kafedra_22).
lesson(b23_554, automated_it, lab, samusev, 2, 2, k_923).
lesson(b23_554, foreign_language_comm, seminar, martynovich, 2, 3, b_221).
lesson(b23_554, life_safety, lecture, kosterev, 2, 4, b_100).

% Среда
lesson(b23_554, dialog_systems, lecture, rybina, 3, 3, k_914).
lesson(b23_554, life_safety, seminar, kosterev, 3, 4, e_220).
lesson(b23_554, life_safety, lecture, kosterev, 3, 5, b_100).

% Четверг
lesson(b23_554, military_training, seminar, bandurist, 4, 2, kafedra_52).
lesson(b23_554, automated_it, lab, tikhomirov, 4, 3, b_221).
lesson(b23_554, academic_communication, lecture, kusmaul, 4, 4, b_221).
lesson(b23_554, physical_education, lecture, esaulov, 4, 5, kafedra_15_3).

% Суббота
lesson(b23_554, research_cybernetic, seminar, bukvalen, 6, 1, kafedra_22).
lesson(b23_554, audiovisual_processing, lab, demidov, 6, 2, k_923).
lesson(b23_554, audiovisual_processing, lecture, demidov, 6, 3, k_210).
lesson(b23_554, audiovisual_processing, seminar, demidov, 6, 4, k_923).
