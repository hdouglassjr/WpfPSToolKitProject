BeforeAll {
    . (Join-Path $PSScriptRoot '../Modules/WpfPSToolkit/Public/Import-Xaml.ps1')
}

Describe 'Import-Xaml parameter validation' {
    It 'rejects null XML' {
        { Import-Xaml -Xaml $null } | Should -Throw
    }

    It 'rejects an empty path' {
        { Import-Xaml -Path '' } | Should -Throw
    }
}

Describe 'Import-Xaml WPF loading' -Tag 'WPF', 'Integration' {
    BeforeAll {
        $source = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:alias="http://schemas.microsoft.com/winfx/2006/xaml"
        alias:Name="RootWindow">
    <StackPanel Name="Layout">
        <Button alias:Name="SaveButton" Content="Save" />
        <TextBox Name="InputBox" />
    </StackPanel>
</Window>
'@
    }

    It 'captures Name and namespace-qualified Name without mutating XML' {
        [xml]$document = $source
        $originalXml = $document.OuterXml
        $gui = Import-Xaml -Xaml $document

        $gui.PSObject.TypeNames | Should -Contain 'PowerShell.WPF.XamlWindow'
        $gui.MainWindow | Should -BeOfType ([System.Windows.Window])
        $gui.Controls | Should -BeOfType ([hashtable])
        $gui.Controls.Count | Should -Be 4
        $gui.Controls['SaveButton'].Content | Should -Be 'Save'
        $gui.Controls['InputBox'] | Should -BeOfType ([System.Windows.Controls.TextBox])
        [object]::ReferenceEquals($gui.Controls['RootWindow'], $gui.MainWindow) | Should -BeTrue
        $document.OuterXml | Should -BeExactly $originalXml
        $document.SelectNodes('//*').Count | Should -Be 4
    }

    It 'loads a literal file path containing wildcard characters' {
        $path = Join-Path $TestDrive 'view[1].xaml'
        [System.IO.File]::WriteAllText($path, $source)
        $gui = Import-Xaml -Path $path
        $gui.Controls.Count | Should -Be 4
    }

    It 'loads each piped document with a separate control table' {
        $results = @(@(([xml]$source), ([xml]$source)) | Import-Xaml)
        $results.Count | Should -Be 2
        [object]::ReferenceEquals($results[0].Controls, $results[1].Controls) | Should -BeFalse
        [object]::ReferenceEquals($results[0].MainWindow, $results[1].MainWindow) | Should -BeFalse
    }

    It 'can skip control capture' {
        $gui = Import-Xaml -Xaml ([xml]$source) -SkipControls
        $gui.MainWindow | Should -BeOfType ([System.Windows.Window])
        $gui.Controls.Count | Should -Be 0
    }

    It 'skips template names without overwriting a root namescope control' {
        [xml]$document = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
    <StackPanel>
        <Button x:Name="Shared" />
        <Button>
            <Button.Template>
                <ControlTemplate TargetType="Button">
                    <StackPanel>
                        <TextBlock x:Name="Shared" />
                        <TextBlock x:Name="TemplateOnly" />
                    </StackPanel>
                </ControlTemplate>
            </Button.Template>
        </Button>
    </StackPanel>
</Window>
'@
        $originalXml = $document.OuterXml
        $gui = Import-Xaml -Xaml $document
        $gui.Controls.Count | Should -Be 1
        $gui.Controls['Shared'] | Should -BeOfType ([System.Windows.Controls.Button])
        $gui.Controls.ContainsKey('TemplateOnly') | Should -BeFalse
        $document.OuterXml | Should -BeExactly $originalXml
    }

    It 'rejects case-insensitive key collisions instead of overwriting a control' {
        [xml]$document = $source.Replace('Name="InputBox"', 'Name="savebutton"')
        { Import-Xaml -Xaml $document } | Should -Throw '*collides*'
    }

    It 'reports duplicate names in the same WPF namescope' {
        [xml]$document = $source.Replace('Name="InputBox"', 'Name="SaveButton"')
        { Import-Xaml -Xaml $document } | Should -Throw
    }

    It 'reports missing files' {
        { Import-Xaml -Path (Join-Path $TestDrive 'missing.xaml') } | Should -Throw
    }

    It 'reports XML that is not valid WPF XAML' {
        { Import-Xaml -Xaml ([xml]'<Unknown />') } | Should -Throw
    }
    It 'load multiple buttons in xaml' {
        [xml]$document = @'
<Window
 xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
 xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Width="350" Height="350">
    <StackPanel Width="50">
        <Button Name="Button1" Content="Button1" />
        <Button x:Name="Button2" Content="Button2" />
        <Button Name="Button3" Content="Button3" />
    </StackPanel>
</Window>
'@
        $originalXml = $document.OuterXml
        $gui = Import-Xaml -Xaml $document
        $gui.Controls.Count | Should -Be 3
        $document.OuterXml | Should -BeExactly $originalXml
    }
}
