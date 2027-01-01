# PowerShell WPF Application — Development Plan

## Objective

Build a reusable PowerShell WPF application framework with modular XAML loading, control discovery, event registration, input validation, automated testing, and module packaging.

## Project Status

Status: Initial development

## Phase 1 — Project Foundation

- [ ] Create repository folder structure.
- [ ] Create AGENTS.md.
- [ ] Create PowerShell WPF skill.
- [ ] Create README.md.
- [ ] Create .gitignore.
- [ ] Configure Visual Studio Code settings.
- [ ] Configure PowerShell debugging.
- [ ] Configure Pester test tasks.

Acceptance criteria:

- Repository structure is complete.
- Project opens successfully in Visual Studio Code.
- Development instructions are available.

## Phase 2 — WpfUtilities Module

- [ ] Create WpfUtilities.psm1.
- [ ] Create WpfUtilities.psd1.
- [ ] Configure Public and Private folders.
- [x] Implement Import-Xaml.
- [ ] Implement Get-XamlControl.
- [ ] Add comment-based help.
- [ ] Configure explicit function exports.

Acceptance criteria:

- Module imports successfully.
- Public functions are discoverable using Get-Command.
- Private functions are not exported.
- Get-Help returns meaningful documentation.

## Phase 3 — XAML Loading

- [x] Load trusted XAML using XamlReader.
- [x] Support Name and x:Name attributes.
- [x] Implement namespace-aware XML queries.
- [x] Dispose XML readers.
- [x] Validate STA threading.
- [x] Return a structured GUI object.
- [x] Add verbose diagnostics.
- [x] Document namescope limitations.

Acceptance criteria:

- MainWindow.xaml loads successfully.
- Named controls are accessible through the Controls property.
- XML readers are disposed.
- Invalid XAML produces an actionable error.

## Phase 4 — Application Interface

- [ ] Create MainWindow.xaml.
- [ ] Add TextBox controls.
- [ ] Add ComboBox controls.
- [ ] Add Button controls.
- [ ] Add validation feedback.
- [ ] Implement Register-Events.ps1.
- [ ] Implement Test-FormInput.ps1.
- [ ] Implement Start-App.ps1.

Acceptance criteria:

- Application launches successfully.
- Events are registered outside the XAML loader.
- Invalid input is handled gracefully.
- Valid input produces the expected result.

## Phase 5 — Automated Testing

- [x] Create Import-Xaml.Tests.ps1.
- [ ] Create Test-FormInput.Tests.ps1.
- [ ] Test parameter validation.
- [ ] Test module exports.
- [ ] Test named control discovery.
- [ ] Test invalid XAML handling.
- [ ] Configure PSScriptAnalyzer.
- [ ] Separate unit and WPF integration tests.

Acceptance criteria:

- Applicable Pester tests pass.
- Automated tests do not display modal windows.
- Analyzer findings are resolved or documented.

## Phase 6 — Compatibility

- [ ] Validate Windows PowerShell 5.1.
- [ ] Validate PowerShell 7 on Windows.
- [ ] Validate Visual Studio Code Integrated Console.
- [ ] Validate STA requirements.
- [ ] Document unsupported environments.

## Phase 7 — Packaging

- [ ] Validate module manifest.
- [ ] Establish semantic versioning.
- [ ] Create a module build script.
- [ ] Test local module packaging.
- [ ] Document local repository publishing.
- [ ] Document installation and recovery procedures.

## Decision Log

| Decision | Rationale |
| --- | --- |
| Use PSCustomObject for GUI context | Simple and reusable |
| Store named controls in a hashtable | Avoid global variables |
| Separate XAML from PowerShell | Separation of concerns |
| Separate Public and Private functions | Maintainable module structure |
| Use Pester 5 | Automated regression testing |
| Support PowerShell 5.1 and 7 | Compatibility with existing environments |

## Progress Log

Record completed tasks, changed files, test results, blockers, and significant design decisions here.

- 2026-12-31: Implemented `Modules/WpfPSToolkit/Public/Import-Xaml.ps1`
  with XML and literal-path input, namespace-aware Name/x:Name discovery,
  root namescope lookup, collision protection, STA validation, and reader disposal.
  The original XML is unchanged; unresolved template names are skipped with verbose
  diagnostics. Comment-based help documents usage and namescope limitations.
  Added `Tests/Import-Xaml.Tests.ps1`: all 11 Pester 5.8.0 tests passed on Windows.
  The initial sandboxed run was blocked by Pester's temporary registry setup;
  the approved run outside the sandbox passed. PSScriptAnalyzer 1.22.0 reported
  no findings for the function. PowerShell 7 compatibility was not separately verified.
  Existing module packaging still needs work: the psm1 lists script paths instead
  of dot-sourcing them, and the psd1 is not yet a complete manifest. Tests currently
  dot-source the public function directly. No modal windows were displayed.

## Next Action

Complete the project foundation and implement the WpfUtilities module.

- 2027-01-01: Repaired Pester setup in `Tests/Import-Xaml.Tests.ps1`.
  Restored top-level function loading, loaded the shared XAML fixture relative
  to PSScriptRoot, restored XML immutability assertions, and removed the
  temporary runspace that isolated the function and returned thread-bound WPF
  controls to the calling thread. Added a fixture file-loading test and an
  explicit STA setup diagnostic. Added `Tests/Invoke-Tests.ps1` to launch the
  suite in a separate STA process with Pester 5.8.0, plus `Tests/README.md` with
  run instructions. The runner passed all 14 tests on Windows PowerShell 5.1;
  no windows were shown. Pester required an approved run outside the sandbox
  because its temporary TestRegistry key is blocked inside the sandbox.
  PSScriptAnalyzer reported no findings for the runner and two test warnings:
  the shared xaml fixture is considered unused across Pester scriptblocks, and
  the existing event handler does not use its evtArgs parameter. Git diff
  whitespace validation passed. PowerShell 7 and VS Code Integrated Console
  execution were not verified because no PowerShell 7 executable was found in
  the inspected installations. Existing module packaging issues remain outside
  this repair. The user's existing Import-Xaml function edits were preserved.
