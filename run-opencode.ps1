# запуск в терминале из папки проекта: .\run-opencode.ps1
$envFile = Join-Path $PSScriptRoot ".env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^\s*([^#=]+?)\s*=\s*(.*)$') {
            Set-Item -Path "Env:$($matches[1])" -Value $matches[2].Trim()
        }
    }
    Write-Host "Загружены переменные из .env" -ForegroundColor Green
} else {
    Write-Host ".env не найден: $envFile" -ForegroundColor Yellow
}
opencode @args