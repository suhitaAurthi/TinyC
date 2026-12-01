@echo off
bison -d tinyC.y
flex tinyC.l
gcc lex.yy.c tinyC.tab.c -o tinyc.exe -lm
tinyc.exe < input.txt > output.txt
type output.txt
pause
