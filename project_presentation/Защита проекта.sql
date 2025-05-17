-- Удаляем все триггеры
--DROP TRIGGER IF EXISTS log_student_insert ON Student;
--DROP TRIGGER IF EXISTS check_class_capacity ON Student;
--DROP TRIGGER IF EXISTS set_salary_on_insert ON Teacher;
--DROP TRIGGER IF EXISTS set_salary_on_update ON Teacher;
--
-- Удаляем все функции и процедуры
--DROP FUNCTION IF EXISTS log_student_insert_func();
--DROP FUNCTION IF EXISTS check_class_capacity_func();
--DROP FUNCTION IF EXISTS set_salary_func();
--DROP PROCEDURE IF EXISTS add_student();
--DROP FUNCTION IF EXISTS get_total_lessons_by_class(integer);
--DROP FUNCTION IF EXISTS find_teachers_by_subject(varchar);
--
-- Удаляем все представления
--DROP VIEW IF EXISTS ClassStudentsView;
--DROP VIEW IF EXISTS TeacherSubjectsView;
--
-- Удаляем все таблицы с CASCADE для обработки зависимостей
--DROP TABLE IF EXISTS Student_log CASCADE;
--DROP TABLE IF EXISTS Subject_taught CASCADE;
--DROP TABLE IF EXISTS Subject_studied CASCADE;
--DROP TABLE IF EXISTS Academic_class CASCADE;
--DROP TABLE IF EXISTS Subject CASCADE;
--DROP TABLE IF EXISTS School_class CASCADE;
--DROP TABLE IF EXISTS Teacher CASCADE;
--DROP TABLE IF EXISTS Student CASCADE;
--DROP TABLE IF EXISTS education CASCADE;


--//////////////////////////////////////////////////////////////////

-- Итерация 5

--CREATE SCHEMA public;

-- Академический класс
create table Academic_class (
	number_class INTEGER primary key,
	letters_list VARCHAR(50) not null, -- в столбце содержится буквы классов для каждого номера класса(через запятую). 
	--Столбец нужен для быстрого формирования школьных классов.
	CONSTRAINT ck_academic_class_number_class CHECK (number_class BETWEEN 1 AND 11)
);

-- Предмет
 create table Subject (
 	 id_subject SERIAL primary key,
 	 name_subject VARCHAR(50) not null,
 	 type_subject VARCHAR(30) not null default 'обязательный',
 	 description VARCHAR(150) null,
 	 clases_list VARCHAR(30) not null,
 	 constraint uq_subject_name_subject unique (name_subject),
 	 constraint ck_subject_type_subject check (type_subject in ('обязательный', 'факультативный'))
 );

-- Изучаемый предмет
create table Subject_studied (
	id_subject INTEGER not null,
	number_class INTEGER not null,
	number_of_lessons INTEGER,
	primary key (id_subject, number_class),
	constraint fk_subject_studied_subject FOREIGN KEY (id_subject) REFERENCES Subject (id_subject),
    constraint fk_subject_studied_academic_class FOREIGN KEY (number_class) REFERENCES Academic_class (number_class)
);

-- Учитель
create table Teacher (
	id_teacher SERIAL PRIMARY KEY,
    first_name VARCHAR(30) NOT NULL,
    second_name VARCHAR(30) NOT NULL,
    surname VARCHAR(30),
    category VARCHAR(30) default 'высшая',
    date_of_employment DATE NOT null default CURRENT_DATE,
    rate NUMERIC(3,2) NOT null default 1,
    constraint ck_teacher_category CHECK (category IN ('высшая', 'первая', 'вторая'))
);

-- Преподаваемый предмет
create table Subject_taught (
	id_subject INTEGER not null,
	id_teacher INTEGER not null,
	primary key (id_subject, id_teacher),
	constraint fk_subject_taught_subject FOREIGN KEY (id_subject) REFERENCES Subject (id_subject),
    constraint fk_subject_taught_teacher FOREIGN KEY (id_teacher) REFERENCES Teacher (id_teacher)
);

