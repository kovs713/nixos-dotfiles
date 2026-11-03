[CmdletBinding()]
param([switch]$InstallApps, [switch]$RestartApps, [switch]$Restore)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$stateDir = Join-Path $env:LOCALAPPDATA 'Dotfiles'
$stateFile = Join-Path $stateDir 'state.json'
$utf8 = New-Object Text.UTF8Encoding($false)
function Write-Json($Value, $Path) {
    [IO.File]::WriteAllText($Path, ($Value | ConvertTo-Json -Depth 40), $utf8)
}
function Save-State { Write-Json $script:state $stateFile }
function Stop-ManagedApps {
    Get-Process zebar,'Flow.Launcher' -ErrorAction SilentlyContinue | Stop-Process
    $keyboardPath = Join-Path $env:LOCALAPPDATA 'AutoHotkey\keyboard.ahk'
    Get-CimInstance Win32_Process | Where-Object {
        $_.Name -eq 'AutoHotkey64.exe' -and $_.CommandLine -like ('*' + $keyboardPath + '*')
    } | ForEach-Object { Stop-Process -Id $_.ProcessId }
}
function Get-LinkTarget($Item) {
    if ($Item.LinkType -ne 'SymbolicLink') { return $null }
    return [IO.Path]::GetFullPath([string]@($Item.Target)[0])
}
function Set-ConfigLink($Source, $Destination) {
    $sourcePath = [IO.Path]::GetFullPath((Join-Path $root $Source))
    if (-not (Test-Path -LiteralPath $sourcePath)) { throw "Missing source: $sourcePath" }
    $item = Get-Item -LiteralPath $Destination -Force -ErrorAction SilentlyContinue
    $managed = @($script:state.links | Where-Object { $_.destination -eq $Destination })
    if ($item -and (Get-LinkTarget $item) -eq $sourcePath) {
        if ($managed.Count -and $managed[0].source -ne $sourcePath) {
            $managed[0].source = $sourcePath
            Save-State
        }
        return
    }
    if ($managed.Count) {
        $entry = $managed[0]
        # Retarget only our recorded symbolic link, never a replacement file/directory.
        if ($item -and (Get-LinkTarget $item) -ne $entry.source) {
            throw "Managed path was replaced: $Destination. Save your changes before reinstalling."
        }
        if ($item) {
            if ($item.PSIsContainer) { [IO.Directory]::Delete($Destination) }
            else { [IO.File]::Delete($Destination) }
        }
        New-Item -ItemType Directory -Path (Split-Path $Destination) -Force | Out-Null
        New-Item -ItemType SymbolicLink -Path $Destination -Target $sourcePath | Out-Null
        $entry.source = $sourcePath
        Save-State
        Write-Host "Retargeted $Destination"
        return
    }
    $backup = $null
    if ($item) {
        $backup = Join-Path $script:state.backupDir ([guid]::NewGuid().ToString())
        # The source is one explicit config path; the destination stays in this backup directory.
        if (-not ([IO.Path]::GetFullPath($backup)).StartsWith($script:state.backupDir + '\')) { throw 'Invalid backup path' }
        Move-Item -LiteralPath $Destination -Destination $backup
    }
    $entry = [pscustomobject]@{ source = $sourcePath; destination = $Destination; backup = $backup }
    $script:state.links = @($script:state.links) + @($entry)
    Save-State
    New-Item -ItemType Directory -Path (Split-Path $Destination) -Force | Out-Null
    New-Item -ItemType SymbolicLink -Path $Destination -Target $sourcePath | Out-Null
    Write-Host "Linked $Destination"
}
function Set-Startup($Name, $Executable, $Arguments = '') {
    $folder = [Environment]::GetFolderPath('Startup')
    $path = Join-Path $folder ($Name + '.lnk')
    if (-not ($script:state.shortcuts | Where-Object { $_.path -eq $path })) {
        $backup = $null
        if (Test-Path -LiteralPath $path) {
            $backup = Join-Path $script:state.backupDir ([guid]::NewGuid().ToString() + '.lnk')
            Copy-Item -LiteralPath $path -Destination $backup
        }
        $script:state.shortcuts = @($script:state.shortcuts) + @([pscustomobject]@{ path=$path; backup=$backup })
        Save-State
    }
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($path)
    $link.TargetPath = $Executable
    $link.Arguments = $Arguments
    $link.WorkingDirectory = $env:USERPROFILE
    $link.Save()
}

if ($Restore) {
    if (-not (Test-Path $stateFile)) { throw 'No installation state found.' }
    $state = Get-Content -Raw $stateFile | ConvertFrom-Json
    # Preflight all paths before restoring anything. Never remove a real config directory.
    foreach ($entry in $state.links) {
        $item = Get-Item -LiteralPath $entry.destination -Force -ErrorAction SilentlyContinue
        if ($item -and (Get-LinkTarget $item) -ne $entry.source) { throw "Refusing to overwrite changed path: $($entry.destination)" }
    }
    Stop-ManagedApps
    foreach ($entry in $state.links) {
        $item = Get-Item -LiteralPath $entry.destination -Force -ErrorAction SilentlyContinue
        if ($item) {
            if ($item.PSIsContainer) { [IO.Directory]::Delete($entry.destination) }
            else { [IO.File]::Delete($entry.destination) }
        }
        if ($entry.backup) { Move-Item -LiteralPath $entry.backup -Destination $entry.destination }
    }
    foreach ($entry in $state.shortcuts) {
        if ($entry.backup) { Copy-Item -LiteralPath $entry.backup -Destination $entry.path -Force }
        elseif (Test-Path -LiteralPath $entry.path) { Remove-Item -LiteralPath $entry.path }
    }
    if ($state.flowBackup) { Copy-Item -LiteralPath $state.flowBackup -Destination $state.flowFile -Force }
    foreach ($policy in $state.policies) {
        if ($policy.existed) { New-ItemProperty -Path $policy.path -Name $policy.name -Value $policy.value -PropertyType DWord -Force | Out-Null }
        else { Remove-ItemProperty -Path $policy.path -Name $policy.name -ErrorAction SilentlyContinue }
    }
    Move-Item -LiteralPath $stateFile -Destination (Join-Path $stateDir ('restored-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.json'))
    Write-Host 'Previous configs restored. Restart your apps to load them.'
    return
}

if ($InstallApps) {
    foreach ($id in (Get-Content -Raw (Join-Path $root 'apps.json') | ConvertFrom-Json)) {
        & winget install --id $id --exact --accept-source-agreements --accept-package-agreements --disable-interactivity
        if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189) { throw "winget failed: $id ($LASTEXITCODE)" }
    }
}

# Fail before touching live configs if symlinks are unavailable.
New-Item -ItemType Directory -Path $stateDir -Force | Out-Null
$probe = Join-Path $stateDir ('link-test-' + [guid]::NewGuid())
try { New-Item -ItemType SymbolicLink -Path $probe -Target (Join-Path $root 'apps.json') | Out-Null }
catch { throw 'Symbolic links require an Administrator PowerShell or Windows Developer Mode. No configs changed.' }
finally { if (Test-Path -LiteralPath $probe) { Remove-Item -LiteralPath $probe } }
if (Test-Path $stateFile) { $state = Get-Content -Raw $stateFile | ConvertFrom-Json }
else {
    $backupDir = Join-Path $stateDir ('backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    $state = [pscustomobject]@{ backupDir=$backupDir; links=@(); shortcuts=@(); policies=@(); flowBackup=$null; flowFile=$null }
    Save-State
}

$zebarWasRunning = [bool](Get-Process zebar -ErrorAction SilentlyContinue)
$flowWasRunning = [bool](Get-Process 'Flow.Launcher' -ErrorAction SilentlyContinue)
$ahkWasRunning = [bool](Get-Process AutoHotkey64 -ErrorAction SilentlyContinue)
Stop-ManagedApps
Set-ConfigLink 'glazewm\config.yaml' (Join-Path $env:USERPROFILE '.glzr\glazewm\config.yaml')
Set-ConfigLink 'glazewm\focus-cycle.ps1' (Join-Path $env:USERPROFILE '.glzr\glazewm\focus-cycle.ps1')
Set-ConfigLink 'zebar\minimal' (Join-Path $env:USERPROFILE '.glzr\zebar\minimal')
Set-ConfigLink 'zebar\settings.json' (Join-Path $env:USERPROFILE '.glzr\zebar\settings.json')
Set-ConfigLink 'neovide\config.toml' (Join-Path $env:APPDATA 'neovide\config.toml')
Set-ConfigLink 'autohotkey\keyboard.ahk' (Join-Path $env:LOCALAPPDATA 'AutoHotkey\keyboard.ahk')
$terminal = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
if (Test-Path (Split-Path $terminal)) { Set-ConfigLink 'terminal\settings.json' $terminal }
else { Write-Warning 'Stable Microsoft Store Windows Terminal not found; terminal settings skipped.' }

$flowFile = Join-Path $env:APPDATA 'FlowLauncher\Settings\Settings.json'
if (Test-Path $flowFile) {
    if (-not $state.flowBackup) {
        $state.flowFile = $flowFile
        $state.flowBackup = Join-Path $state.backupDir 'flow-settings.json'
        Copy-Item -LiteralPath $flowFile -Destination $state.flowBackup
        Save-State
    }
    $flow = Get-Content -Raw $flowFile | ConvertFrom-Json
    $preferences = Get-Content -Raw (Join-Path $root 'flow-launcher\preferences.json') | ConvertFrom-Json
    foreach ($p in $preferences.PSObject.Properties) { $flow | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value -Force }
    Write-Json $flow $flowFile
}

$policies = Import-PowerShellDataFile (Join-Path $root 'policies.psd1')
foreach ($name in $policies.Keys) {
    $path = if ($name -eq 'NoWinKeys') { 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' } else { 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System' }
    New-Item -Path $path -Force | Out-Null
    if (-not ($state.policies | Where-Object { $_.name -eq $name })) {
        $key = Get-Item $path
        $state.policies = @($state.policies) + @([pscustomobject]@{path=$path;name=$name;existed=($key.GetValueNames() -contains $name);value=$key.GetValue($name)})
        Save-State
    }
    New-ItemProperty -Path $path -Name $name -Value $policies[$name] -PropertyType DWord -Force | Out-Null
}

$glaze = Join-Path $env:ProgramFiles 'glzr.io\GlazeWM\glazewm.exe'
$cli = Join-Path $env:ProgramFiles 'glzr.io\GlazeWM\cli\glazewm.exe'
$zebar = Join-Path $env:ProgramFiles 'glzr.io\Zebar\zebar.exe'
$ahk = Join-Path $env:ProgramFiles 'AutoHotkey\v2\AutoHotkey64.exe'
$flowExe = Join-Path $env:LOCALAPPDATA 'FlowLauncher\Flow.Launcher.exe'
if (Test-Path $glaze) { Set-Startup 'GlazeWM' $glaze }
if (Test-Path $flowExe) { Set-Startup 'Flow Launcher' $flowExe '-s' }
if (Test-Path $ahk) { Set-Startup 'Keyboard mappings' $ahk ('"' + (Join-Path $env:LOCALAPPDATA 'AutoHotkey\keyboard.ahk') + '"') }

# Compile a Windows launcher for the existing WSL Nixvim; no Windows nvim is installed.
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (Test-Path $compiler) {
    $launcherDir = Join-Path $env:LOCALAPPDATA 'Nixvim-WSL'
    New-Item -ItemType Directory -Path $launcherDir -Force | Out-Null
    & $compiler /nologo /target:winexe ('/out:' + (Join-Path $launcherDir 'Nixvim-WSL.exe')) (Join-Path $root 'nixvim-wsl\Launcher.cs')
    if ($LASTEXITCODE -ne 0) { throw 'Nixvim WSL launcher compilation failed.' }
} else { Write-Warning 'C# compiler not found; WSL launcher build skipped.' }

if ((Test-Path $cli) -and (Get-Process glazewm -ErrorAction SilentlyContinue)) {
    & $cli command wm-reload-config
    if ($LASTEXITCODE -ne 0) { throw 'GlazeWM rejected the config. Backups are retained.' }
}
elseif ($RestartApps -and (Test-Path $glaze)) { Start-Process $glaze -WindowStyle Hidden }
if (($RestartApps -or $zebarWasRunning) -and (Test-Path $zebar)) { Start-Process $zebar -WindowStyle Hidden }
if (($RestartApps -or $flowWasRunning) -and (Test-Path $flowExe)) { Start-Process $flowExe -ArgumentList '-s' -WindowStyle Hidden }
if (($RestartApps -or $ahkWasRunning) -and (Test-Path $ahk)) {
    Start-Process $ahk -ArgumentList ('/restart "' + (Join-Path $env:LOCALAPPDATA 'AutoHotkey\keyboard.ahk') + '"') -WindowStyle Hidden
}
Write-Host "Done. Edit configs in $root. Backups: $($state.backupDir)"
