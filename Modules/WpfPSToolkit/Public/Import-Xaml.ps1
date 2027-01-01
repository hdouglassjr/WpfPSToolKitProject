function Import-Xaml {
    <#
    .SYNOPSIS
        Loads a WPF window from trusted XAML.

    .DESCRIPTION
        Loads trusted XAML without changing the source XML. Returns MainWindow
        and a Controls hashtable containing objects resolved in the root namescope.
        Supports Name and the XAML namespace's Name attribute (usually x:Name).
        Template and nested namescope names that the root cannot resolve are skipped.
        Hashtable name collisions are rejected rather than overwritten.

    .PARAMETER Xaml
        The trusted XML document containing XAML.

    .PARAMETER Path
        The literal path to a trusted XAML file.

    .PARAMETER SkipControls
        Loads the window and returns an empty Controls hashtable.

    .EXAMPLE
        $gui = Import-Xaml -Xaml $xaml
        $gui.Controls['SaveButton'].IsEnabled = $false

    .EXAMPLE
        $gui = Import-Xaml -Path .\Views\MainWindow.xaml

    .NOTES
        Requires Windows and an STA thread. Only load trusted XAML: loading XAML
        can instantiate objects and execute code. Controls includes the named root.
    #>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Xml', ValueFromPipeline)]
        [ValidateNotNull()]
        [xml]$Xaml,

        [Parameter(Mandatory, ParameterSetName = 'Path')]
        [ValidateNotNullOrEmpty()]
        [string]$Path,

        [switch]$SkipControls
    )
    begin {
        if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
            throw 'Import-Xaml requires an STA thread. Start PowerShell with -STA.'
        }
        if (-not ('System.Windows.Markup.XamlReader' -as [type])) {
            Add-Type -AssemblyName PresentationFramework -ErrorAction Stop
        }
        $xamlNamespace = 'http://schemas.microsoft.com/winfx/2006/xaml'
    }

    process {
        $reader = $null
        try {
            $document = $Xaml
            if ($PSCmdlet.ParameterSetName -eq 'Path') {
                $resolvedPath = (Resolve-Path -LiteralPath $Path -ErrorAction Stop).ProviderPath
                $document = [System.Xml.XmlDocument]::new()
                $document.XmlResolver = $null
                $document.Load($resolvedPath)
            }

            $reader = [System.Xml.XmlNodeReader]::new($document)
            $mainWindow = [System.Windows.Markup.XamlReader]::Load($reader)
            $controls = @{}

            if (-not $SkipControls) {
                $namespaceManager = [System.Xml.XmlNamespaceManager]::new($document.NameTable)
                $namespaceManager.AddNamespace('x', $xamlNamespace)

                # Select elements once, even when both attributes are present.
                $namedNodes = $document.SelectNodes('//*[@Name or @x:Name]', $namespaceManager)
                foreach ($node in $namedNodes) {
                    $name = $node.GetAttribute('Name', $xamlNamespace)
                    if ([string]::IsNullOrEmpty($name)) {
                        $name = $node.GetAttribute('Name')
                    }
                    if ([string]::IsNullOrEmpty($name)) {
                        continue
                    }

                    $control = $mainWindow.FindName($name)
                    if ($null -eq $control) {
                        Write-Verbose "Skipping '$name': it is not available in the root namescope."
                        continue
                    }

                    if ($controls.ContainsKey($name)) {
                        if (-not [object]::ReferenceEquals($controls[$name], $control)) {
                            throw "The control name '$name' collides with an existing Controls key. Hashtable keys are case-insensitive."
                        }
                        continue
                    }
                    $controls.Add($name, $control)
                    Write-Verbose "Captured '$name'."
                }
            }

            [PSCustomObject]@{
                 PSTypeName = 'PowerShell.WPF.XamlWindow'
                MainWindow = $mainWindow
                Controls   = $controls
            }
        }
        catch {
            $PSCmdlet.ThrowTerminatingError($_)
        }
        finally {
            if ($null -ne $reader) {
                $reader.Dispose()
            }
        }
    }
}