-- Школьный класс
create table School_class (
    number_class INTEGER NOT NULL,
    letter_class CHAR(1) NOT NULL,
    profile VARCHAR(30),
    id_teacher INTEGER,
    primary key (number_class, letter_class),
    constraint fk_school_class_academic_class FOREIGN KEY (number_class) REFERENCES Academic_class (number_class),
    constraint fk_school_class_teacher FOREIGN KEY (id_teacher) REFERENCES Teacher (id_teacher),
    constraint ck_school_class_letter_class CHECK (letter_class BETWEEN 'А' AND 'Я')
);


-- Ученики
create table Student (
    id_student SERIAL PRIMARY KEY,
    first_name VARCHAR(30) NOT NULL,
    second_name VARCHAR(30) NOT NULL,
    surname VARCHAR(30),
    date_of_birth DATE NOT NULL,
    date_of_receipt DATE NOT NULL,
    number_class INTEGER NOT NULL,
    letter_class CHAR(1) NOT NULL,
    constraint fk_student_school_class FOREIGN KEY (number_class, letter_class) REFERENCES School_class (number_class, letter_class)
);

-- Обучение
create table Education (
    education_id SERIAL PRIMARY KEY,
    number_class INTEGER NOT NULL,
    letter_class CHAR(1) NOT NULL,
    id_subject INTEGER NOT NULL,
    id_teacher INTEGER NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    constraint fk_education_school_class FOREIGN KEY (number_class, letter_class) REFERENCES School_class (number_class, letter_class),
    constraint fk_education_subject_studied FOREIGN KEY (id_subject, number_class) REFERENCES Subject_studied (id_subject, number_class),
    constraint fk_education_subject_taught FOREIGN KEY (id_subject, id_teacher) REFERENCES Subject_taught (id_subject, id_teacher)
);


--////////////////////////////////////////////////////////////////

--Итерация - 6


INSERT INTO Academic_class (number_class, letters_list) VALUES
(1, 'А,Б,В'),
(2, 'А,Б'),
(3, 'А,Б,В'),
(4, 'А,Б'),
(5, 'А,Б,В'),
(6, 'А,Б'),
(7, 'А,Б,В'),
(8, 'А,Б'),
(9, 'А,Б,В'),
(10, 'А,Б'),
(11, 'А,Б,В,Г'); -- по условию задания надо минимум 15 значений, но это не логично тут, поэтому оставил 11 классов

INSERT INTO Subject (name_subject, type_subject, description, clases_list) VALUES
('Математика', 'обязательный', 'Основной предмет', '1,2,3,4,5,6,7,8,9,10,11'),
('Русский язык', 'обязательный', 'Основной предмет', '1,2,3,4,5,6,7,8,9,10,11'),
('Литература', 'обязательный', 'Основной предмет', '1,2,3,4,5,6,7,8,9,10,11'),
('Физика', 'обязательный', 'Основной предмет', '7,8,9,10,11'),
('Химия', 'обязательный', 'Основной предмет', '8,9,10,11'),
('Биология', 'обязательный', 'Основной предмет', '5,6,7,8,9,10,11'),
('История', 'обязательный', 'Основной предмет', '5,6,7,8,9,10,11'),
('Обществознание', 'обязательный', 'Основной предмет', '6,7,8,9,10,11'),
('География', 'обязательный', 'Основной предмет', '5,6,7,8,9,10,11'),
('Английский язык', 'обязательный', 'Основной предмет', '2,3,4,5,6,7,8,9,10,11'),
('Физкультура', 'обязательный', 'Основной предмет', '1,2,3,4,5,6,7,8,9,10,11'),
('Информатика', 'обязательный', 'Основной предмет', '7,8,9,10,11'),
('Робототехника', 'факультативный', 'Дополнительный предмет', '9,10,11'),
('Астрономия', 'факультативный', 'Дополнительный предмет', '10,11'),
('Экономика', 'факультативный', 'Дополнительный предмет', '10,11');

