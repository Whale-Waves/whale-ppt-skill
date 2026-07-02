# whale-pptx environment check for Windows PowerShell.
#Requires -Version 5.1

param(
    [switch]$Help
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $PSCommandPath
$SkillDir = Split-Path -Parent $ScriptDir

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

function Find-Python {
    $py = Find-CommandPath "py"
    if ($py) {
        $py311 = & $py -3.11 -c "import sys; print(sys.executable)" 2>$null
        if ($LASTEXITCODE -eq 0 -and $py311) { return ($py311 -join "").Trim() }
    }

    $cmd = Find-CommandPath "python"
    if ($cmd) { return $cmd }

    return $null
}

function Test-PythonModule([string]$PythonPath, [string]$ModuleName) {
    & $PythonPath -c "import importlib.util,sys; sys.exit(0 if importlib.util.find_spec('$ModuleName') else 2)" 2>$null
    return $LASTEXITCODE -eq 0
}

function Test-PptxGenJs {
    $nodePaths = @(
        (Join-Path $SkillDir "node_modules"),
        (& npm root -g 2>$null)
    ) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }

    $nodePathValue = ($nodePaths -join ";")
    $script = "try{require('pptxgenjs');console.log(require.resolve('pptxgenjs'));process.exit(0)}catch(e){process.exit(2)}"

    if ($nodePathValue) {
        $oldNodePath = $env:NODE_PATH
        try {
            $env:NODE_PATH = if ($oldNodePath) { "$nodePathValue;$oldNodePath" } else { $nodePathValue }
            $out = & node -e $script 2>$null
            if ($LASTEXITCODE -eq 0) { return ($out -join " ") }
        } finally {
            $env:NODE_PATH = $oldNodePath
        }
    }

    $out = & node -e $script 2>$null
    if ($LASTEXITCODE -eq 0) { return ($out -join " ") }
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

function Write-Check([string]$Status, [string]$Name, [string]$Message) {
    $color = if ($Status -eq "OK") { "Green" } elseif ($Status -eq "WARN") { "Yellow" } else { "Red" }
    Write-Host ("[{0}] {1,-12} {2}" -f $Status, $Name, $Message) -ForegroundColor $color
}

if ($Help) {
    Write-Host "Usage: powershell -ExecutionPolicy Bypass -File scripts\env_check.ps1"
    exit 0
}

Refresh-Path

$requiredMissing = 0
$warnings = 0

Write-Host "=== whale-pptx Environment Check ==="

$python = Find-Python
if ($python) {
    $version = (& $python --version 2>&1) -join " "
    Write-Check "OK" "python" $version
} else {
    Write-Check "WARN" "python" "not found; markitdown and helper scripts unavailable"
    $warnings++
}

$node = Find-CommandPath "node"
if ($node) {
    $version = (& $node --version 2>&1) -join " "
    Write-Check "OK" "node" $version
} else {
    Write-Check "WARN" "node" "not found; PptxGenJS generation unavailable"
    $warnings++
}

if ($node) {
    $pptxgen = Test-PptxGenJs
    if ($pptxgen) {
        Write-Check "OK" "pptxgenjs" $pptxgen
    } else {
        Write-Check "WARN" "pptxgenjs" "not resolvable from current directory, skill node_modules, or global npm root"
        $warnings++
    }
}

if ($python) {
    if (Test-PythonModule $python "markitdown") {
        Write-Check "OK" "markitdown" "installed"
    } else {
        Write-Check "WARN" "markitdown" "not installed; text extraction may need XML fallback"
        $warnings++
    }
}

$soffice = Find-Soffice
if ($soffice) {
    $version = (& $soffice --version 2>&1) -join " "
    Write-Check "OK" "soffice" $version
} else {
    Write-Check "FAIL" "soffice" "not found; saved-PPTX render QA unavailable"
    $requiredMissing++
}

$pdftoppm = Find-PopplerTool "pdftoppm"
if ($pdftoppm) {
    $oldPreference = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $version = (& $pdftoppm -v 2>&1 | Select-Object -First 1) -join " "
    } finally {
        $ErrorActionPreference = $oldPreference
    }
    Write-Check "OK" "pdftoppm" $version
} else {
    Write-Check "WARN" "pdftoppm" "not found; PDF export works but PNG slide renders unavailable"
    $warnings++
}

Write-Host ""
if ($requiredMissing -eq 0) {
    if ($warnings -gt 0) {
        Write-Host "Status: READY with $warnings warning(s)" -ForegroundColor Yellow
    } else {
        Write-Host "Status: READY" -ForegroundColor Green
    }
    exit 0
}

Write-Host "Status: NOT READY" -ForegroundColor Red
exit 1
