# PowerShell build script for File Encryption/Decryption project
Write-Host "Building File Encryption/Decryption project..." -ForegroundColor Green

# Clean previous build
$objectFiles = @(
    "main.o",
    "src/app/processes/ProcessManagement.o",
    "src/app/fileHandling/IO.o", 
    "src/app/fileHandling/ReadEnv.o",
    "src/app/encryptDecrypt/Cryption.o"
)

foreach ($file in $objectFiles) {
    if (Test-Path $file) {
        Remove-Item $file
        Write-Host "Removed $file" -ForegroundColor Yellow
    }
}

if (Test-Path "encrypt_decrypt.exe") {
    Remove-Item "encrypt_decrypt.exe"
    Write-Host "Removed encrypt_decrypt.exe" -ForegroundColor Yellow
}

# Compile flags
$cxxflags = "-std=c++17 -g -Wall -I. -Isrc/app/encryptDecrypt -Isrc/app/fileHandling -Isrc/app/processes"

# Compile source files
$sourceFiles = @(
    @{src="main.cpp"; obj="main.o"},
    @{src="src/app/processes/ProcessManagement.cpp"; obj="src/app/processes/ProcessManagement.o"},
    @{src="src/app/fileHandling/IO.cpp"; obj="src/app/fileHandling/IO.o"},
    @{src="src/app/fileHandling/ReadEnv.cpp"; obj="src/app/fileHandling/ReadEnv.o"},
    @{src="src/app/encryptDecrypt/Cryption.cpp"; obj="src/app/encryptDecrypt/Cryption.o"}
)

foreach ($file in $sourceFiles) {
    Write-Host "Compiling $($file.src)..." -ForegroundColor Cyan
    $result = Start-Process -FilePath "g++" -ArgumentList "$cxxflags -c $($file.src) -o $($file.obj)" -Wait -PassThru -NoNewWindow
    if ($result.ExitCode -ne 0) {
        Write-Host "Error compiling $($file.src)" -ForegroundColor Red
        exit 1
    }
}

# Link executable
Write-Host "Linking executable..." -ForegroundColor Cyan
$objFiles = ($objectFiles -join " ")
$result = Start-Process -FilePath "g++" -ArgumentList "$cxxflags $objFiles -o encrypt_decrypt.exe" -Wait -PassThru -NoNewWindow

if ($result.ExitCode -eq 0) {
    Write-Host "Build successful! You can now run: .\encrypt_decrypt.exe" -ForegroundColor Green
} else {
    Write-Host "Build failed!" -ForegroundColor Red
    exit 1
}
