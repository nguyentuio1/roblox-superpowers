@echo off
setlocal enabledelayedexpansion
set fail=0

echo ^-^> gitleaks (pushed commits)...
where gitleaks >nul 2>nul || (echo   WARN gitleaks not installed & goto tests)
for /f "tokens=1,2,3,4" %%A in ('type con') do (
    if "%%B"=="0000000000000000000000000000000000000000" (
        rem deletion, skip
    ) else if "%%D"=="0000000000000000000000000000000000000000" (
        gitleaks detect --log-opts="%%B" --redact --no-banner || set fail=1
    ) else (
        gitleaks detect --log-opts="%%D..%%B" --redact --no-banner || set fail=1
    )
)

:tests
echo ^-^> Lune tests...
where lune >nul 2>nul && (lune run tests\run-all.luau || set fail=1)

if !fail! neq 0 (
    echo.
    echo [FAILED] pre-push.
    exit /b 1
)
echo [OK] pre-push checks passed
