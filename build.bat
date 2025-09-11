@echo off
echo Building File Encryption/Decryption project...

REM Clean previous build
if exist main.o del main.o
if exist src\app\processes\ProcessManagement.o del src\app\processes\ProcessManagement.o
if exist src\app\fileHandling\IO.o del src\app\fileHandling\IO.o
if exist src\app\fileHandling\ReadEnv.o del src\app\fileHandling\ReadEnv.o
if exist src\app\encryptDecrypt\Cryption.o del src\app\encryptDecrypt\Cryption.o
if exist encrypt_decrypt.exe del encrypt_decrypt.exe

REM Compile source files
echo Compiling main.cpp...
g++ -std=c++17 -g -Wall -I. -Isrc/app/encryptDecrypt -Isrc/app/fileHandling -Isrc/app/processes -c main.cpp -o main.o
if errorlevel 1 goto error

echo Compiling ProcessManagement.cpp...
g++ -std=c++17 -g -Wall -I. -Isrc/app/encryptDecrypt -Isrc/app/fileHandling -Isrc/app/processes -c src/app/processes/ProcessManagement.cpp -o src/app/processes/ProcessManagement.o
if errorlevel 1 goto error

echo Compiling IO.cpp...
g++ -std=c++17 -g -Wall -I. -Isrc/app/encryptDecrypt -Isrc/app/fileHandling -Isrc/app/processes -c src/app/fileHandling/IO.cpp -o src/app/fileHandling/IO.o
if errorlevel 1 goto error

echo Compiling ReadEnv.cpp...
g++ -std=c++17 -g -Wall -I. -Isrc/app/encryptDecrypt -Isrc/app/fileHandling -Isrc/app/processes -c src/app/fileHandling/ReadEnv.cpp -o src/app/fileHandling/ReadEnv.o
if errorlevel 1 goto error

echo Compiling Cryption.cpp...
g++ -std=c++17 -g -Wall -I. -Isrc/app/encryptDecrypt -Isrc/app/fileHandling -Isrc/app/processes -c src/app/encryptDecrypt/Cryption.cpp -o src/app/encryptDecrypt/Cryption.o
if errorlevel 1 goto error

REM Link executable
echo Linking executable...
g++ -std=c++17 -g -Wall main.o src/app/processes/ProcessManagement.o src/app/fileHandling/IO.o src/app/fileHandling/ReadEnv.o src/app/encryptDecrypt/Cryption.o -o encrypt_decrypt.exe
if errorlevel 1 goto error

echo Build successful! You can now run: encrypt_decrypt.exe
goto end

:error
echo Build failed!
exit /b 1

:end
