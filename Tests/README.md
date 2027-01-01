# Running the tests

From the repository root, run:

```powershell
.\Tests\Invoke-Tests.ps1
```

The runner uses the current PowerShell installation to start a separate Windows
STA process and imports Pester 5.8.0 explicitly. That version must already be
installed. A failing suite produces a terminating error in the runner.

WPF controls belong to the thread that creates them. Loading a window inside a
temporary STA runspace and then accessing it from the test thread does not make
the tests STA. The runner keeps creation, assertions, and event dispatch on the
same STA thread. No windows are shown during the tests.

To invoke Pester directly from an existing Windows STA session:

```powershell
Import-Module Pester -RequiredVersion 5.8.0
Invoke-Pester -Path .\Tests\Import-Xaml.Tests.ps1 -Output Detailed
```

The WPF tests report a setup error when run directly from an MTA session. Use
the runner to execute them from that session. To run only parameter validation:

```powershell
Import-Module Pester -RequiredVersion 5.8.0
Invoke-Pester -Path .\Tests\Import-Xaml.Tests.ps1 -ExcludeTag WPF -Output Detailed
```

The tests dot-source the public function directly; module packaging is not
covered. The XAML fixture path is resolved relative to the test script, so tests
do not depend on the shell's working directory.
