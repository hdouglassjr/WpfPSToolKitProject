<#
.SYNOPSIS
    Runs the Import-Xaml tests in a separate Windows STA PowerShell process.
.EXAMPLE
    .\Tests\Invoke-Tests.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') {
    throw 'The WPF tests require Windows.'
}

$executableName = 'powershell.exe'
if ($PSVersionTable.PSEdition -eq 'Core') {
    $executableName = 'pwsh.exe'
}
$executable = Join-Path $PSHOME $executableName
$testPath = Join-Path $PSScriptRoot 'Import-Xaml.Tests.ps1'
$escapedTestPath = $testPath.Replace("'", "''")
$command = @"
`$ErrorActionPreference = 'Stop'
Import-Module Pester -RequiredVersion 5.8.0
`$result = Invoke-Pester -Path '$escapedTestPath' -Output Detailed -PassThru
if (`$result.Result -ne 'Passed') { exit 1 }
"@

& $executable -NoProfile -STA -Command $command
if ($LASTEXITCODE -ne 0) {
    throw "Pester failed with exit code $LASTEXITCODE."
}
