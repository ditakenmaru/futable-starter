@echo off
chcp 65001 >nul
rem Futable の GAS を入れる（docs/gas-deploy.md の B）。デスクトップなどにコピーしてダブルクリック。
rem リポジトリの場所が違う時は、下の %USERPROFILE%\Documents\futable を書き換える。
set REPO=%USERPROFILE%\Documents\futable
set BASH="C:\Program Files\Git\bin\bash.exe"
if not exist %BASH% (
  echo Git Bash が見つかりません。Git を入れてください（winget install Git.Git）
  pause
  exit /b 1
)
%BASH% -lc "cd \"$(cygpath '%REPO%')\" && ./tools/gas-deploy.sh"
pause
