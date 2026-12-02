function New-FocusDialState {
    param([Parameter(Mandatory = $true)][double]$DurationMilliseconds)
    if ($DurationMilliseconds -lt 1000) {
        throw 'Set a duration of at least one second.'
    }
    return [pscustomobject]@{
        TotalMilliseconds = $DurationMilliseconds
        RemainingMilliseconds = $DurationMilliseconds
        Status = 'Ready'
        StartedAtMilliseconds = $null
    }
}

function Get-FocusDialRemainingMilliseconds {
    param(
        [Parameter(Mandatory = $true)]$State,
        [Parameter(Mandatory = $true)][double]$NowMilliseconds
    )
    if ($State.Status -eq 'Running') {
        return [Math]::Max(0.0, [double]$State.RemainingMilliseconds - ($NowMilliseconds - [double]$State.StartedAtMilliseconds))
    }
    return [Math]::Max(0.0, [double]$State.RemainingMilliseconds)
}

function Start-FocusDialTimer {
    param(
        [Parameter(Mandatory = $true)]$State,
        [Parameter(Mandatory = $true)][double]$NowMilliseconds
    )
    if ($State.Status -ne 'Ready') { return }
    $State.Status = 'Running'
    $State.StartedAtMilliseconds = $NowMilliseconds
}

function Pause-FocusDialTimer {
    param(
        [Parameter(Mandatory = $true)]$State,
        [Parameter(Mandatory = $true)][double]$NowMilliseconds
    )
    if ($State.Status -ne 'Running') { return }
    $remaining = Get-FocusDialRemainingMilliseconds -State $State -NowMilliseconds $NowMilliseconds
    if ($remaining -le 0) { return }
    $State.RemainingMilliseconds = $remaining
    $State.StartedAtMilliseconds = $null
    $State.Status = 'Paused'
}

function Resume-FocusDialTimer {
    param(
        [Parameter(Mandatory = $true)]$State,
        [Parameter(Mandatory = $true)][double]$NowMilliseconds
    )
    if ($State.Status -ne 'Paused') { return }
    $State.StartedAtMilliseconds = $NowMilliseconds
    $State.Status = 'Running'
}

function Update-FocusDialTimer {
    param(
        [Parameter(Mandatory = $true)]$State,
        [Parameter(Mandatory = $true)][double]$NowMilliseconds
    )
    if ($State.Status -ne 'Running') { return $false }
    if ((Get-FocusDialRemainingMilliseconds -State $State -NowMilliseconds $NowMilliseconds) -gt 0) {
        return $false
    }
    $State.RemainingMilliseconds = 0
    $State.StartedAtMilliseconds = $null
    $State.Status = 'Completed'
    return $true
}

function Reset-FocusDialTimer {
    param(
        [Parameter(Mandatory = $true)]$State,
        [Parameter(Mandatory = $true)][double]$DurationMilliseconds
    )
    if ($DurationMilliseconds -lt 1000) {
        throw 'Set a duration of at least one second.'
    }
    $State.TotalMilliseconds = $DurationMilliseconds
    $State.RemainingMilliseconds = $DurationMilliseconds
    $State.Status = 'Ready'
    $State.StartedAtMilliseconds = $null
}
