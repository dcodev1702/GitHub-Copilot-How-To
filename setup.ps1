<#
.SYNOPSIS
    Installs and configures the GitHub Copilot tools from the GitHub Copilot How-To guide.

.DESCRIPTION
    Companion script for https://github.com/dcodev1702/GitHub-Copilot-How-To

    What it does:
      1. Installs or updates PowerShell 7, Git for Windows, GitHub CLI,
         Visual Studio Code, the GitHub Copilot app, and GitHub Copilot CLI
         with WinGet. It always installs the latest versions.
      2. Adds the Microsoft Learn and Context7 MCP servers to your personal
         Copilot configuration (%USERPROFILE%\.copilot\mcp-config.json).
         VS Code, Copilot CLI, and the Copilot app share this file.
      3. Installs the WorkIQ plugin, a hosted MCP server that needs no
         Node.js or npx, after you confirm the WorkIQ license terms.
      4. Checks every tool and prints the sign-in steps that need you.

    What it does NOT do:
      - Link your Microsoft and GitHub accounts (section 3 of the guide).
      - Sign you in to anything, or accept a license on your behalf.
      - Use npx, or create or edit .vscode/mcp.json.

    The script is safe to run more than once. Run it from a normal
    (not administrator) PowerShell window and approve any Windows
    security prompts that installers show.

.PARAMETER IncludeNodeJs
    Also install or update Node.js LTS. The default setup doesn't need it.

.PARAMETER SkipApps
    Skip the WinGet installs and only configure MCP servers and the WorkIQ plugin.

.PARAMETER SkipMcp
    Skip the MCP server and WorkIQ plugin configuration.

.PARAMETER SkipWorkIQ
    Skip the WorkIQ plugin.

.EXAMPLE
    .\setup.ps1

.EXAMPLE
    .\setup.ps1 -IncludeNodeJs

.EXAMPLE
    .\setup.ps1 -SkipApps

.LINK
    https://github.com/dcodev1702/GitHub-Copilot-How-To
#>
[CmdletBinding()]
param(
    [switch]$IncludeNodeJs,
    [switch]$SkipApps,
    [switch]$SkipMcp,
    [switch]$SkipWorkIQ
)

$ErrorActionPreference = 'Stop'

$GuideUrl        = 'https://github.com/dcodev1702/GitHub-Copilot-How-To'
$WorkIQLicense   = 'https://github.com/microsoft/work-iq/blob/main/LICENSE'
$WorkIQAdminDocs = 'https://github.com/microsoft/work-iq/blob/main/ADMIN-INSTRUCTIONS.md'

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

function Write-Step {
    param([string]$Message)
    Write-Host ''
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([string]$Message)
    Write-Host "    [OK]   $Message" -ForegroundColor Green
}

function Write-Note {
    param([string]$Message)
    Write-Host "    [NOTE] $Message" -ForegroundColor Yellow
}

function Write-Fail {
    param([string]$Message)
    Write-Host "    [FAIL] $Message" -ForegroundColor Red
}

function Test-Command {
    param([string]$Name)
    return [bool](Get-Command -Name $Name -ErrorAction SilentlyContinue)
}

function Update-SessionPath {
    # Pick up PATH changes made by installers without opening a new window.
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $userPath    = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path    = (@($machinePath, $userPath) | Where-Object { $_ }) -join ';'
}

function Invoke-Native {
    # Runs a command-line tool, captures its output, and returns the exit code.
    # Windows PowerShell 5.1 treats tool output on stderr as an error when
    # $ErrorActionPreference is 'Stop', so relax it for the call.
    # Use -ShowOutput to stream the tool's output to the console instead.
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [string[]]$ArgumentList = @(),
        [switch]$ShowOutput
    )
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $global:LASTEXITCODE = 0
    $output = @()
    try {
        if ($ShowOutput) {
            & $FilePath @ArgumentList 2>&1 | ForEach-Object { "$_" } | Out-Host
        }
        else {
            $output = & $FilePath @ArgumentList 2>&1 | ForEach-Object { "$_" }
        }
        $code = $global:LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previous
    }
    return [pscustomobject]@{
        ExitCode = $code
        Output   = (@($output) -join [Environment]::NewLine)
    }
}

