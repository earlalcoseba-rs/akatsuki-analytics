# Windows PowerShell 5.1 or PowerShell 7. No execution policy changes.
[CmdletBinding()]
param(
    [ValidateSet('Wizard','Reset','Check','Plan','Configure')][string]$Mode = 'Wizard',
    [string]$Tools,
    [ValidateSet('ChatGPT','Claude','Copilot','M365','Codex','ClaudeCode','Existing','Manual')][string]$Assistant='Existing',
    [ValidateSet('Existing','Code')][string]$Editor='Existing'
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Catalog.ps1')
$root = Split-Path -Parent $PSScriptRoot
$private = Join-Path $root 'work'
$file = Join-Path $private 'profile.json'
function Get-Interview {
    Write-Host 'Power BI Dev Team   /   First-time setup' -ForegroundColor Cyan
    Write-Host '1. Which tools do you use?'
    $number=0
    foreach ($label in $Services.Values) { $number++; Write-Host "  [$number] $label" }
    do {
        $valid=$false
        $entered=Read-Host 'Numbers separated by commas, all, or none for offline'
        if ($null -eq $entered) { throw "Interview input ended." }
        try { $picked=@(Get-Selection $entered); $valid=$true }
        catch { Write-Host $_.Exception.Message -ForegroundColor Yellow }
    } until ($valid)
    Write-Host '2. Where will you use the team?'
    for ($i=0;$i -lt $HostsList.Count;$i++) { Write-Host "  [$($i+1)] $($HostsText[$i])" }
    do {
        $choice=Read-Host 'Select 1-8'
        if ($null -eq $choice) { throw 'Interview input ended.' }
    } until ($choice -match '^[1-8]$')
    $hostName = $HostsList[[int]$choice - 1]
    $edit = 'Existing'
    if ($hostName -in @('Copilot','Codex')) { $edit='Code' }
    elseif ((Read-Host '3. Include VS Code and the matching extensions? [y/N]') -eq 'y') { $edit='Code' }
    [pscustomobject]@{schema=1;tools=$picked;assistant=$hostName;editor=$edit}
}
if ($Mode -in @('Configure','Plan')) {
    if (!$Tools) { throw 'Supply -Tools all, none or a comma-separated selection.' }
    if ($Assistant -in @('Copilot','Codex')) { $Editor='Code' }
    $profileData=[pscustomobject]@{schema=1;tools=@(Get-Selection $Tools);assistant=$Assistant;editor=$Editor}
} elseif ($Mode -eq 'Reset' -or !(Test-Path -LiteralPath $file)) {
    if ($Mode -eq 'Check') { throw 'Run the setup interview first.' }
    $profileData=Get-Interview
} else {
    $profileData=Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json
    Write-Host 'Resuming your local setup. Use -Mode Reset to change selections.'
}
$plan=Get-TeamPlan $profileData
if ($Mode -eq 'Plan') { $plan | ConvertTo-Json -Depth 4; return }
Write-Host "Assistant: $($profileData.assistant)   Editor: $($profileData.editor)"
Write-Host "Services: $($profileData.tools -join ', ')"
if ($Mode -eq 'Configure' -or $Mode -eq 'Reset' -or !(Test-Path -LiteralPath $file)) {
    if ($Mode -ne 'Configure' -and (Read-Host 'Save these choices locally? [Y/n]') -notin @('','y','yes')) { return }
    [void][IO.Directory]::CreateDirectory($private)
    $profileData | ConvertTo-Json -Depth 4 | Set-Content -Encoding UTF8 -LiteralPath $file
}
if ($Mode -eq 'Configure') { return }
$inventory = @(Get-Inventory $plan)
$inventory | Format-Table -AutoSize | Out-Host
Write-Host 'Detection is local only. Remote operations remain UNVERIFIED.'
if ($Mode -eq 'Check') { return }
if (@($inventory | Where-Object State -ne 'DETECTED').Count -and $env:OS -eq 'Windows_NT') {
    Write-Host 'Optional installation uses WinGet, VS Code and/or Azure CLI for missing items above.'
    Write-Host 'Review publisher, license, admin and extension trust prompts. On managed PCs use your IT catalog.'
    if ((Read-Host 'Type INSTALL to install the listed missing items, or Enter to skip') -ceq 'INSTALL') {
        Install-Selections $inventory
        $inventory = @(Get-Inventory $plan)
        $inventory | Format-Table -AutoSize | Out-Host
        if (@($inventory | Where-Object State -ne 'DETECTED').Count) { Write-Warning 'Partial setup. Reopen this launcher after restarting the terminal or use docs/setup.md.' }
    }
}
Write-Host 'Access setup   /   use your own approved account' -ForegroundColor Cyan
Write-Host 'Never provide passwords or tokens to an assistant. Sign in to your chosen AI host in its own UI.'
if ($profileData.tools.Count) {
    Write-Host 'Only selected services will be offered. You can skip any connection.'
    if ((Read-Host 'Walk through access and read-only probes now? [y/N]') -eq 'y') {
        foreach ($service in $profileData.tools) {
            try { & (Join-Path $PSScriptRoot 'Connect.ps1') -Service $service }
            catch { Write-Warning "Connection incomplete for $service. See docs/setup.md." }
        }
    }
}
Write-Host 'Next   /   team setup' -ForegroundColor Cyan
Write-Host $HostGuide[$profileData.assistant]
Write-Host "First prompt: My tools are [$($profileData.tools -join ', ')]. Start in PLAN and check what each role can access."
Write-Host 'See docs/hosts.md for the independent reviewer and docs/setup.md for diagnostics.'
