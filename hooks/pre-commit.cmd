@echo off
setlocal enabledelayedexpansion
set fail=0

echo ^-^> Selene...
where selene >nul 2>nul && (selene src tests || set fail=1) || echo   WARN selene not installed

echo ^-^> StyLua --check...
where stylua >nul 2>nul && (stylua --check src tests || set fail=1) || echo   WARN stylua not installed

echo ^-^> gitleaks (staged only)...
where gitleaks >nul 2>nul && (gitleaks protect --staged --redact || set fail=1) || echo   WARN gitleaks not installed

echo ^-^> strict-Luau scan...
for /r src %%f in (*.luau) do (
    set firstline=
    for /f "delims=" %%l in ('type "%%f" ^| more +0 ^| findstr /n "^" ^| findstr "^1:"') do set firstline=%%l
    echo !firstline! | findstr /c:"--!strict" >nul || (echo   FAIL %%f missing --!strict & set fail=1)
)

echo ^-^> Lune tests...
where lune >nul 2>nul && (lune run tests\run-all.luau || set fail=1) || echo   WARN lune not installed

if !fail! neq 0 (
    echo.
    echo [FAILED] pre-commit. Fix the issues, git add, and commit again.
    exit /b 1
)
echo [OK] pre-commit checks passed