INSERT INTO Teacher (first_name, second_name, surname, category, date_of_employment, rate) VALUES
('Анна', 'Иванова', 'Сергеевна', 'высшая', '2020-09-01', 1.50),
('Пётр', 'Сидоров', NULL, 'первая', '2019-09-01', 1.25),
('Елена', 'Петрова', 'Александровна', 'вторая', '2021-09-01', 1.75),
('Мария', 'Козлова', 'Викторовна', 'высшая', '2018-09-01', 1.60),
('Иван', 'Смирнов', 'Алексеевич', 'первая', '2022-09-01', 1.30),
('Ольга', 'Васильева', 'Дмитриевна', 'вторая', '2020-09-01', 1.40),
('Алексей', 'Морозов', 'Игоревич', 'высшая', '2017-09-01', 1.80),
('Наталья', 'Кузнецова', 'Павловна', 'первая', '2021-09-01', 1.35),
('Сергей', 'Попов', 'Владимирович', 'вторая', '2019-09-01', 1.20),
('Татьяна', 'Лебедева', 'Николаевна', 'высшая', '2016-09-01', 1.90),
('Дмитрий', 'Фёдоров', 'Михайлович', 'первая', '2023-09-01', 1.15),
('Екатерина', 'Соколова', 'Андреевна', 'вторая', '2020-09-01', 1.45),
('Владимир', 'Новиков', 'Евгеньевич', 'высшая', '2015-09-01', 1.70),
('Юлия', 'Михайлова', 'Олеговна', 'первая', '2022-09-01', 1.25),
('Артём', 'Зайцев', 'Сергеевич', 'вторая', '2018-09-01', 1.55);


INSERT INTO Subject_studied (id_subject, number_class, number_of_lessons) VALUES
(1, 1, 40), (1, 2, 40), (1, 3, 40), (1, 4, 40), (1, 5, 40),
(1, 6, 40), (1, 7, 40), (1, 8, 40), (1, 9, 40), (1, 10, 40),
(1, 11, 40),
(2, 1, 30), (2, 2, 30), (2, 3, 30), (2, 4, 30), (2, 5, 30),
(2, 6, 30), (2, 7, 30), (2, 8, 30), (2, 9, 30), (2, 10, 30),
(2, 11, 30),
(3, 1, 30), (3, 2, 30), (3, 3, 30), (3, 4, 30), (3, 5, 30),
(3, 6, 30), (3, 7, 30), (3, 8, 30);


INSERT INTO Subject_taught (id_subject, id_teacher) VALUES
(1, 1), (1, 2), (1, 3), -- Математика
(2, 4), (2, 5), (2, 6), -- Русский язык
(3, 7), (3, 8), (3, 9), -- Литература
(4, 10), (4, 11), (4, 12), -- Физика
(5, 13), (5, 14), (5, 15), -- Химия
(6, 1), (6, 2), (6, 3), -- Биология
(7, 4), (7, 5), (7, 6), -- История
(8, 7), (8, 8), (8, 9), -- Обществознание
(9, 10), (9, 11), (9, 12), -- География
(10, 13), (10, 14), (10, 15); -- Английский язык

INSERT INTO School_class (number_class, letter_class, profile, id_teacher) VALUES
(1, 'А', 'Математический', 1),
(1, 'Б', NULL, 2),
(1, 'В', NULL, 3),
(2, 'А', 'Гуманитарный', 4),
(2, 'Б', NULL, 5),
(3, 'А', NULL, 6),
(3, 'Б', NULL, 7),
(3, 'В', NULL, 8),
(4, 'А', NULL, 9),
(4, 'Б', NULL, 10),
(5, 'А', NULL, 11),
(5, 'Б', NULL, 12),
(11, 'А', 'Физический', 13),
(11, 'Б', NULL, 14),
(11, 'Г', NULL, 15);

