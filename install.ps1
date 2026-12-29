
$ErrorActionPreference = 'Stop'

Write-Host "`n=== Entobi Geany Kurulumu ===" -ForegroundColor Cyan

# Paket ve Geany yapılandırma yolları
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Cfg = Join-Path $env:APPDATA 'geany'
$Defs = Join-Path $Cfg 'filedefs'
$LspDir = Join-Path $Cfg 'plugins\lsp'

# Entobi derleyicisini bul
$Entobi = Get-Command entobi -ErrorAction SilentlyContinue

if (-not $Entobi) {
    Write-Host "HATA: Entobi komutu bulunamadı." -ForegroundColor Red
    Write-Host "Entobi derleyicisini kurun ve PATH değişkenine ekleyin."
    exit 1
}

$EntobiPath = $Entobi.Source

Write-Host "Entobi: $EntobiPath"

# Geany kontrolü
$Geany = Get-Command geany -ErrorAction SilentlyContinue

if ($Geany) {
    Write-Host "Geany: bulundu"
}
else {
    Write-Warning "Geany komutu PATH üzerinde bulunamadı."
    Write-Warning "Kurulum dosyaları yine de hazırlanacak."
}

# Yedekleme
function Backup-File($Path) {
    if (Test-Path $Path) {
        Copy-Item $Path "$Path.bak" -Force
    }
}

# INI bölümlerini güncelle

function Update-IniSection($Path, $Section, $Content, $PreserveUnknown = $false) {
    if (Test-Path $Path) {
        $Text = Get-Content -Raw -Encoding UTF8 $Path
        Backup-File $Path
    }
    else {
        $Text = ''
    }

    $Lines = @($Text -split '\r?\n')
    $Managed = @{}

    foreach ($Line in ($Content -split '\r?\n')) {
        if ($Line -match '^\s*([^#;][^=]*)=') {
            $Managed[$Matches[1].Trim()] = $true
        }
    }

    # Mevcut Entobi bölümlerindeki özel ayarları topla.
    $Preserved = @()

    if ($PreserveUnknown) {
        $InsideTarget = $false

        foreach ($Line in $Lines) {
            if ($Line -match '^\s*\[([^\]]+)\]\s*$') {
                $InsideTarget = ($Matches[1] -eq $Section)
                continue
            }

            if (-not $InsideTarget) {
                continue
            }

            $Trimmed = $Line.Trim()

            if (-not $Trimmed) {
                continue
            }

            if ($Trimmed.StartsWith('#') -or $Trimmed.StartsWith(';')) {
                $Preserved += $Line
                continue
            }

            if ($Trimmed -match '^([^=]+)=') {
                $Key = $Matches[1].Trim()

                if (-not $Managed.ContainsKey($Key)) {
                    $Preserved += $Line
                }
            }
            else {
                $Preserved += $Line
            }
        }
    }

    # Yeni bölümün içeriğini oluştur.
    $NewSection = @("[$Section]")

    if ($Preserved.Count -gt 0) {
        $NewSection += $Preserved
    }

    $NewSection += @($Content -split '\r?\n')

    # Dosyayı yeniden oluştur.
    $Output = @()
    $Inserted = $false
    $SkipTarget = $false

    foreach ($Line in $Lines) {
        if ($Line -match '^\s*\[([^\]]+)\]\s*$') {
            $CurrentSection = $Matches[1]
            $SkipTarget = ($CurrentSection -eq $Section)

            if ($SkipTarget) {
                if (-not $Inserted) {
                    $Output += $NewSection
                    $Inserted = $true
                }

                continue
            }
            else {
                $SkipTarget = $false
            }
        }

        if (-not $SkipTarget) {
            $Output += $Line
        }
    }

    # Bölüm daha önce yoksa dosyanın sonuna ekle.
    if (-not $Inserted) {
        $Output += ''
        $Output += $NewSection
    }

    $Parent = Split-Path -Parent $Path
    New-Item -ItemType Directory -Force -Path $Parent | Out-Null

    Set-Content -Path $Path -Value ($Output -join "`r`n") -Encoding UTF8
}


# Geany dosya türünü kur
New-Item -ItemType Directory -Force -Path $Defs | Out-Null

Copy-Item `
    (Join-Path $Root 'filedefs\filetypes.Entobi.conf') `
    $Defs -Force

# Dosya uzantısı yapılandırması
$Ext = Join-Path $Cfg 'filetype_extensions.conf'

if (-not (Test-Path $Ext)) {
    "[Extensions]`r`n`r`n[Groups]`r`n" |
        Set-Content -Encoding UTF8 $Ext
}

$ExtText = Get-Content -Raw -Encoding UTF8 $Ext
Backup-File $Ext

if ($ExtText -notmatch '(?m)^Entobi=') {
    $ExtText = [regex]::Replace(
        $ExtText,
        '(?m)^\[Extensions\]\s*$',
        "[Extensions]`r`nEntobi=*.ent;",
        1
    )
}

$Group = [regex]::Match($ExtText, '(?m)^Programming=(.*)$')

if ($Group.Success) {
    $Values = @(
        $Group.Groups[1].Value -split ';' |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ }
    )

    if ($Values -notcontains 'Entobi') {
        $Values += 'Entobi'
    }

    $NewGroup = 'Programming=' + ($Values -join ';') + ';'

    $ExtText = [regex]::Replace(
        $ExtText,
        '(?m)^Programming=.*$',
        $NewGroup,
        1
    )
}
else {
    $ExtText = [regex]::Replace(
        $ExtText,
        '(?m)^\[Groups\]\s*$',
        "[Groups]`r`nProgramming=Entobi;",
        1
    )
}

Set-Content -Path $Ext -Value $ExtText.TrimEnd() -Encoding UTF8

# Snippets yapılandırması
$Snip = Join-Path $Cfg 'snippets.conf'
$SnippetContent = Get-Content (Join-Path $Root 'snippets.conf') -Encoding UTF8 |
    Select-Object -Skip 3

Update-IniSection `
    $Snip `
    'Entobi' `
    ($SnippetContent -join "`r`n") `
    $true

# LSP yapılandırması
$Lsp = Join-Path $LspDir 'lsp.conf'

$LspContent = @"
cmd="$EntobiPath" sunucu
lang_id_mappings=entobi;*.ent
use_without_project=true
use_outside_project_dir=true
formatting_options={ "tabSize": 4, "insertSpaces": true }
"@

Update-IniSection $Lsp 'Entobi' $LspContent $true

Write-Host "`nLSP yapılandırması güncellendi."
Write-Host "Geany dosyaları güncellendi."

Write-Host "`n=== Kurulum tamamlandı ===" -ForegroundColor Green
Write-Host "Geany'yi tamamen kapatıp yeniden açın."
