$privatePath = Join-Path $PSScriptRoot 'Private'
$publicPath = Join-Path $PSScriptRoot 'Public'

foreach($path in @($privatePath,$publicPath)){

    if(Test-Path -LiteralPath $path){
        Get-ChildItem -LiteralPath $path -Filter '*.ps1' |
            Sort-Object Name |
                ForEach-Object {
                    $_.FullName
                }
    }
}

Export-ModuleMember -Function @(
    'Import-Xaml'
)