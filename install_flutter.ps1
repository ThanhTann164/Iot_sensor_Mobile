# Script cài đặt Flutter SDK cho Windows
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CÀI ĐẶT FLUTTER SDK" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Kiểm tra quyền admin
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "[WARNING] Không có quyền admin. Một số bước có thể cần quyền admin." -ForegroundColor Yellow
    Write-Host ""
}

# Thư mục cài đặt Flutter
$flutterDir = "C:\src\flutter"
$flutterZip = "$env:TEMP\flutter_windows.zip"
$flutterUrl = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.24.5-stable.zip"

# Kiểm tra xem Flutter đã được cài chưa
if (Test-Path "$flutterDir\bin\flutter.bat") {
    Write-Host "[INFO] Flutter đã được cài đặt tại: $flutterDir" -ForegroundColor Green
    Write-Host "[INFO] Đang kiểm tra phiên bản..." -ForegroundColor Yellow
    & "$flutterDir\bin\flutter.bat" --version
    Write-Host ""
    Write-Host "[SUCCESS] Flutter đã sẵn sàng!" -ForegroundColor Green
    Write-Host "[INFO] Thêm vào PATH: $flutterDir\bin" -ForegroundColor Yellow
    exit 0
}

Write-Host "[STEP 1] Tạo thư mục cài đặt..." -ForegroundColor Yellow
if (-not (Test-Path "C:\src")) {
    New-Item -ItemType Directory -Path "C:\src" -Force | Out-Null
}

Write-Host "[STEP 2] Đang tải Flutter SDK..." -ForegroundColor Yellow
Write-Host "URL: $flutterUrl" -ForegroundColor Gray
Write-Host "Lưu vào: $flutterZip" -ForegroundColor Gray
Write-Host ""
Write-Host "[WARNING] File này khá lớn (~1GB), vui lòng đợi..." -ForegroundColor Yellow
Write-Host ""

try {
    # Tải Flutter SDK
    Invoke-WebRequest -Uri $flutterUrl -OutFile $flutterZip -UseBasicParsing
    Write-Host "[SUCCESS] Đã tải xong Flutter SDK!" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "[STEP 3] Đang giải nén..." -ForegroundColor Yellow
    # Giải nén
    Expand-Archive -Path $flutterZip -DestinationPath "C:\src" -Force
    Write-Host "[SUCCESS] Đã giải nén xong!" -ForegroundColor Green
    Write-Host ""
    
    # Xóa file zip
    Remove-Item $flutterZip -Force
    Write-Host "[STEP 4] Đang thêm vào PATH..." -ForegroundColor Yellow
    
    # Thêm vào PATH cho session hiện tại
    $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($currentPath -notlike "*$flutterDir\bin*") {
        [Environment]::SetEnvironmentVariable("Path", "$currentPath;$flutterDir\bin", "User")
        $env:Path += ";$flutterDir\bin"
        Write-Host "[SUCCESS] Đã thêm Flutter vào PATH!" -ForegroundColor Green
    } else {
        Write-Host "[INFO] Flutter đã có trong PATH" -ForegroundColor Yellow
    }
    
    Write-Host ""
    Write-Host "[STEP 5] Đang kiểm tra cài đặt..." -ForegroundColor Yellow
    & "$flutterDir\bin\flutter.bat" doctor
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  CÀI ĐẶT HOÀN TẤT!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "[INFO] Để sử dụng Flutter, bạn cần:" -ForegroundColor Yellow
    Write-Host "  1. Đóng và mở lại terminal/PowerShell" -ForegroundColor White
    Write-Host "  2. Hoặc chạy: `$env:Path += ';$flutterDir\bin'" -ForegroundColor White
    Write-Host "  3. Chạy: flutter doctor" -ForegroundColor White
    Write-Host ""
    Write-Host "[INFO] Sau đó vào thư mục Flutter app và chạy:" -ForegroundColor Yellow
    Write-Host "  cd flutter_iot_app" -ForegroundColor White
    Write-Host "  flutter pub get" -ForegroundColor White
    Write-Host "  flutter run" -ForegroundColor White
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] Có lỗi xảy ra: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "[INFO] Bạn có thể cài đặt thủ công:" -ForegroundColor Yellow
    Write-Host "  1. Tải Flutter từ: https://docs.flutter.dev/get-started/install/windows" -ForegroundColor White
    Write-Host "  2. Giải nén vào C:\src\flutter" -ForegroundColor White
    Write-Host "  3. Thêm C:\src\flutter\bin vào PATH" -ForegroundColor White
    exit 1
}


