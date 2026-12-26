param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$RemainingArgs
)

$scriptPath = Join-Path $PSScriptRoot "..\bin\xp-query.py"
$resolvedScript = [System.IO.Path]::GetFullPath($scriptPath)

& python $resolvedScript @RemainingArgs
exit $LASTEXITCODE