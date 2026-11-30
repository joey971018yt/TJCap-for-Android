#Requires -Version 5.1
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[Info] Requesting Administrator privileges..." -ForegroundColor Green
    $argList = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    Start-Process powershell.exe -Verb RunAs -ArgumentList $argList
    exit 0
}

Set-Location -LiteralPath $PSScriptRoot

Write-Host "=============================================================" -ForegroundColor Green
Write-Host "  TJCap for Android v1.0.2 一鍵安裝、修復與舊版過濾層清理程式" -ForegroundColor Green
Write-Host "=============================================================" -ForegroundColor Green

if (-not (Test-Path ".\android_vcam_driver_setup.exe") -or -not (Test-Path ".\android_vcam_dshow.dll")) {
    Write-Host "[錯誤] 找不到 android_vcam_driver_setup.exe 或 android_vcam_dshow.dll，請確認檔案完整解壓縮於同一目錄！" -ForegroundColor Red
    Read-Host "按 Enter 鍵離開"
    exit 1
}

foreach ($procName in @("TJCap for Android", "android_vcam_gui", "android_vcam_host")) {
    $p = Get-Process -Name $procName -ErrorAction SilentlyContinue
    if ($p) {
        Stop-Process -Name $procName -Force -ErrorAction SilentlyContinue
    }
}
Start-Sleep -Milliseconds 300

& ".\android_vcam_driver_setup.exe" --install
$exitCode = $LASTEXITCODE

Write-Host ""
if ($exitCode -eq 0) {
    Write-Host "[完成] TJCap for Android 視訊與音訊虛擬擷取卡安裝成功（零核心過濾層安全模式）！" -ForegroundColor Green
    Write-Host "  1. 開啟圖形介面：雙擊 'TJCap for Android.exe'" -ForegroundColor White
    Write-Host "  2. 開啟 OBS / Discord / Zoom 選取 'TJCap for Android (Video)' 與 'TJCap for Android (Audio)'" -ForegroundColor White
} elseif ($exitCode -eq 2) {
    Write-Host "[完成] 已註冊虛擬擷取卡，並自動清除舊版殘留的 libusb0 USB 過濾層！" -ForegroundColor Green
    Write-Host "[重要] 請現在「先拔除手機 USB 線，並重新啟動電腦一次」，讓 Windows 徹底卸載舊版驅動後即可正常熱插拔使用！" -ForegroundColor Cyan
} else {
    Write-Host "[警告] 安裝程式回傳代碼 $exitCode，請檢查上方訊息。" -ForegroundColor Yellow
}

Write-Host ""
Read-Host "按 Enter 鍵關閉視窗"
