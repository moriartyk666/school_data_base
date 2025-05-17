import pytest
from queries import query_1, query_2, query_3, query_4, query_5, query_6, query_7, query_8, query_9, query_10

# Тест 1: Проверка количества учеников в классе 1А
def test_query_1_count():
    result = query_1()
    assert len(result) == 1, "Ожидается 1 ученик в классе 1А"

# Тест 2: Проверка данных ученика в классе 1А
def test_query_1_data():
    result = query_1()
    expected = ('Иван', 'Петров', 'Александрович')
    assert result[0] == expected, "Ожидаются данные: Иван Петров Александрович"

# Тест 3: Проверка количества предметов, изучаемых в более чем 5 классах
def test_query_2_count():
    result = query_2()
    assert len(result) >= 3, "Ожидается как минимум 3 предмета (Математика, Русский язык, Литература)"

# Тест 4: Проверка данных предмета "Математика"
def test_query_2_data():
    result = query_2()
    # Ищем "Математику" в списке результатов
    math_found = False
    for subject, class_count in result:
        if subject == 'Математика':
            assert class_count == 11, "Математика должна изучаться в 11 классах"
            math_found = True
            break
    assert math_found, "Математика должна быть в списке предметов"

# Тест 5: Проверка количества учителей (всего 15)
def test_query_3_count():
    result = query_3()
    assert len(result) == 15, "Ожидается 15 учителей"

# Тест 6: Проверка данных учителя (Ольга Васильева)
def test_query_3_data():
    result = query_3()
    expected = ('Ольга', 'Васильева', 'Дмитриевна', 3, 'А')
    assert result[0] == expected, "Ожидаются данные: Ольга Васильева Дмитриевна, класс 3А"

# Тест 7: Проверка количества учеников в классе с профилем "Математический"
def test_query_4_count():
    result = query_4()
    assert len(result) == 1, "Ожидается 1 ученик в классе с профилем Математический"

# Тест 8: Проверка ранга учителя с самой высокой ставкой
def test_query_5_rank():
    result = query_5()
    assert result[0][4] == 1, "Первый учитель должен иметь ранг 1"
    assert result[0][0] == 'Татьяна', "Учитель с рангом 1 должен быть Татьяна"

# Тест 9: Проверка количества учителей, преподающих Математику
def test_query_6_count():
    result = query_6()
    assert len(result) == 3, "Ожидается 3 учителя, преподающих Математику"

# Тест 10: Проверка количества строк в запросе с LIMIT 5
def test_query_7_limit():
    result = query_7()
    assert len(result) == 5, "Ожидается ровно 5 строк в результате"

# Тест 11: Проверка количества классов
def test_query_8_classes():
    result = query_8()
    assert len(result) == 11, "Ожидается 11 классов (1-11)"

# Тест 12: Проверка предметов, изучаемых во всех классах
def test_query_9_subjects():
    result = query_9()
    expected = ['Математика', 'Русский язык']
    result_subjects = [row[0] for row in result]
    assert result_subjects == expected, "Ожидаются предметы: Математика, Русский язык"

# Тест 13: Проверка количества пар учителей, преподающих Математику
def test_query_10_pairs():
    result = query_10()
    assert len(result) == 3, "Ожидается 3 пары учителей, преподающих Математику"