INSERT INTO Student (first_name, second_name, surname, date_of_birth, date_of_receipt, number_class, letter_class) VALUES
('Иван', 'Петров', 'Александрович', '2012-05-15', '2023-09-01', 1, 'А'),
('Мария', 'Сидорова', NULL, '2012-07-20', '2023-09-01', 1, 'Б'),
('Алексей', 'Иванов', 'Сергеевич', '2012-03-10', '2023-09-01', 1, 'В'),
('Ольга', 'Козлова', 'Викторовна', '2011-01-01', '2022-09-01', 2, 'А'),
('Екатерина', 'Смирнова', 'Дмитриевна', '2011-02-15', '2022-09-01', 2, 'Б'),
('Дмитрий', 'Морозов', 'Игоревич', '2010-04-20', '2021-09-01', 3, 'А'),
('Наталья', 'Попова', 'Павловна', '2010-06-10', '2021-09-01', 3, 'Б'),
('Сергей', 'Лебедев', 'Владимирович', '2010-08-05', '2021-09-01', 3, 'В'),
('Татьяна', 'Фёдорова', 'Николаевна', '2009-09-15', '2020-09-01', 4, 'А'),
('Владимир', 'Новиков', 'Евгеньевич', '2009-11-20', '2020-09-01', 4, 'Б'),
('Юлия', 'Михайлова', 'Олеговна', '2008-01-25', '2019-09-01', 5, 'А'),
('Артём', 'Зайцев', 'Сергеевич', '2008-03-30', '2019-09-01', 5, 'Б'),
('Анастасия', 'Васильева', 'Андреевна', '2006-05-10', '2017-09-01', 11, 'А'),
('Михаил', 'Соколов', 'Иванович', '2006-07-15', '2017-09-01', 11, 'Б'),
('Евгения', 'Кузнецова', 'Михайловна', '2006-09-20', '2017-09-01', 11, 'Г');


INSERT INTO Education (number_class, letter_class, id_subject, id_teacher, start_date, end_date) VALUES
(1, 'А', 1, 1, '2023-09-01', '2024-06-30'),
(1, 'А', 2, 4, '2023-09-01', '2024-06-30'),
(1, 'А', 3, 7, '2023-09-01', '2024-06-30'),
(1, 'Б', 1, 2, '2023-09-01', '2024-06-30'),
(1, 'Б', 2, 5, '2023-09-01', '2024-06-30'),
(1, 'Б', 3, 8, '2023-09-01', '2024-06-30'),
(1, 'В', 1, 3, '2023-09-01', '2024-06-30'),
(1, 'В', 2, 6, '2023-09-01', '2024-06-30'),
(1, 'В', 3, 9, '2023-09-01', '2024-06-30'),
(2, 'А', 1, 1, '2023-09-01', '2024-06-30'),
(2, 'А', 2, 4, '2023-09-01', '2024-06-30'),
(2, 'А', 3, 7, '2023-09-01', '2024-06-30'),
(2, 'Б', 1, 2, '2023-09-01', '2024-06-30'),
(2, 'Б', 2, 5, '2023-09-01', '2024-06-30'),
(2, 'Б', 3, 8, '2023-09-01', '2024-06-30'),
(3, 'А', 1, 3, '2023-09-01', '2024-06-30'),
(3, 'А', 2, 6, '2023-09-01', '2024-06-30'),
(3, 'А', 3, 9, '2023-09-01', '2024-06-30'),
(3, 'Б', 1, 1, '2023-09-01', '2024-06-30'),
(3, 'Б', 2, 4, '2023-09-01', '2024-06-30'),
(3, 'Б', 3, 7, '2023-09-01', '2024-06-30'),
(3, 'В', 1, 2, '2023-09-01', '2024-06-30'),
(3, 'В', 2, 5, '2023-09-01', '2024-06-30'),
(3, 'В', 3, 8, '2023-09-01', '2024-06-30'),
(4, 'А', 1, 3, '2023-09-01', '2024-06-30'),
(4, 'А', 2, 6, '2023-09-01', '2024-06-30'),
(4, 'А', 3, 9, '2023-09-01', '2024-06-30'),
(4, 'Б', 1, 1, '2023-09-01', '2024-06-30'),
(4, 'Б', 2, 4, '2023-09-01', '2024-06-30'),
(4, 'Б', 3, 7, '2023-09-01', '2024-06-30');


-- Проверка


SELECT COUNT(*) FROM Student;

--/////////////////////////////////////////////////////////////////////////////////

--Итерация 7


-- Запрос 1: Найти всех учеников из класса 1А, отобразив их имена, фамилии и отчества.

SELECT s.first_name, s.second_name, s.surname
FROM Student s
INNER JOIN School_class sc ON s.number_class = sc.number_class AND s.letter_class = sc.letter_class
WHERE sc.number_class = 1 AND sc.letter_class = 'А';


-- Запрос 2: Найти предметы, которые изучаются в более чем 5 классах, и посчитать количество классов для каждого предмета.

