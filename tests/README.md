Тестирование было реализовано на питоне.
Для запуска тестов неоходимо установить в вертуальном окружении нужные пакеты , которые указаны в файле requirements.txt в главной директории с командой : 

  pip install -r requirements.txt

 и от туда же запустить следующий код : 

 pytest tests/test_queries.py -v

 pytest tests/test_queries.py --cov=queries --cov-report=term-missing

 Тесты покрывают все 100% , что подтвержадет полное покрытие тестами.