function Install-WingetPackage {
    param(
        [Parameter(Mandatory = $true)][string]$Id,
        [Parameter(Mandatory = $true)][string]$DisplayName
    )
    Write-Host ''
    Write-Host "    $DisplayName ($Id)" -ForegroundColor White

    $wingetArgs = @(
        'install', '--id', $Id, '--exact', '--source', 'winget', '--silent',
        '--accept-package-agreements', '--accept-source-agreements'
    )

    # Show WinGet's output in the console without adding it to this function's return value.
    $result = Invoke-Native -FilePath 'winget' -ArgumentList $wingetArgs -ShowOutput
    $hex = '{0:X8}' -f $result.ExitCode
    switch ($hex) {
        '00000000' { Write-Ok "$DisplayName is installed and up to date."; return $true }
        '8A15002B' { Write-Ok "$DisplayName is already up to date.";       return $true }
        '8A150061' { Write-Ok "$DisplayName is already installed.";        return $true }
        default {
            Write-Note "WinGet returned code 0x$hex for $DisplayName. The checks at the end show whether it's usable."
            return $false
        }
    }
}

function Test-WingetPackageInstalled {
    param([Parameter(Mandatory = $true)][string]$Id)
    $result = Invoke-Native -FilePath 'winget' -ArgumentList @('list', '--id', $Id, '--exact', '--accept-source-agreements')
    return ($result.ExitCode -eq 0)
}

function Test-McpServer {
    param([Parameter(Mandatory = $true)][string]$Name)
    $result = Invoke-Native -FilePath 'copilot' -ArgumentList @('mcp', 'list')
    if ($result.ExitCode -ne 0) { return $false }
    return ($result.Output -match ('(?i)\b' + [regex]::Escape($Name) + '\b'))
}

function Add-McpServer {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string[]]$AddArguments
    )
    if (Test-McpServer -Name $Name) {
        Write-Ok "$Name is already configured."
        return
    }
    $result = Invoke-Native -FilePath 'copilot' -ArgumentList (@('mcp', 'add') + $AddArguments)
    if ($result.ExitCode -eq 0) {
        Write-Ok "Added $Name."
    }
    else {
        Write-Fail "Couldn't add $Name (exit code $($result.ExitCode))."
        if ($result.Output) { Write-Host $result.Output }
    }
}

function Test-WorkIQPluginInstalled {
    $result = Invoke-Native -FilePath 'copilot' -ArgumentList @('plugin', 'list', '--json')
    if ($result.ExitCode -ne 0) { return $false }
    try {
        $names = @(($result.Output | ConvertFrom-Json) | ForEach-Object { $_.name })
        return ($names -contains 'workiq')
    }
    catch {
        return ($result.Output -match '"name"\s*:\s*"workiq"')
    }
}

