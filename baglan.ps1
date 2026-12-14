param(
    [string]$Url = "",
    [string]$Token = "",
    [string]$Model = ""
)

$ErrorActionPreference = "Stop"
$ConfigPath = Join-Path $PSScriptRoot ".qwen4_colab_config.json"

if ((-not $Url -or -not $Token) -and (Test-Path $ConfigPath)) {
    $saved = Get-Content $ConfigPath -Raw | ConvertFrom-Json
    if (-not $Url) { $Url = $saved.url }
    if (-not $Token) { $Token = $saved.token }
    if (-not $Model) { $Model = $saved.model }
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Yazilimci Dervis | Qwen4-35B + Claude Code (Colab)" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$inUrl = Read-Host "Colab Tunnel URL (Enter = mevcut: $Url)"
if ($inUrl) { $Url = $inUrl.Trim().TrimEnd("/") }

$inTok = Read-Host "Colab API Token  (Enter = mevcut)"
if ($inTok) { $Token = $inTok.Trim() }

if (-not $Url -or -not $Token) {
    Write-Host "Hata: Tunnel URL ve API Token zorunludur." -ForegroundColor Red
    exit 1
}

try {
    $status = Invoke-RestMethod -Uri "$Url/api/status" -Headers @{ "x-api-key" = $Token } -TimeoutSec 12
    if (-not $Model) { $Model = $status.model }
    Write-Host "[OK] Baglandi | GPU: $($status.gpu) ($($status.vram_gb) GB) | Model: $Model" -ForegroundColor Green
} catch {
    Write-Host "[HATA] Sunucuya ulasilamadi: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

@{ url = $Url; token = $Token; model = $Model } | ConvertTo-Json | Set-Content -Path $ConfigPath -Encoding UTF8

$SettingsPath = Join-Path $PSScriptRoot ".claude_qwen4_settings.json"
@{
    env = @{
        ANTHROPIC_BASE_URL = $Url
        ANTHROPIC_AUTH_TOKEN = $Token
        ANTHROPIC_API_KEY = ""
        ANTHROPIC_DEFAULT_OPUS_MODEL = $Model
        ANTHROPIC_DEFAULT_SONNET_MODEL = $Model
        ANTHROPIC_DEFAULT_HAIKU_MODEL = $Model
        CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1"
    }
} | ConvertTo-Json -Depth 4 | Set-Content -Path $SettingsPath -Encoding UTF8

$env:ANTHROPIC_BASE_URL = $Url
$env:ANTHROPIC_AUTH_TOKEN = $Token
$env:ANTHROPIC_API_KEY = ""
$env:CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1"

Write-Host "`nClaude Code baslatiliyor (Model: $Model)..." -ForegroundColor Yellow
claude --settings $SettingsPath --model $Model
