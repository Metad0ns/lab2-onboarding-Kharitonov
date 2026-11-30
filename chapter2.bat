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
