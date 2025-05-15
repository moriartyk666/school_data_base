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