SELECT sub.name_subject, COUNT(ss.number_class) AS class_count
FROM Subject sub
INNER JOIN Subject_studied ss ON sub.id_subject = ss.id_subject
GROUP BY sub.id_subject, sub.name_subject
HAVING COUNT(ss.number_class) > 5
ORDER BY class_count DESC;


-- Запрос 3: Вывести список всех учителей и классы, где они являются классными руководителями, включая учителей без классов.

SELECT t.first_name, t.second_name, t.surname, sc.number_class, sc.letter_class
FROM Teacher t
LEFT JOIN School_class sc ON t.id_teacher = sc.id_teacher
ORDER BY t.second_name, t.first_name;


-- Запрос 4: Найти всех учеников, которые учатся в классах с профилем "Математический".

SELECT first_name, second_name, surname
FROM Student
WHERE (number_class, letter_class) IN (
    SELECT number_class, letter_class
    FROM School_class
    WHERE profile = 'Математический'
);


-- Запрос 5: Ранжировать учителей по их ставке (rate), показав их имена и ранг.

SELECT first_name, second_name, surname, rate,
       RANK() OVER (ORDER BY rate DESC) AS rate_rank
FROM Teacher;


-- Запрос 6: Найти учителей, которые преподают Математику.

SELECT t.first_name, t.second_name, t.surname
FROM Teacher t
WHERE EXISTS (
    SELECT 1
    FROM Subject_taught st
    JOIN Subject sub ON st.id_subject = sub.id_subject
    WHERE st.id_teacher = t.id_teacher
    AND sub.name_subject = 'Математика'
);


-- Запрос 7: Показать соответствие предметов и классов, где они изучаются, с ограничением на 5 строк, начиная с 6-й.

SELECT sub.name_subject, ac.number_class
FROM Subject sub
FULL JOIN Subject_studied ss ON sub.id_subject = ss.id_subject
FULL JOIN Academic_class ac ON ss.number_class = ac.number_class
ORDER BY sub.name_subject, ac.number_class
LIMIT 5 OFFSET 5;


-- Запрос 8: Для каждого класса посчитать общее количество уроков по всем предметам и сравнить с средним количеством уроков по всем классам.

SELECT ss.number_class,
       SUM(ss.number_of_lessons) AS total_lessons,
       AVG(SUM(ss.number_of_lessons)) OVER () AS avg_lessons_all_classes
FROM Subject_studied ss
GROUP BY ss.number_class;


-- Запрос 9: Найти предметы, которые изучаются во всех классах.

SELECT sub.name_subject
FROM Subject sub
RIGHT JOIN Subject_studied ss ON sub.id_subject = ss.id_subject
WHERE ss.number_class IS NOT NULL
GROUP BY sub.id_subject, sub.name_subject
HAVING COUNT(DISTINCT ss.number_class) >= ALL (
    SELECT COUNT(*) FROM Academic_class
);

-- Запрос 10: Найти пары учителей, которые преподают один и тот же предмет.

SELECT t1.first_name AS teacher1_first_name, t1.second_name AS teacher1_second_name,
       t2.first_name AS teacher2_first_name, t2.second_name AS teacher2_second_name,
       sub.name_subject
FROM Subject_taught st1
JOIN Subject_taught st2 ON st1.id_subject = st2.id_subject AND st1.id_teacher < st2.id_teacher
JOIN Teacher t1 ON st1.id_teacher = t1.id_teacher
JOIN Teacher t2 ON st2.id_teacher = t2.id_teacher
JOIN Subject sub ON st1.id_subject = sub.id_subject
WHERE sub.name_subject = 'Математика';



--/////////////////////////////////////////////

--Итерация 8 - тестирование

-- pytest tests/test_queries.py -v

-- pytest tests/test_queries.py --cov=queries --cov-report=term-missing

-- пакеты для запуска тестов: 
--Package         Version
----------------- -------
--coverage        7.8.0
--iniconfig       2.1.0
--packaging       25.0
--pip             24.0
--pluggy          1.5.0
--psycopg2-binary 2.9.10
--pytest          8.3.5
--pytest-cov      6.1.1


--//////////////////////////////////////////////////

-- Итерация 9 - индексы

-- Удаляем индексы
DROP INDEX IF EXISTS idx_school_class_number_letter;
DROP INDEX IF EXISTS idx_subject_name;
DROP INDEX IF EXISTS idx_student_number_letter;



