@echo off
cd /d "%~dp0"
echo running... > test_output.txt
call flutter test > test_output.txt 2>&1
echo EXIT CODE %ERRORLEVEL% >> test_output.txt
