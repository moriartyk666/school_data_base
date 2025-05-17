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