-- Индекс на таблицу School_class по полям number_class и letter_class
CREATE INDEX idx_school_class_number_letter
ON School_class (number_class, letter_class);

-- Индекс на таблицу Subject по полю name_subject
CREATE INDEX idx_subject_name
ON Subject (name_subject);



CREATE INDEX idx_student_number_letter
ON Student (number_class, letter_class);


--Примеры использования в проекте:
--Быстрый поиск учеников по классу (number_class, letter_class).
--Эффективные соединения между таблицами (например, Subject и Subject_studied).

--Минусы индексов:
--
--Увеличивают время на вставку, обновление и удаление данных (потому что индекс тоже нужно обновлять).
--Занимают дополнительное место на диске.

-- Проверка

--SELECT indexname, indexdef
--FROM pg_indexes
--WHERE tablename = 'school_class';

-- Добавим больше данных, чтобы индекс точно сработал
DO $$
BEGIN
    FOR i IN 1..1000 LOOP
        INSERT INTO Student (first_name, second_name, surname, date_of_birth, date_of_receipt, number_class, letter_class)
        VALUES ('Тест', 'Тестов' || i, 'Тестович', '2010-01-01', '2024-09-01', 1, 'А');
    END LOOP;
END $$;


-- должно получиться 1001
SELECT COUNT(*) FROM Student WHERE number_class = 1 AND letter_class = 'А';



EXPLAIN SELECT * FROM Student WHERE number_class = 1 AND letter_class = 'А';



--///////////////////////////////////////
--Итерация 10 - Представления

-- Представление 1: ClassStudentsView
-- Показывает всех учеников с информацией о классе (номер и буква)
CREATE VIEW ClassStudentsView AS
SELECT 
    s.first_name,
    s.second_name,
    s.surname,
    s.number_class,
    s.letter_class
FROM Student s
INNER JOIN School_class sc 
    ON s.number_class = sc.number_class 
    AND s.letter_class = sc.letter_class;

-- Представление 2: TeacherSubjectsView
-- Показывает учителей и предметы, которые они преподают
CREATE VIEW TeacherSubjectsView AS
SELECT 
    t.first_name,
    t.second_name,
    t.surname,
    sub.name_subject
FROM Teacher t
JOIN Subject_taught st 
    ON t.id_teacher = st.id_teacher
JOIN Subject sub 
    ON st.id_subject = sub.id_subject;


-- Проверка

SELECT table_name 
FROM information_schema.views 
WHERE table_schema = 'public';


-- обычным способом
SELECT s.first_name, s.second_name, s.surname, s.number_class, s.letter_class
FROM Student s
INNER JOIN School_class sc 
    ON s.number_class = sc.number_class 
    AND s.letter_class = sc.letter_class;

-- с представлениями : 

SELECT * FROM ClassStudentsView;

-- обычным способом(из теста 7): 

SELECT t.first_name, t.second_name, t.surname
FROM Teacher t
WHERE EXISTS (
    SELECT 1
    FROM Subject_taught st
    JOIN Subject sub ON st.id_subject = sub.id_subject
    WHERE st.id_teacher = t.id_teacher
    AND sub.name_subject = 'Математика'
);

--0с представлениями : 

SELECT * FROM TeacherSubjectsView WHERE name_subject = 'Математика';


--////////////////////////////////////////////
--Итерация 11 - функции и процедуры

