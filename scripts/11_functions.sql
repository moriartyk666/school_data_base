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