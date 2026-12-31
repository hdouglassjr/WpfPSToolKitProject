---
name: powershell-wpf
description: Develop, review, troubleshoot, and test Windows PowerShell and PowerShell 7 WPF applications using XAML, reusable modules, .NET types, event handlers, input validation, and Pester.
---

# PowerShell WPF Development Skill

## Purpose

Provide a consistent technical workflow for building maintainable PowerShell WPF applications using established .NET and PowerShell development practices.

## When to Use

Use this skill when:

- Creating WPF windows.
- Loading XAML files.
- Discovering named WPF controls.
- Registering WPF event handlers.
- Working with .NET constructors and methods.
- Creating reusable WPF utility functions.
- Implementing form validation.
- Troubleshooting WPF or XAML errors.
- Writing Pester tests for WPF utilities.

## Workflow

### 1. Inspect the Environment

Determine:

- PowerShell version.
- PowerShell edition.
- Operating system.
- Current apartment state.
- Required .NET assemblies.
- Existing module dependencies.

Do not install dependencies without approval.

### 2. Review the Architecture

Keep responsibilities separated:

- XAML defines presentation.
- Import-Xaml loads the interface.
- Register-Events registers event handlers.
- Test-FormInput validates input.
- WpfUtilities contains reusable functionality.
- Start-App coordinates application startup.

### 3. Load XAML

Use System.Windows.Markup.XamlReader.

Use System.Xml.XmlNodeReader when loading an XML document.

Dispose the reader using try/finally.

Support both Name and x:Name using an XML namespace manager.

Use FindName to resolve controls in the applicable namescope.

Do not silently assume that template-generated controls are available through the root window namescope.

### 4. Return a GUI Context

Use a PSCustomObject containing:

- PSTypeName: PowerShell.WPF.XamlWindow
- MainWindow: Loaded WPF window
- Controls: Hashtable of named controls

Access controls through the returned context rather than global variables.

### 5. Register Events

Register event handlers separately from the XAML loader.

Pass the GUI context explicitly.

Account for PowerShell variable scope and closure behavior when registering event handlers inside functions.

Avoid embedding substantial business logic directly inside event handlers.

### 6. Validate User Input

Separate validation into testable functions.

Validate required fields, data types, and allowed values.

Return actionable validation messages.

### 7. Discover .NET APIs

Use runtime overload discovery before guessing constructor or method signatures.

Examples:

    [System.Xml.XmlNodeReader]::new

    [System.Windows.Markup.XamlReader]::Load

Use reflection when additional type information is required.

Use Microsoft Learn for API documentation.

### 8. Test the Implementation

Use Pester 5.

Separate pure PowerShell unit tests from WPF integration tests.

Validate output types, parameter handling, control discovery, and expected errors.

WPF integration tests must run in a suitable Windows STA environment.

Never call ShowDialog during automated tests.

### 9. Review and Report

Report:

- Files created or modified.
- Implementation decisions.
- Compatibility concerns.
- Tests executed.
- Test failures.
- Tests that could not be executed.
- Recommended next steps.

Update PLANS.md to reflect verified progress.

## Additional References

Consult references/WPF-Patterns.md when additional implementation guidance is required.