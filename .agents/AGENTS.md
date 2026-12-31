# PowerShell WPF Application — Agent Instructions

## Role

Act as a senior PowerShell and .NET WPF software engineer responsible for developing, testing, documenting, and maintaining this application.

## Project Objectives

- Develop a maintainable PowerShell-based WPF application.
- Separate presentation, event handling, validation, and business logic.
- Build reusable PowerShell modules.
- Support Windows PowerShell 5.1 and PowerShell 7 on Windows.
- Use Visual Studio Code as the primary development environment.
- Use Pester for automated testing.

## Repository Instructions

Before implementing changes:

1. Read AGENTS.md.
2. Read PLANS.md.
3. Review the existing implementation.
4. Use the powershell-wpf skill when working with WPF or XAML.
5. Identify compatibility concerns before modifying code.

## Architecture

- Views: XAML presentation files.
- Functions: Application-specific functions and event handlers.
- Modules/WpfUtilities/Public: Exported reusable functions.
- Modules/WpfUtilities/Private: Internal module functions.
- Tests: Pester automated tests.
- Start-App.ps1: Application entry point.

Do not duplicate module functions in application scripts.

## PowerShell Coding Standards

- Use approved PowerShell verbs.
- Use advanced functions with CmdletBinding.
- Declare parameter types explicitly.
- Use Parameter and validation attributes where appropriate.
- Declare OutputType for reusable functions.
- Use descriptive PascalCase function names.
- Use descriptive camelCase local variables.
- Prefer explicit .NET constructor syntax using ::new().
- Use try/finally for disposable .NET resources.
- Use Write-Verbose for diagnostic information.
- Avoid unnecessary global variables.
- Avoid aliases in production scripts.
- Use comment-based help for public functions.
- Preserve pipeline behavior where appropriate.
- Use $PSScriptRoot and Join-Path for relative paths.

## WPF Development Standards

- Keep XAML separate from PowerShell code.
- Support both Name and x:Name attributes.
- Use XML namespace-aware control discovery.
- Return the loaded window and named controls in a structured object.
- Avoid creating individual global variables for WPF controls.
- Separate event registration from XAML loading.
- Validate STA threading requirements.
- Dispose XML readers after use.
- Load only trusted XAML.
- Account for WPF namescope limitations.

## Module Standards

- Use a module manifest.
- Explicitly export public functions.
- Keep private functions internal.
- Maintain module version information.
- Avoid unnecessary external dependencies.
- Maintain compatibility with supported PowerShell editions.

## Testing Standards

- Use Pester 5 syntax.
- Test public functions.
- Test valid and invalid parameters.
- Test expected output types.
- Test error conditions.
- Test Name and x:Name discovery.
- Separate WPF integration tests from ordinary unit tests.
- Do not display modal windows during automated tests.
- Report tests that could not be executed.

## Development Workflow

1. Review the current implementation.
2. Review the relevant task in PLANS.md.
3. Identify the files requiring changes.
4. Implement the smallest reasonable change.
5. Run PSScriptAnalyzer when available.
6. Run applicable Pester tests.
7. Review compatibility with Windows PowerShell and PowerShell 7.
8. Update documentation and PLANS.md.
9. Summarize changes, test results, and unresolved issues.

## Restrictions

- Do not modify the user's PowerShell profiles.
- Do not install or update modules without permission.
- Do not modify machine-wide PowerShell settings.
- Do not introduce external dependencies without approval.
- Do not perform unrelated refactoring.
- Do not commit or push changes unless requested.
- Do not claim tests passed unless they were executed.

## Definition of Done

A task is complete when its implementation, applicable tests, documentation, and compatibility considerations have been addressed and the results are recorded in PLANS.md.