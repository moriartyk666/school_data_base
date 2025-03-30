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
