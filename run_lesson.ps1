param([Parameter(Mandatory=$true)][ValidateRange(1,25)][int]$Lesson)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$R = (Get-Command Rscript.exe -ErrorAction SilentlyContinue).Source
if (-not $R) {
    $paths = @("$env:LOCALAPPDATA\Programs\R", "$env:ProgramFiles\R")
    $R = Get-ChildItem -LiteralPath $paths -Filter Rscript.exe -Recurse -ErrorAction SilentlyContinue |
        Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $R) { throw "Rscript.exe not found. Install R from CRAN first." }
Remove-Item Env:LC_ALL,Env:LC_CTYPE,Env:LANG -ErrorAction SilentlyContinue
& $R --vanilla run_lesson.R $Lesson
exit $LASTEXITCODE