function Install-WorkIQPlugin {
    # Earlier versions of the guide ran WorkIQ through npx. Offer to remove that entry.
    $old = Invoke-Native -FilePath 'copilot' -ArgumentList @('mcp', 'get', 'WorkIQ', '--json')
    if ($old.ExitCode -eq 0 -and $old.Output -match '"npx"') {
        Write-Note 'Found an older WorkIQ server that runs through npx.'
        $answer = Read-Host '    Remove it and use the hosted WorkIQ plugin instead? [Y/n]'
        if ($answer -notmatch '^(n|no)$') {
            $removed = Invoke-Native -FilePath 'copilot' -ArgumentList @('mcp', 'remove', 'WorkIQ')
            if ($removed.ExitCode -eq 0) { Write-Ok 'Removed the npx-based WorkIQ server.' }
            else { Write-Note 'Could not remove it. Run this later: copilot mcp remove WorkIQ' }
        }
    }

    if (Test-WorkIQPluginInstalled) {
        Write-Ok 'The WorkIQ plugin is already installed. To update it later, run: copilot plugin update workiq'
        return
    }

    Write-Host ''
    Write-Host '    WorkIQ connects Copilot to the Microsoft 365 work data your account and'
    Write-Host '    tenant policy allow (mail, meetings, files, Teams, and people).'
    Write-Host "    License terms: $WorkIQLicense"
    $accept = Read-Host '    Have you reviewed, and do you accept, the WorkIQ license terms? [y/N]'
    if ($accept -notmatch '^(y|yes)$') {
        Write-Note 'Skipped WorkIQ. You can install it later by rerunning this script or following section 6 of the guide.'
        return
    }

    $markets = Invoke-Native -FilePath 'copilot' -ArgumentList @('plugin', 'marketplace', 'list')
    if ($markets.Output -notmatch 'work-iq') {
        $add = Invoke-Native -FilePath 'copilot' -ArgumentList @('plugin', 'marketplace', 'add', 'microsoft/work-iq') -ShowOutput
        if ($add.ExitCode -ne 0) {
            Write-Fail "Couldn't register the WorkIQ plugin marketplace (exit code $($add.ExitCode))."
            return
        }
        Write-Ok 'Registered the WorkIQ plugin marketplace (microsoft/work-iq).'
    }

    $install = Invoke-Native -FilePath 'copilot' -ArgumentList @('plugin', 'install', 'workiq@work-iq') -ShowOutput
    if ($install.ExitCode -eq 0) {
        Write-Ok 'Installed the WorkIQ plugin. VS Code picks it up automatically.'
    }
    else {
        Write-Fail "Couldn't install the WorkIQ plugin (exit code $($install.ExitCode))."
    }
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

$logPath = Join-Path $env:TEMP ('ghcp-setup-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date))
$transcriptStarted = $false
try {
    Start-Transcript -Path $logPath -ErrorAction Stop | Out-Null
    $transcriptStarted = $true
}
catch {
    # A transcript is helpful but not required.
}

try {
    Write-Host ''
    Write-Host 'GitHub Copilot setup for Microsoft FTEs' -ForegroundColor Cyan
    Write-Host "Guide: $GuideUrl"

    if ($env:OS -ne 'Windows_NT') {
        throw 'This script runs on Windows only. On other systems, follow the guide manually.'
    }

    $identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Note 'This window is running as administrator. A normal window is recommended so that per-user apps and your Copilot settings are set up for your own account.'
    }

    # -- Step 1: Install tools ----------------------------------------------
    if ($SkipApps) {
        Write-Step 'Step 1 of 3: Install tools (skipped)'
    }
    else {
        Write-Step 'Step 1 of 3: Install or update tools with WinGet'

        if (-not (Test-Command 'winget')) {
            throw 'WinGet was not found. Install or update "App Installer" from the Microsoft Store, open a new window, and run this script again.'
        }

        if ($PSVersionTable.PSVersion.Major -ge 7) {
            Write-Note 'If PowerShell 7 has an update, its installer might ask you to close this window. If that happens, run the script again afterward.'
        }

        $packages = @(
            @{ Id = 'Microsoft.PowerShell';       Name = 'PowerShell 7' },
            @{ Id = 'Git.Git';                    Name = 'Git for Windows' },
            @{ Id = 'GitHub.cli';                 Name = 'GitHub CLI (gh)' },
            @{ Id = 'Microsoft.VisualStudioCode'; Name = 'Visual Studio Code' },
            @{ Id = 'GitHub.CopilotApp';          Name = 'GitHub Copilot app' }
        )
        if ($IncludeNodeJs) {
            $packages += @{ Id = 'OpenJS.NodeJS.LTS'; Name = 'Node.js LTS' }
        }

        foreach ($package in $packages) {
            $null = Install-WingetPackage -Id $package.Id -DisplayName $package.Name
            Update-SessionPath
        }

        # Copilot CLI: update the standalone package if it's installed, or
        # install it if the Copilot app didn't provide the copilot command.
        if (Test-WingetPackageInstalled -Id 'GitHub.Copilot') {
            $null = Install-WingetPackage -Id 'GitHub.Copilot' -DisplayName 'GitHub Copilot CLI'
        }
        elseif (Test-Command 'copilot') {
            Write-Host ''
            Write-Ok 'GitHub Copilot CLI is available (provided by the GitHub Copilot app).'
        }
        else {
            Write-Note "The Copilot app didn't add the copilot command. Installing GitHub Copilot CLI on its own."
            $null = Install-WingetPackage -Id 'GitHub.Copilot' -DisplayName 'GitHub Copilot CLI'
        }
        Update-SessionPath
    }

    # -- Step 2: MCP servers and the WorkIQ plugin --------------------------
    if ($SkipMcp) {
        Write-Step 'Step 2 of 3: Configure MCP servers (skipped)'
    }
    elseif (-not (Test-Command 'copilot')) {
        Write-Step 'Step 2 of 3: Configure MCP servers'
        Write-Fail 'GitHub Copilot CLI (copilot) was not found, so MCP servers were not configured.'
        Write-Host '           Open a new window and run this script again, or see section 4 of the guide.'
    }
    else {
        Write-Step 'Step 2 of 3: Configure MCP servers in %USERPROFILE%\.copilot\mcp-config.json'

        Add-McpServer -Name 'MicrosoftLearn' -AddArguments @(
            '--transport', 'http',
            '--tools', 'microsoft_docs_search,microsoft_code_sample_search,microsoft_docs_fetch',
            'MicrosoftLearn', 'https://learn.microsoft.com/api/mcp'
        )

        Add-McpServer -Name 'Context7' -AddArguments @(
            '--transport', 'http',
            '--tools', 'resolve-library-id,query-docs',
            'Context7', 'https://mcp.context7.com/mcp'
        )

        if ($SkipWorkIQ) {
            Write-Note 'Skipped the WorkIQ plugin (-SkipWorkIQ).'
        }
        else {
            Install-WorkIQPlugin
        }
    }

    # -- Step 3: Verify -----------------------------------------------------
    Write-Step 'Step 3 of 3: Check the tools'
    Update-SessionPath

    $checks = @(
        @{ Name = 'PowerShell 7';       Command = 'pwsh' },
        @{ Name = 'Git for Windows';    Command = 'git' },
        @{ Name = 'GitHub CLI';         Command = 'gh' },
        @{ Name = 'Visual Studio Code'; Command = 'code' },
        @{ Name = 'GitHub Copilot CLI'; Command = 'copilot' }
    )
    if ($IncludeNodeJs) {
        $checks += @{ Name = 'Node.js LTS'; Command = 'node' }
    }

    $missing = 0
    foreach ($check in $checks) {
        if (Test-Command $check.Command) {
            $version = Invoke-Native -FilePath $check.Command -ArgumentList @('--version')
            $firstLine = ($version.Output -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -First 1)
            Write-Ok ('{0}: {1}' -f $check.Name, $firstLine)
        }
        else {
            Write-Fail "$($check.Name) ($($check.Command)) was not found."
            $missing++
        }
    }

    if (Test-Command 'winget') {
        if (Test-WingetPackageInstalled -Id 'GitHub.CopilotApp') {
            Write-Ok 'GitHub Copilot app: installed (open "GitHub Copilot" from the Start menu)'
        }
        elseif (-not $SkipApps) {
            Write-Fail 'GitHub Copilot app was not found.'
            $missing++
        }
    }

    if (Test-Command 'copilot') {
        $mcp = Invoke-Native -FilePath 'copilot' -ArgumentList @('mcp', 'list')
        if ($mcp.Output) {
            Write-Host ''
            Write-Host '    Configured MCP servers (copilot mcp list):' -ForegroundColor White
            $mcp.Output -split "`r?`n" | ForEach-Object { Write-Host "      $_" }
        }
        if (Test-WorkIQPluginInstalled) {
            Write-Ok 'WorkIQ plugin: installed'
        }
    }

    if ($missing -gt 0) {
        Write-Host ''
        Write-Note "$missing item(s) are missing. Close every Windows Terminal window, open a new one, and run the script again. If it still fails, follow the manual steps in the guide."
    }

    # -- Next steps ---------------------------------------------------------
    Write-Host ''
    Write-Host 'Next steps (these need you):' -ForegroundColor Cyan
    Write-Host '  1. Close every Windows Terminal window and open a new one so PATH changes take effect.'
    Write-Host '  2. If you have not already, finish sections 2 and 3 of the guide: secure your personal'
    Write-Host '     GitHub account and link it to your Microsoft identity to activate Copilot Enterprise.'
    Write-Host '  3. Open "GitHub Copilot" from the Start menu and sign in with that personal GitHub account.'
    Write-Host '  4. Sign in to GitHub CLI:  gh auth login --hostname github.com --git-protocol https --web'
    Write-Host '  5. Start Copilot CLI in a trusted folder:  copilot   then enter  /login  and choose GitHub.com.'
    Write-Host '  6. In Copilot CLI, run  /mcp show  to check your servers. If WorkIQ needs sign-in, run'
    Write-Host '     /mcp auth workiq  and choose your Microsoft corporate account. Never use device-code sign-in.'
    Write-Host "     If WorkIQ asks for administrator consent, see: $WorkIQAdminDocs"
    Write-Host '  7. In VS Code, sign in to GitHub Copilot and select the Copilot session target in Chat.'
    Write-Host ''
    Write-Host "Full guide: $GuideUrl"
    if ($transcriptStarted) {
        Write-Host "Log file:   $logPath"
    }
    Write-Host ''
}
catch {
    Write-Host ''
    Write-Fail $_.Exception.Message
    if ($transcriptStarted) {
        Write-Host "    Log file: $logPath"
    }
    exit 1
}
finally {
    if ($transcriptStarted) {
        try { Stop-Transcript | Out-Null } catch { }
    }
}
