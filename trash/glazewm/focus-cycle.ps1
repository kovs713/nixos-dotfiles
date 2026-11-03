[CmdletBinding()]
param(
    [ValidateSet('Previous','Next')][string]$Direction = 'Next',
    [switch]$Inspect
)
$ErrorActionPreference = 'Stop'
$cli = Join-Path $env:ProgramFiles 'glzr.io\GlazeWM\cli\glazewm.exe'
function Get-CycleTarget($Windows, [string]$FocusedId, [string]$Direction) {
    $ordered = @($Windows | Sort-Object x,y,id)
    if (-not $ordered.Count) { return $null }
    $index = -1
    for ($i=0; $i -lt $ordered.Count; $i++) { if ($ordered[$i].id -eq $FocusedId) { $index=$i; break } }
    if ($index -lt 0) { return $ordered[0] }
    $step = if ($Direction -eq 'Previous') { -1 } else { 1 }
    return $ordered[($index + $step + $ordered.Count) % $ordered.Count]
}
function Get-WindowDescendants($Container) {
    if ($Container.type -eq 'window') {
        if ($Container.state.type -ne 'minimized') { $Container }
        return
    }
    foreach ($child in $Container.children) { Get-WindowDescendants $child }
}
function Query-Glaze([string]$Name) {
    $raw = & $cli query $Name
    if ($LASTEXITCODE -ne 0) { throw "GlazeWM query failed: $Name" }
    $result = $raw | ConvertFrom-Json
    if (-not $result.success) { throw "GlazeWM query failed: $($result.error)" }
    return $result.data
}
$focused = (Query-Glaze 'focused').focused
$workspaces = (Query-Glaze 'workspaces').workspaces
$windows = @()
foreach ($workspace in $workspaces) {
    $members = @(Get-WindowDescendants $workspace)
    if ($workspace.id -eq $focused.id -or ($members.id -contains $focused.id)) {
        $windows = $members
        break
    }
}
$target = Get-CycleTarget $windows $focused.id $Direction
if ($Inspect) {
    [pscustomobject]@{ focused=$focused.id; direction=$Direction; target=$target.id; windows=@($windows | Select-Object id,title,x,y) } | ConvertTo-Json -Depth 5
    return
}
if ($target -and $target.id -ne $focused.id) {
    & $cli command focus --container-id $target.id
    if ($LASTEXITCODE -ne 0) { throw 'GlazeWM focus command failed.' }
}
