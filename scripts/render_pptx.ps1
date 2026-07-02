# Render a saved PPT/PPTX through LibreOffice and optionally Poppler.
#Requires -Version 5.1

param(
    [Parameter(Mandatory = $true)]
    [string]$InputPath,

    [Parameter(Mandatory = $true)]
    [string]$OutputDir,

    [int]$Dpi = 160,

    [switch]$KeepPdfOnly
)

$ErrorActionPreference = "Stop"

function Refresh-Path {
    $machine = [System.Environment]::GetEnvironmentVariable("Path", "Machine")
    $user = [System.Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = "$machine;$user"
}

function Find-CommandPath([string]$Name) {
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

function Find-PopplerTool([string]$Name) {
    $cmd = Find-CommandPath $Name
    if ($cmd) { return $cmd }

    $candidates = @(
        "C:\Program Files\poppler\Library\bin\$Name.exe",
        "C:\Program Files\poppler\bin\$Name.exe",
        "C:\Program Files (x86)\poppler\bin\$Name.exe"
    )
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }

    $wingetRoot = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages"
    if (Test-Path -LiteralPath $wingetRoot) {
        $found = Get-ChildItem -Path $wingetRoot -Recurse -Filter "$Name.exe" -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match "Poppler|poppler" } |
            Select-Object -First 1
        if ($found) { return $found.FullName }
    }
    return $null
}

function Find-Soffice {
    $cmd = Find-CommandPath "soffice"
    if ($cmd) { return $cmd }
    $candidates = @(
        "C:\Program Files\LibreOffice\program\soffice.com",
        "C:\Program Files\LibreOffice\program\soffice.exe",
        "C:\Program Files (x86)\LibreOffice\program\soffice.com",
        "C:\Program Files (x86)\LibreOffice\program\soffice.exe"
    )
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }
    return $null
}

function Get-PptxSlideCount([string]$Path) {
    try {
        Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
        $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
        try {
            return ($zip.Entries | Where-Object { $_.FullName -match '^ppt/slides/slide\d+\.xml$' }).Count
        } finally {
            $zip.Dispose()
        }
    } catch {
        return $null
    }
}

Refresh-Path

$input = Resolve-Path -LiteralPath $InputPath -ErrorAction Stop
$extension = [System.IO.Path]::GetExtension($input.Path).ToLowerInvariant()
if ($extension -notin @(".pptx", ".ppt")) {
    throw "Input must be .pptx or .ppt: $($input.Path)"
}

$outDir = if (Test-Path -LiteralPath $OutputDir) {
    (Resolve-Path -LiteralPath $OutputDir).Path
} else {
    New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
    (Resolve-Path -LiteralPath $OutputDir).Path
}

$soffice = Find-Soffice
if (-not $soffice) {
    throw "LibreOffice soffice not found. Install LibreOffice or add soffice to PATH."
}

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($input.Path)
$pdfPath = Join-Path $outDir "$baseName.pdf"
if (Test-Path -LiteralPath $pdfPath) {
    Remove-Item -LiteralPath $pdfPath -Force
}

Write-Host "Rendering PPTX to PDF with LibreOffice..."
$oldPreference = $ErrorActionPreference
$ErrorActionPreference = "Continue"
try {
    $convertOutput = & $soffice --headless --convert-to pdf --outdir $outDir $input.Path 2>&1
    $convertExit = $LASTEXITCODE
} finally {
    $ErrorActionPreference = $oldPreference
}

if ($convertExit -ne 0) {
    throw "LibreOffice conversion failed: $($convertOutput -join ' ')"
}
if (-not (Test-Path -LiteralPath $pdfPath)) {
    $foundPdf = Get-ChildItem -LiteralPath $outDir -Filter "*.pdf" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($foundPdf) {
        $pdfPath = $foundPdf.FullName
    } else {
        throw "LibreOffice conversion did not produce a PDF in $outDir"
    }
}

$pngDir = Join-Path $outDir "png"
$pngFiles = @()
$pdftoppm = Find-PopplerTool "pdftoppm"

if (-not $KeepPdfOnly -and $pdftoppm) {
    if (Test-Path -LiteralPath $pngDir) {
        Remove-Item -LiteralPath $pngDir -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $pngDir | Out-Null
    $prefix = Join-Path $pngDir "slide"

    Write-Host "Rendering PDF pages to PNG..."
    $renderOutput = & $pdftoppm -png -r $Dpi $pdfPath $prefix 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "pdftoppm failed: $($renderOutput -join ' ')"
    }
    $pngFiles = @(Get-ChildItem -LiteralPath $pngDir -Filter "*.png" | Sort-Object Name | ForEach-Object { $_.FullName })
} elseif (-not $pdftoppm) {
    Write-Warning "pdftoppm not found; PNG previews were not generated."
}

$summaryPath = Join-Path $outDir "qa-summary.json"
$summary = [ordered]@{
    input = $input.Path
    output_dir = $outDir
    pdf = $pdfPath
    png_dir = if ($pngFiles.Count -gt 0) { $pngDir } else { $null }
    png_count = $pngFiles.Count
    slide_count_from_package = if ($extension -eq ".pptx") { Get-PptxSlideCount $input.Path } else { $null }
    soffice = $soffice
    pdftoppm = $pdftoppm
    dpi = $Dpi
    created_at = (Get-Date).ToString("o")
}

$summary | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $summaryPath -Encoding UTF8

Write-Host "PDF: $pdfPath"
if ($pngFiles.Count -gt 0) {
    Write-Host "PNG previews: $pngDir ($($pngFiles.Count) files)"
}
Write-Host "Summary: $summaryPath"
