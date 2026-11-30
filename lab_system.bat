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
