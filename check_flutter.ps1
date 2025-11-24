# Script kiem tra va hoan tat cai dat Flutter
Write-Host "Kiem tra Flutter..." -ForegroundColor Cyan

$flutterDir = "C:\src\flutter"
$flutterZip = "$env:TEMP\flutter_windows.zip"

# Kiem tra Flutter da duoc cai chua
if (Test-Path "$flutterDir\bin\flutter.bat") {
    Write-Host "[SUCCESS] Flutter da duoc cai dat tai: $flutterDir" -ForegroundColor Green
    Write-Host ""
    Write-Host "Dang kiem tra phien ban..." -ForegroundColor Yellow
    & "$flutterDir\bin\flutter.bat" --version
    Write-Host ""
    Write-Host "De su dung Flutter trong terminal hien tai:" -ForegroundColor Yellow
    Write-Host "  `$env:Path += ';$flutterDir\bin'" -ForegroundColor White
    Write-Host ""
    Write-Host "Hoac dong va mo lai terminal/PowerShell" -ForegroundColor Yellow
    exit 0
}

# Kiem tra file zip
if (Test-Path $flutterZip) {
    $fileSize = (Get-Item $flutterZip).Length / 1MB
    Write-Host "[INFO] File zip ton tai: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Yellow
    
    # Thu giai nen
    Write-Host "[INFO] Dang giai nen..." -ForegroundColor Yellow
    try {
        if (-not (Test-Path "C:\src")) {
            New-Item -ItemType Directory -Path "C:\src" -Force | Out-Null
        }
        
        # Doi mot chut de dam bao file khong bi lock
        Start-Sleep -Seconds 2
        
        Expand-Archive -Path $flutterZip -DestinationPath "C:\src" -Force -ErrorAction Stop
        Write-Host "[SUCCESS] Da giai nen xong!" -ForegroundColor Green
        
        # Xoa file zip
        Remove-Item $flutterZip -Force -ErrorAction SilentlyContinue
        
        # Them vao PATH
        $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
        if ($currentPath -notlike "*$flutterDir\bin*") {
            [Environment]::SetEnvironmentVariable("Path", "$currentPath;$flutterDir\bin", "User")
            $env:Path += ";$flutterDir\bin"
            Write-Host "[SUCCESS] Da them Flutter vao PATH!" -ForegroundColor Green
        }
        
        Write-Host ""
        Write-Host "[INFO] Dang chay flutter doctor..." -ForegroundColor Yellow
        & "$flutterDir\bin\flutter.bat" doctor
        
    } catch {
        Write-Host "[ERROR] Loi khi giai nen: $_" -ForegroundColor Red
        Write-Host "[INFO] Vui long thu lai sau hoi phut" -ForegroundColor Yellow
    }
} else {
    Write-Host "[INFO] File zip chua duoc tai xuong" -ForegroundColor Yellow
    Write-Host "[INFO] Chay lai script install_flutter.ps1" -ForegroundColor Yellow
}


