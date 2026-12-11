# Open CV Template -- build commands for Windows PowerShell.
#   ./build.ps1               build everything (English + Dutch, CV + letter)
#   ./build.ps1 -Target en    English only
#   ./build.ps1 -Target nl    Dutch only
#   ./build.ps1 -Target check build, read the PDFs like an ATS does, check the content
#   ./build.ps1 -Target clean remove the build folder
param(
    [ValidateSet('all', 'en', 'nl', 'check', 'previews', 'clean')]
    [string]$Target = 'all'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$buildDir = Join-Path $root 'build'
$docs = @{
    'en' = @(@('cv', 'cv-en'), @('letter', 'letter-en'))
    'nl' = @(@('cv', 'cv-nl'), @('brief', 'brief-nl'))
}

function Assert-Command([string]$Name, [string]$Hint) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "'$Name' was not found in PATH. $Hint"
    }
}

function Build-Language([string]$Lang) {
    Assert-Command 'latexmk' 'Install TeX Live or MiKTeX (with latexmk and xelatex).'
    # latexmk reports progress on stderr; judge success by the exit code only.
    $ErrorActionPreference = 'Continue'
    $srcDir = Join-Path $root "src\$Lang"
    $outDir = Join-Path $buildDir $Lang
    New-Item -ItemType Directory -Force $outDir | Out-Null
    Push-Location $srcDir
    try {
        foreach ($doc in $docs[$Lang]) {
            latexmk -xelatex -interaction=nonstopmode -halt-on-error -file-line-error "-outdir=$outDir" "$($doc[0]).tex"
            if ($LASTEXITCODE -ne 0) { throw "LaTeX failed on src\$Lang\$($doc[0]).tex; see build\$Lang\$($doc[0]).log" }
            Copy-Item (Join-Path $outDir "$($doc[0]).pdf") (Join-Path $buildDir "$($doc[1]).pdf") -Force
        }
    }
    finally { Pop-Location }
}

function Get-Python {
    foreach ($cmd in 'python', 'py', 'python3') {
        if (Get-Command $cmd -ErrorAction SilentlyContinue) { return $cmd }
    }
    throw 'Python 3 was not found. Install it from python.org, then: pip install pdfminer.six pymupdf'
}

$pdfs = @('cv-en', 'letter-en', 'cv-nl', 'brief-nl') | ForEach-Object { Join-Path $buildDir "$_.pdf" }

switch ($Target) {
    'en' { Build-Language 'en' }
    'nl' { Build-Language 'nl' }
    'clean' {
        if (Test-Path $buildDir) { Remove-Item -Recurse -Force $buildDir }
        Write-Host 'Removed the build folder.'
    }
    'check' {
        Build-Language 'en'; Build-Language 'nl'
        $py = Get-Python
        $ErrorActionPreference = 'Continue'
        & $py (Join-Path $root 'tools\ats-check.py') @pdfs --write-text (Join-Path $buildDir 'text')
        $ats = $LASTEXITCODE
        & $py (Join-Path $root 'tools\cv-lint.py') (Join-Path $root 'src\en\cv.tex') (Join-Path $root 'src\nl\cv.tex')
        exit $ats
    }
    'previews' {
        Build-Language 'en'; Build-Language 'nl'
        Assert-Command 'pdftoppm' 'It ships with TeX Live (bin folder) and poppler.'
        $prev = Join-Path $root 'previews'
        New-Item -ItemType Directory -Force $prev | Out-Null
        foreach ($p in $pdfs) {
            $stem = [IO.Path]::GetFileNameWithoutExtension($p)
            pdftoppm -r 110 -png $p (Join-Path $prev $stem)
            Copy-Item $p $prev -Force
        }
    }
    Default { Build-Language 'en'; Build-Language 'nl' }
}
