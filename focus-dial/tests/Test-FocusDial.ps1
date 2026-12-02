$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\FocusDial.Core.ps1')

$state = New-FocusDialState -DurationMilliseconds 10000
Start-FocusDialTimer -State $state -NowMilliseconds 1000
if ([Math]::Abs((Get-FocusDialRemainingMilliseconds -State $state -NowMilliseconds 4000) - 7000) -gt 0.01) {
    throw 'Timer did not report seven seconds after three seconds of running.'
}
Pause-FocusDialTimer -State $state -NowMilliseconds 4000
$paused = Get-FocusDialRemainingMilliseconds -State $state -NowMilliseconds 7000
if ([Math]::Abs($paused - 7000) -gt 0.01) { throw 'Remaining time changed while paused.' }
Resume-FocusDialTimer -State $state -NowMilliseconds 7000
if ([Math]::Abs((Get-FocusDialRemainingMilliseconds -State $state -NowMilliseconds 14000) - 0) -gt 0.01) {
    throw 'Timer did not reach zero after the remaining seven active seconds.'
}
if (-not (Update-FocusDialTimer -State $state -NowMilliseconds 14000)) {
    throw 'Completion transition did not fire.'
}
if ($state.Status -ne 'Completed' -or $state.RemainingMilliseconds -ne 0) {
    throw 'Timer did not enter the completed state at zero.'
}
if (Update-FocusDialTimer -State $state -NowMilliseconds 15000) {
    throw 'Completion transition fired more than once.'
}
Reset-FocusDialTimer -State $state -DurationMilliseconds 5000
if ($state.Status -ne 'Ready' -or $state.RemainingMilliseconds -ne 5000) {
    throw 'Reset did not restore the selected duration.'
}
$edgeState = New-FocusDialState -DurationMilliseconds 1000
Start-FocusDialTimer -State $edgeState -NowMilliseconds 50
Pause-FocusDialTimer -State $edgeState -NowMilliseconds 1050
if (-not (Update-FocusDialTimer -State $edgeState -NowMilliseconds 1050)) {
    throw 'A pause click at the deadline skipped the completion transition.'
}
Write-Output 'PASS Focus Dial: monotonic active-time accounting, frozen pause, resume, one completion transition, reset.'
