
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
