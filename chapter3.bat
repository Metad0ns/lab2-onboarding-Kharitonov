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
