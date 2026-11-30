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
