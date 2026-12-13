@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
echo === Shift Discs: автосборка мода для Minecraft 1.21.11 ===

rem --- 1. Java 21 ---
where javac >nul 2>nul
if errorlevel 1 (
  echo Java JDK не найдена. Ставлю Temurin 21 через winget...
  winget install -e --id EclipseAdoptium.Temurin.21.JDK --accept-source-agreements --accept-package-agreements
  echo.
  echo JDK установлена. ЗАКРОЙ это окно и запусти build.bat ещё раз.
  pause
  exit /b
)

rem --- 2. Gradle (скачивается рядом, ничего в систему не ставится) ---
set GRADLE_VER=9.2.1
if not exist ".gradle-local\gradle-%GRADLE_VER%\bin\gradle.bat" (
  echo Скачиваю Gradle %GRADLE_VER%...
  mkdir .gradle-local 2>nul
  powershell -NoProfile -Command "Invoke-WebRequest https://services.gradle.org/distributions/gradle-%GRADLE_VER%-bin.zip -OutFile .gradle-local\gradle.zip"
  powershell -NoProfile -Command "Expand-Archive -Force .gradle-local\gradle.zip .gradle-local"
)

rem --- 3. Сборка ---
call ".gradle-local\gradle-%GRADLE_VER%\bin\gradle.bat" build
if errorlevel 1 (
  echo.
  echo СБОРКА НЕ УДАЛАСЬ. Сфотографируй/скопируй красный текст выше и отправь Claude.
  pause
  exit /b 1
)

echo.
echo ГОТОВО! Файл мода: build\libs\shiftdiscs-1.3.0.jar
echo (файл с "-sources" в названии не нужен)
start "" "build\libs"
pause
