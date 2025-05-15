-- Индекс на таблицу School_class по полям number_class и letter_class
CREATE INDEX idx_school_class_number_letter
ON School_class (number_class, letter_class);

-- Индекс на таблицу Subject по полю name_subject
CREATE INDEX idx_subject_name
ON Subject (name_subject);