-- Процедура 1: add_student
-- Добавляет нового ученика и связывает его с классом
CREATE OR REPLACE PROCEDURE add_student(
    p_first_name VARCHAR(50),
    p_second_name VARCHAR(50),
    p_surname VARCHAR(50),
    p_date_of_birth DATE,
    p_date_of_receipt DATE,
    p_number_class INTEGER,
    p_letter_class CHAR(1)
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Проверяем, существует ли класс
    IF NOT EXISTS (
        SELECT 1 FROM School_class 
        WHERE number_class = p_number_class AND letter_class = p_letter_class
    ) THEN
        RAISE EXCEPTION 'Класс % % не существует', p_number_class, p_letter_class;
    END IF;

    -- Добавляем нового ученика
    INSERT INTO Student (first_name, second_name, surname, date_of_birth, date_of_receipt, number_class, letter_class)
    VALUES (p_first_name, p_second_name, p_surname, p_date_of_birth, p_date_of_receipt, p_number_class, p_letter_class);

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Ошибка при добавлении ученика: %', SQLERRM;
        RAISE; -- Перебрасываем ошибку наружу
END;
$$;

-- Функция 1: get_total_lessons_by_class
-- Возвращает общее количество уроков для заданного класса
CREATE OR REPLACE FUNCTION get_total_lessons_by_class(p_number_class INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_total_lessons INTEGER;
BEGIN
    SELECT SUM(number_of_lessons) INTO v_total_lessons
    FROM Subject_studied
    WHERE number_class = p_number_class;

    RETURN COALESCE(v_total_lessons, 0);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Ошибка при подсчёте уроков: %', SQLERRM;
        RETURN 0;
END;
$$;

-- Функция 2: find_teachers_by_subject
-- Возвращает список учителей, преподающих заданный предмет
CREATE OR REPLACE FUNCTION find_teachers_by_subject(p_subject_name VARCHAR(50))
RETURNS TABLE (
    first_name VARCHAR(50),
    second_name VARCHAR(50),
    surname VARCHAR(50)
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT t.first_name, t.second_name, t.surname
    FROM Teacher t
    JOIN Subject_taught st ON t.id_teacher = st.id_teacher
    JOIN Subject sub ON st.id_subject = sub.id_subject
    WHERE sub.name_subject = p_subject_name;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Ошибка при поиске учителей: %', SQLERRM;
        RETURN;
END;
$$;


-- Проверка

BEGIN;
CALL add_student('Ольга', 'Кузнецова', 'Алексеевна', '2010-09-01', '2024-09-01', 1, 'А');
COMMIT;


SELECT * FROM Student WHERE first_name = 'Ольга' AND second_name = 'Кузнецова';


-- тест на ошибку : 

--BEGIN;
--CALL add_student('Иван', 'Петров', 'Сергеевич', '2010-10-01', '2024-09-01', 10, 'Z');
--COMMIT;

--ROLLBACK;


--подсчёта уроков в классе 1
SELECT get_total_lessons_by_class(1);


SELECT get_total_lessons_by_class(999);



SELECT * FROM find_teachers_by_subject('Математика');


SELECT * FROM find_teachers_by_subject('Фантастика');


--//////////////////////////////////////

--Итерация 12 - Триггеры


-- Создаём таблицу для логов, если её ещё нет
CREATE TABLE IF NOT EXISTS Student_log (
    log_id SERIAL PRIMARY KEY,
    student_id INTEGER,
    action VARCHAR(50),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Функция для триггера log_student_insert
CREATE OR REPLACE FUNCTION log_student_insert_func()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Student_log (student_id, action)
    VALUES (NEW.id_student, 'INSERT');
    RETURN NEW;
END;
$$;

-- Триггер 1: Логирование вставки ученика
CREATE TRIGGER log_student_insert
AFTER INSERT ON Student
FOR EACH ROW
EXECUTE FUNCTION log_student_insert_func();

-- Функция для триггера check_class_capacity
CREATE OR REPLACE FUNCTION check_class_capacity_func()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    current_count INTEGER;
    max_capacity INTEGER := 30;
BEGIN
    -- Считаем текущее количество учеников в классе
    SELECT COUNT(*) INTO current_count
    FROM Student
    WHERE number_class = NEW.number_class AND letter_class = NEW.letter_class;

    -- Проверяем лимит
    IF current_count >= max_capacity THEN
        RAISE EXCEPTION 'Класс % % уже имеет % учеников, что превышает лимит %', 
            NEW.number_class, NEW.letter_class, current_count, max_capacity;
    END IF;
    RETURN NEW;
END;
$$;

-- Триггер 2: Проверка вместимости класса
CREATE TRIGGER check_class_capacity
BEFORE INSERT ON Student
FOR EACH ROW
EXECUTE FUNCTION check_class_capacity_func();

-- Процедура добавления ученика (без COMMIT и ROLLBACK)
CREATE OR REPLACE PROCEDURE add_student(
    p_first_name VARCHAR(50),
    p_second_name VARCHAR(50),
    p_surname VARCHAR(50),
    p_date_of_birth DATE,
    p_date_of_receipt DATE,
    p_number_class INTEGER,
    p_letter_class CHAR(1)
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Проверяем, существует ли класс
    IF NOT EXISTS (
        SELECT 1 FROM School_class 
        WHERE number_class = p_number_class AND letter_class = p_letter_class
    ) THEN
        RAISE EXCEPTION 'Класс % % не существует', p_number_class, p_letter_class;
    END IF;

    -- Добавляем нового ученика
    INSERT INTO Student (first_name, second_name, surname, date_of_birth, date_of_receipt, number_class, letter_class)
    VALUES (p_first_name, p_second_name, p_surname, p_date_of_birth, p_date_of_receipt, p_number_class, p_letter_class);

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Ошибка при добавлении ученика: %', SQLERRM;
        RAISE; -- Перебрасываем ошибку наружу
END;
$$;

-- Триггер 3: Обновление зарплаты учителя

-- Добавляем столбцы rate и salary в таблицу Teacher
ALTER TABLE Teacher
ADD COLUMN IF NOT EXISTS rate NUMERIC(5, 2),
ADD COLUMN IF NOT EXISTS salary NUMERIC(10, 2);

-- Удаляем существующие триггеры, если они есть
DROP TRIGGER IF EXISTS set_salary_on_insert ON Teacher;
DROP TRIGGER IF EXISTS set_salary_on_update ON Teacher;

-- Удаляем старую функцию, если она существует
DROP FUNCTION IF EXISTS set_salary_func();

-- Создаём функцию для установки salary
CREATE OR REPLACE FUNCTION set_salary_func()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Если rate не NULL, устанавливаем salary как rate * 1000
    IF NEW.rate IS NOT NULL THEN
        NEW.salary := NEW.rate * 1000;
    ELSE
        NEW.salary := NULL;
    END IF;
    RETURN NEW;
END;
$$;

-- Триггер для INSERT: устанавливаем salary при добавлении учителя
CREATE TRIGGER set_salary_on_insert
BEFORE INSERT ON Teacher
FOR EACH ROW
EXECUTE FUNCTION set_salary_func();

-- Триггер для UPDATE: обновляем salary при любом обновлении записи
CREATE TRIGGER set_salary_on_update
BEFORE UPDATE ON Teacher
FOR EACH ROW
EXECUTE FUNCTION set_salary_func();

-- Исправляем существующие данные
UPDATE Teacher 
SET salary = CASE 
    WHEN rate IS NOT NULL THEN rate * 1000 
    ELSE NULL 
END;



--Проверка 

-- Очищаем таблицу Student_log
TRUNCATE TABLE Student_log CASCADE;

-- Очищаем таблицу Student
TRUNCATE TABLE Student CASCADE;


SELECT COUNT(*) FROM Student;
SELECT COUNT(*) FROM Student_log;

BEGIN;
CALL add_student('Мария', 'Сидорова', 'Ивановна', '2010-09-01', '2024-09-01', 1, 'А');
COMMIT;
ROLLBACK;


SELECT COUNT(*) FROM Student WHERE number_class = 1 AND letter_class = 'А';


-- Добавляем 30 учеников в класс 1 А
DO $$
BEGIN
    FOR i IN 1..30 LOOP
        CALL add_student(
            'Ученик' || i, 
            'Тестов', 
            'Тестович', 
            '2010-01-01', 
            '2024-09-01', 
            1, 
            'А'
        );
    END LOOP;
END $$;

-- Пробуем добавить 31-го ученика (должна быть ошибка)
BEGIN;
CALL add_student(
    'Ученик31', 
    'Тестов', 
    'Тестович', 
    '2010-01-01', 
    '2024-09-01', 
    1, 
    'А'
);
COMMIT;

SELECT * FROM Student_log;






INSERT INTO Teacher (first_name, second_name, surname, date_of_employment, rate)
VALUES ('Анна', 'Петрова', 'Сергеевна', '2020-01-01', 1.8);


SELECT id_teacher, first_name, rate, salary FROM Teacher WHERE first_name = 'Анна';

UPDATE Teacher SET rate = 2.0 WHERE first_name = 'Анна';

SELECT id_teacher, first_name, rate, salary FROM Teacher WHERE first_name = 'Анна';


-- конец--

