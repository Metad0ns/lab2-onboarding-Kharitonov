# Лабораторная работа № 2. Моделирование процессов разработки ПО

| | |
| --- | --- |
| Студент | Харитонов Владислав |
| Группа | 3525П1ИН2 |
| Вариант | 6. Выбор фреймворка для бэкенда |

[Репозиторий на GitHub](https://github.com/Metad0ns/lab2-onboarding-Kharitonov)

Задача работы — сравнить FastAPI, Django и Flask для высоконагруженного REST API мобильного приложения, потренироваться в ревью обработчиков и собрать результаты в единый отчёт.

## Запуск в Windows

1. Скачайте репозиторий и распакуйте архив в папку, в которую можно записывать файлы.
2. Дважды щёлкните по `lab_system.bat`. Для отдельного запуска дважды щёлкните по `chapter1.bat`, `chapter2.bat` или `chapter3.bat`.
3. В меню, вопросах и оценках нажимайте соответствующую цифру. В третьем модуле вводите целые веса и подтверждайте каждый из них клавишей Enter.
4. Выберите пункт **4**, чтобы последовательно пройти все модули. После завершения откройте `report.txt` рядом с `lab_system.bat`. Каждый полный прогон обновляет этот файл.

Для работы достаточно стандартной командной строки Windows. BAT-файлы переключают кодовую страницу консоли на UTF-8.

## 1. Выбор технологии

Модуль спрашивает об ожидаемой нагрузке, бюджете, сроке и объёме первого релиза и опыте команды. Четыре числовых ответа формируют профиль проекта. Учебные правила назначают кандидатам до 5 баллов за соответствие профилю нагрузки, до 3 за бюджет, по 4 за сроки и опыт. При равенстве баллов используется фиксированный порядок FastAPI, Django, Flask.

В контрольном запуске ответы **2, 2, 2, 2** задали много одновременных запросов к внешним сервисам, ограниченный бюджет, неделю на выпуск API с валидацией и документацией и опыт работы с асинхронным Python. Модуль рекомендовал **FastAPI** с 15 баллами. Django получил 3 балла, Flask — 0.

![Выбор фреймворка и баллы кандидатов](screenshots/chapter1.png)

<details>
<summary>Листинг chapter1.bat</summary>

```bat
@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
set "errorlevel="

echo === Модуль 1. Выбор фреймворка для REST API ===
echo FastAPI, Django и Flask для мобильного приложения
echo.
echo 1. Какой профиль нагрузки ожидается?
echo    1. Небольшой API с умеренным трафиком
echo    2. Много одновременных запросов к внешним сервисам
echo    3. Много операций с данными, нужны роли и админка
choice /c 123 /n /m "Ваш ответ [1–3]: "
set "scale=%errorlevel%"
if %scale% lss 1 goto cancelled
if %scale% gtr 3 goto cancelled

echo.
echo 2. Какой бюджет выделен на разработку?
echo    1. Минимальный, нужна компактная реализация
echo    2. Ограниченный, важно переиспользовать готовые компоненты
echo    3. Есть резерв на интеграцию и тестирование
choice /c 123 /n /m "Ваш ответ [1–3]: "
set "budget=%errorlevel%"
if %budget% lss 1 goto cancelled
if %budget% gtr 3 goto cancelled

echo.
echo 3. Какой срок и объём первого релиза?
echo    1. Пара дней на прототип с несколькими маршрутами
echo    2. Неделя на API с валидацией и документацией
echo    3. Несколько недель на MVP с моделями и админкой
choice /c 123 /n /m "Ваш ответ [1–3]: "
set "deadline=%errorlevel%"
if %deadline% lss 1 goto cancelled
if %deadline% gtr 3 goto cancelled

echo.
echo 4. С чем команда уже работала?
echo    1. С простыми синхронными приложениями на Python
echo    2. С async/await, типизацией и Pydantic
echo    3. С Django ORM и Django REST Framework
choice /c 123 /n /m "Ваш ответ [1–3]: "
set "skills=%errorlevel%"
if %skills% lss 1 goto cancelled
if %skills% gtr 3 goto cancelled

rem Нагрузка даёт до 5 баллов, срок и опыт — до 4, бюджет — до 3.
set /a "score_fastapi=0, score_django=0, score_flask=0"
if %scale% equ 1 set /a score_flask+=5
if %scale% equ 2 set /a score_fastapi+=5
if %scale% equ 3 set /a score_django+=5
if %budget% equ 1 set /a score_flask+=3
if %budget% equ 2 set /a "score_fastapi+=2, score_django+=3"
if %budget% equ 3 set /a "score_fastapi+=2, score_django+=2, score_flask+=2"
if %deadline% equ 1 set /a score_flask+=4
if %deadline% equ 2 set /a score_fastapi+=4
if %deadline% equ 3 set /a score_django+=4
if %skills% equ 1 set /a score_flask+=4
if %skills% equ 2 set /a score_fastapi+=4
if %skills% equ 3 set /a score_django+=4

rem При равенстве баллов приоритет у FastAPI, затем у Django и Flask.
set "recommendation=FastAPI"
set "max_score=%score_fastapi%"
if %score_django% gtr %max_score% (
    set "recommendation=Django"
    set "max_score=%score_django%"
)
if %score_flask% gtr %max_score% set "recommendation=Flask"

echo.
echo Профиль проекта (нагрузка, бюджет, сроки, опыт): %scale%, %budget%, %deadline%, %skills%
echo Баллы: FastAPI %score_fastapi% ^| Django %score_django% ^| Flask %score_flask%
echo Рекомендация: %recommendation%
if "%recommendation%"=="FastAPI" echo Версия API с типизированной валидацией и автоматической документацией.
if "%recommendation%"=="Django" echo Готовые модели, учётные записи и админка для MVP.
if "%recommendation%"=="Flask" echo Компактный API с небольшим числом маршрутов.
if /i not "%~1"=="--no-pause" pause

rem ENDLOCAL закрывает локальные настройки, SET передаёт результат вызывающему BAT.
endlocal & set "LAB_RECOMMENDATION=%recommendation%" & exit /b 0

:cancelled
endlocal & exit /b 1
```

</details>

## 2. Инспекция кода

Модуль показывает пять обработчиков REST API. Пользователь определяет тип дефекта, затем видит объяснение. Примеры охватывают неинициализированную переменную, мёртвое присваивание, утечку ресурса, магическое число и отсутствие обработки ошибок. За верный ответ начисляются 10 очков, за неверный снимаются 5. Уровни зависят от точности: Junior — ниже 50%, Middle — от 50% до 79%, Senior — от 80%.

В контрольном запуске ответы **1, 2, 3, 1, 5** дали **4 из 5** правильных, **80%** точности и **35 очков**. Ошибка была в примере со сроком хранения черновика. Итоговый уровень — **Senior**.

![Фрагменты кода и отчёт инспекции](screenshots/chapter2.png)

<details>
<summary>Листинг chapter2.bat</summary>

```bat
@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
set "errorlevel="
set /a "reviewed=0, correct=0, points=0"

echo === Модуль 2. Инспекция кода REST API ===
echo Типы дефектов:
echo   1. Неинициализированная переменная
echo   2. Мёртвое присваивание
echo   3. Утечка ресурса
echo   4. Магическое число
echo   5. Отсутствие обработки ошибок
echo За верный ответ +10, за неверный -5. Номера типов одинаковы для всех фрагментов.

echo.
echo [1/5] FastAPI. Маршрут статуса подписки
echo @app.get^("/subscription"^)
echo def subscription^(active: bool^):
echo     if active:
echo         status = "active"
echo     return {"status": status}
call :review 1 "При active=False переменная status не получит значения."
if errorlevel 1 goto cancelled

echo.
echo [2/5] Django. Ответ о статусе заказа
echo def order_status^(request^):
echo     status = "unknown"
echo     status = "paid"
echo     return JsonResponse^({"status": status}^)
call :review 2 "Значение unknown перезаписывается до первого чтения status."
if errorlevel 1 goto cancelled

echo.
echo [3/5] Flask. Загрузка шаблона мобильного уведомления
echo @app.get^("/notification-template"^)
echo def notification_template^(^):
echo     template = open^("notification.txt", encoding="utf-8"^)
echo     return jsonify^(text=template.read^(^)^)
call :review 3 "Открытый файл не закрывается явно. Используйте with open(...)."
if errorlevel 1 goto cancelled

echo.
echo [4/5] FastAPI. Расчёт срока хранения черновика
echo @app.get^("/draft-expiry"^)
echo def draft_expiry^(created_at: int^):
echo     return {"expires_at": created_at + 259200}
call :review 4 "259200 секунд следует вынести в именованную константу срока хранения."
if errorlevel 1 goto cancelled

echo.
echo [5/5] Flask. Запрос к сервису доставки
echo @app.get^("/delivery-status"^)
echo def delivery_status^(^):
echo     response = requests.get^(DELIVERY_STATUS_URL, timeout=DELIVERY_TIMEOUT^)
echo     response.raise_for_status^(^)
echo     return jsonify^(status=response.json^(^)["status"]^)
call :review 5 "Сбой запроса, HTTP-ошибка или неожиданный ответ должны обрабатываться."
if errorlevel 1 goto cancelled

rem Уровень определяется точностью, очки учитывают штрафы отдельно.
set /a "accuracy=correct*100/reviewed"
set "reviewer=Junior"
if %accuracy% geq 50 set "reviewer=Middle"
if %accuracy% geq 80 set "reviewer=Senior"

echo.
echo === Итог инспекции ===
echo Просмотрено фрагментов: %reviewed%
echo Правильных ответов: %correct%
echo Точность: %accuracy%%%
echo Очки: %points%
echo Уровень ревьюера: %reviewer%
if /i not "%~1"=="--no-pause" pause
endlocal & set "LAB_REVIEWER=%reviewer%" & exit /b 0

:review
choice /c 12345 /n /m "Тип дефекта [1–5]: "
set "answer=%errorlevel%"
if %answer% lss 1 exit /b 1
if %answer% gtr 5 exit /b 1
set /a reviewed+=1
if %answer% neq %~1 goto wrong_answer
set /a "correct+=1, points+=10"
echo Верно. %~2
exit /b 0

:wrong_answer
set /a points-=5
echo Неверно. Правильный ответ — %~1. %~2
exit /b 0

:cancelled
endlocal & exit /b 1
```

</details>

## 3. Сравнительный анализ

Пользователь назначает целые веса от 0 до 100 для производительности API, скорости разработки и удобства сопровождения. При неверной сумме модуль повторно запрашивает три веса. Для каждого фреймворка пользователь оценивает каждый критерий от 1 до 5. Итоговый балл WSM складывается из произведений весов на оценки. Побеждает альтернатива с максимальным баллом. При равенстве модуль выводит всех лидеров.

В контрольном запуске веса **50, 30, 20** и оценки из таблицы дали победу **FastAPI**. В отдельном запуске модуль отклонил текстовый вес и набор с суммой 90.

| Критерий | Вес | FastAPI | Django | Flask |
| --- | ---: | ---: | ---: | ---: |
| Производительность API | 50 | 5 | 4 | 3 |
| Скорость разработки | 30 | 4 | 5 | 4 |
| Удобство сопровождения | 20 | 5 | 4 | 4 |
| Итого WSM | 100 | 470 | 430 | 350 |

![Ввод весов, оценки и матрица решений](screenshots/chapter3.png)

<details>
<summary>Листинг chapter3.bat</summary>

```bat
@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
set "errorlevel="

echo === Модуль 3. Сравнение фреймворков методом WSM ===
echo Введите целые веса от 0 до 100. Сумма должна равняться 100.

:weights
echo.
call :read_weight w1 "Производительность API"
call :read_weight w2 "Скорость разработки"
call :read_weight w3 "Удобство сопровождения"
set /a "total_weight=w1+w2+w3"
if !total_weight! neq 100 (
    echo Сумма весов — !total_weight!. Введите все три веса заново.
    goto weights
)

echo.
echo Оцените каждый критерий. 1 — низкая оценка, 5 — высокая.
call :rate_framework FastAPI f
if errorlevel 1 goto cancelled
call :rate_framework Django d
if errorlevel 1 goto cancelled
call :rate_framework Flask l
if errorlevel 1 goto cancelled

rem В каждой строке WSM умножаем оценки на веса и складываем произведения.
set /a "score_f=f1*w1+f2*w2+f3*w3"
set /a "score_d=d1*w1+d2*w2+d3*w3"
set /a "score_l=l1*w1+l2*w2+l3*w3"
set "best=!score_f!"
if !score_d! gtr !best! set "best=!score_d!"
if !score_l! gtr !best! set "best=!score_l!"

rem Сохраняем все альтернативы, набравшие максимальный балл.
set "winner="
set /a winners=0
if !score_f! equ !best! call :add_winner FastAPI
if !score_d! equ !best! call :add_winner Django
if !score_l! equ !best! call :add_winner Flask

echo.
echo === Матрица решений ===
echo Критерий                 ^| Вес ^| FastAPI ^| Django ^| Flask
echo -------------------------+-----+---------+--------+------
call :row "Производительность API" !w1! !f1! !d1! !l1!
call :row "Скорость разработки" !w2! !f2! !d2! !l2!
call :row "Удобство сопровождения" !w3! !f3! !d3! !l3!
echo -------------------------+-----+---------+--------+------
call :row "Итого WSM" !total_weight! !score_f! !score_d! !score_l!
if !winners! equ 1 (
    echo Победитель: !winner!
) else (
    echo Ничья. Лидеры: !winner!
)
if /i not "%~1"=="--no-pause" pause
endlocal & set "LAB_WINNER=%winner%" & exit /b 0

:read_weight
set "input="
set /p "input=%~2: "
if not defined input goto invalid_weight
if not "!input:~3!"=="" goto invalid_weight

rem Удаляем цифры из копии ввода. Остаток означает недопустимый символ.
set "other=!input!"
for %%D in (0 1 2 3 4 5 6 7 8 9) do if defined other set "other=!other:%%D=!"
if defined other goto invalid_weight

rem Префикс 1 обеспечивает десятичное чтение, в том числе для 008 и 009.
set "digits=00!input!"
set /a "weight=1!digits:~-3!-1000"
if !weight! gtr 100 goto invalid_weight
set "%~1=!weight!"
exit /b 0

:invalid_weight
echo Допустимы только целые числа от 0 до 100, не более трёх цифр.
goto read_weight

:rate_framework
echo.
echo --- %~1 ---
call :read_rating %~21 "Производительность API"
if errorlevel 1 exit /b 1
call :read_rating %~22 "Скорость разработки"
if errorlevel 1 exit /b 1
call :read_rating %~23 "Удобство сопровождения"
exit /b

:read_rating
choice /c 12345 /n /m "%~2 [1–5]: "
set "rating=!errorlevel!"
if !rating! lss 1 exit /b 1
if !rating! gtr 5 exit /b 1
set "%~1=!rating!"
exit /b 0

:add_winner
if defined winner (
    set "winner=!winner!, %~1"
) else (
    set "winner=%~1"
)
set /a winners+=1
exit /b 0

:row
set "column_name=%~1                        "
set "column_weight=   %~2"
set "column_fastapi=      %~3"
set "column_django=     %~4"
set "column_flask=    %~5"
echo !column_name:~0,24! ^| !column_weight:~-3! ^| !column_fastapi:~-7! ^| !column_django:~-6! ^| !column_flask:~-5!
exit /b 0

:cancelled
endlocal & exit /b 1
```

</details>

## 4. Интеграция и итоговый отчёт

Главное меню позволяет вызвать каждый модуль отдельно или запустить все три по очереди. Пункт **4** передаёт управление через `call`. Каждый модуль возвращает результат через переменную окружения. Система выводит собранный отчёт на экран и сохраняет его в [report.txt](report.txt) в кодировке UTF-8.

![Главное меню системы](screenshots/menu.png)

![Завершение последовательного запуска и итоговый отчёт](screenshots/full-run.png)

Снимки получены из буфера консоли Windows во время выполнения BAT-файлов. На последнем показан весь вывод после выбора пункта **4**.

```text
=== Итоговый отчёт системы ===
Вариант 6. Выбор фреймворка для REST API
Рекомендация по выбору технологии: FastAPI
Уровень ревьюера: Senior
Победитель сравнительного анализа: FastAPI
```

При прохождении мне было удобно видеть объяснение сразу после каждого ответа. В сравнительном модуле таблица позволила вручную сверить результат FastAPI: 50 × 5 + 30 × 4 + 20 × 5 = 470. Совпадение рекомендации первого модуля и победителя WSM получилось при выбранных ответах, весах и оценках. При смене приоритетов эти результаты могут разойтись.

<details>
<summary>Листинг lab_system.bat</summary>

```bat
@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
set "errorlevel="

:menu
cls
echo ====================================================
echo    СИСТЕМА МОДЕЛИРОВАНИЯ ПРОЦЕССОВ РАЗРАБОТКИ ПО
echo ====================================================
echo Вариант 6. Выбор фреймворка для REST API
echo.
echo 1. Модуль выбора технологий
echo 2. Модуль инспекции кода
echo 3. Модуль сравнительного анализа
echo 4. Запустить все модули последовательно
echo 5. Выход
choice /c 12345 /n /m "Ваш выбор [1–5]: "
set "menu_choice=%errorlevel%"
if %menu_choice% equ 5 exit /b 0
if %menu_choice% equ 4 goto run_all
if %menu_choice% lss 1 exit /b 1
if %menu_choice% gtr 5 exit /b 1
cls
call "%~dp0chapter%menu_choice%.bat"
if errorlevel 1 goto interrupted
goto menu

:run_all
cls
rem Обнуляем результаты перед новым прогоном и выходим из него при отмене модуля.
set "LAB_RECOMMENDATION="
set "LAB_REVIEWER="
set "LAB_WINNER="
call "%~dp0chapter1.bat" --no-pause
if errorlevel 1 goto interrupted
echo.
call "%~dp0chapter2.bat" --no-pause
if errorlevel 1 goto interrupted
echo.
call "%~dp0chapter3.bat" --no-pause
if errorlevel 1 goto interrupted
if not defined LAB_RECOMMENDATION goto interrupted
if not defined LAB_REVIEWER goto interrupted
if not defined LAB_WINNER goto interrupted

rem Один вывод отчёта используется для консоли и UTF-8 файла рядом с BAT.
echo.
call :print_report
call :print_report > "%~dp0report.txt"
if errorlevel 1 (
    echo Не удалось сохранить report.txt.
) else (
    echo Отчёт сохранён в report.txt.
)
pause
goto menu

:print_report
echo === Итоговый отчёт системы ===
echo Вариант 6. Выбор фреймворка для REST API
echo Рекомендация по выбору технологии: %LAB_RECOMMENDATION%
echo Уровень ревьюера: %LAB_REVIEWER%
echo Победитель сравнительного анализа: %LAB_WINNER%
exit /b 0

:interrupted
echo.
echo Прохождение прервано.
pause
goto menu
```

</details>
