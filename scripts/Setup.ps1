# Windows PowerShell 5.1 or PowerShell 7. No execution policy changes.
[CmdletBinding()]
param(
    [ValidateSet('Wizard','Reset','Check','Plan','Configure')][string]$Mode = 'Wizard',
    [ValidateSet('Try','Project','Kit')][string]$Goal='Project',
    [string]$Tools,
    [string]$OtherTool,
    [string]$Connect,
    [string]$Environments,
    [ValidateSet('ChatGPT','Claude','Copilot','M365','Codex','ClaudeCode','Existing','Manual')][string]$Assistant='Existing',
    [ValidateSet('Existing','Code')][string]$Editor='Existing'
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Catalog.ps1')
$root = Split-Path -Parent $PSScriptRoot
$private = Join-Path $root 'work'
$file = Join-Path $private 'profile.json'
# Ask until the answer is valid. ? shows help. Enter uses the default when there is one.
function Read-Choice([string]$Prompt,[string]$Help,[scriptblock]$Convert,[string]$Default) {
    while ($true) {
        $entered=Read-Host $Prompt
        if ($null -eq $entered) { throw 'Interview input ended.' }
        if ($entered.Trim() -eq '?') { Write-Host $Help -ForegroundColor Cyan; continue }
        if (!$entered.Trim()) { $entered=$Default }
        try { return ,@(& $Convert $entered) }
        catch { Write-Host $_.Exception.Message -ForegroundColor Yellow }
    }
}
function Show-Options([string[]]$Labels) {
    for ($i=0;$i -lt $Labels.Count;$i++) { Write-Host "  [$($i+1)] $($Labels[$i])" }
}
function Read-One([string[]]$Keys,[string]$Prompt,[string]$Help,[string]$Default) {
    (Read-Choice $Prompt $Help {
        param($text)
        $one=@(Get-Selection $text $Keys)
        if ($one.Count -ne 1) { throw 'Choose one.' }
        $one
    } $Default)[0]
}
function Read-Yes([string]$Prompt,[string]$Help,[string]$Default) {
    (Read-Choice $Prompt $Help {
        param($text)
        if ($text.Trim() -notin @('y','yes','n','no')) { throw 'Type y or n.' }
        $text.Trim() -in @('y','yes')
    } $Default)[0]
}
function Get-Interview {
    Write-Host 'Akatsuki Analytics   /   First-time setup' -ForegroundColor Cyan
    Write-Host 'Type ? at any question for help. Nothing is saved or installed until you confirm.'
    Write-Host "`nWhat do you want to do?"
    Show-Options @($Goals.Values)
    $aim=Read-One @($Goals.Keys) 'Select 1-3 [Enter = 1]' 'Not sure? Choose 1. You can run setup again later. Choose 2 when you have a report, model or data request. Choose 3 only to change the guides, scripts or tests in this repository.' '1'
    Write-Host "`nWhere will you talk to the team? Pick the main one. The others still work later."
    Show-Options $HostsText
    $hostName=Read-One $HostsList 'Select 1-8 [Enter = 7]' 'This decides which setup steps you see at the end. 4 and 5 also need VS Code, which setup can offer to install.' '7'
    $picked=@(); $name=''; $join=@(); $where=@(); $edit='Existing'
    if ($aim -eq 'Kit') { $picked=@('GitHub') }
    if ($aim -eq 'Project') {
        Write-Host "`nWhich tools do you use for this work?"
        Show-Options @(foreach ($key in $Services.Keys) {
            $mark=''
            if ($OwnProgram[$key] -and (Find-Application $OwnProgram[$key])) { $mark='   (found on this PC)' }
            $Services[$key]+$mark
        })
        $picked=Read-Choice 'Numbers separated by commas, all, or none' 'Name what you use, even if it is not installed here. This connects nothing. It tells the team which guides and checks apply. Not sure? Type none and add tools later.' { param($text) Get-Selection $text } ''
        if ($picked -contains 'Other') {
            $name=(Read-Choice 'Name of the other tool or tools' 'For example: Tableau, Looker. Setup only records the name.' { param($text) $text=$text.Trim(); if (!(Test-OtherName $text)) { throw 'Use letters, digits, spaces and . , _ + - up to 80 characters.' }; $text } '')[0]
        }
        $can=@($picked | Where-Object { $_ -ne 'Other' })
        if ($can.Count) {
            Write-Host "`nShould setup help install or connect any of these?"
            Show-Options @($can | ForEach-Object { $Services[$_] })
            $join=Read-Choice 'Numbers, all, or none [Enter = none]' 'Choose none to work from files you export or paste. For each tool you choose, setup looks for its programs, offers to install missing ones and offers one read-only access check.' { param($text) Get-Selection $text $can } 'none'
        }
        Write-Host "`nWhich environments can you use for this work?"
        Show-Options @($Places.Values)
        $where=Read-Choice 'Numbers or all [Enter = not sure]' 'The team changes things only in an approved development target. If you have production only, it stays with plans and files.' { param($text) Get-Selection $text @($Places.Keys) } 'none'
        if ($join.Count -and $hostName -notin @('Copilot','Codex')) {
            if (Read-Yes "`nAlso set up VS Code with extensions for the tools you connect? [y/N]" 'VS Code is an editor. You need it only if you want to edit queries or models there. Not sure? Press Enter.' 'n') { $edit='Code' }
        }
    }
    New-Profile $aim $picked $name $join $where $hostName $edit
}
function Get-HostLabel([string]$Name) {
    for ($i=0;$i -lt $HostsList.Count;$i++) { if ($HostsList[$i] -eq $Name) { return $HostsText[$i] } }
}
function Get-ToolText($Data) {
    $names=@(foreach ($key in $Data.tools) { if ($key -eq 'Other') { $Data.otherTool } else { $Services[$key] } })
    if ($names.Count) { $names -join ', ' } else { 'none' }
}
function Get-PlaceText($Data) {
    if ($Data.goal -ne 'Project') { 'not needed for this goal' }
    elseif ($Data.environments.Count) { ($Data.environments | ForEach-Object { if ($_ -eq 'LocalFiles') { 'files on this PC' } else { $_.ToLowerInvariant() } }) -join ', ' } else { 'NOT STATED' }
}
function Get-NextStep($Data) {
    switch ($Data.goal) {
        'Try' { 'Paste the prompt under "Try it in two minutes" in README.md.' }
        'Kit' { 'First prompt: I am improving this kit. Read AGENTS.md, or ask me for it if you cannot open the repository. Check open pull requests and any saved task record, then propose the next step. Use sample data and start in PLAN.' }
        default { "First prompt: I am working on a Power BI project. My tools are [$(Get-ToolText $Data)]. My environments are [$(Get-PlaceText $Data)]. Ask for my private profile with report template and code style, or none. Start in PLAN and check what each role can access." }
    }
}
function Show-Summary($Data,$Plan,[switch]$Saved) {
    $items=@($Plan.apps)+@($Plan.extensions)
    if ($Plan.devops) { $items+='azure-devops (Azure CLI extension)' }
    Write-Host "`nSummary" -ForegroundColor Cyan
    Write-Host "Your choices   $($Goals[$Data.goal])"
    Write-Host "               Assistant: $(Get-HostLabel $Data.assistant)"
    Write-Host "               Tools: $(Get-ToolText $Data)"
    Write-Host "               Environments: $(Get-PlaceText $Data)"
    Write-Host "Will look for  $(if ($items.Count) { ($items -join ', ')+'. Missing ones are installed only if you type INSTALL.' } else { 'nothing' })"
    Write-Host 'Will not       sign in, change permissions, change business data or publish without asking you'
    Write-Host "Saved in       $file $(if ($Saved) { '(already saved)' } elseif ($Mode -eq 'Configure') { '(saving now)' } else { '(only if you agree)' })"
    Write-Host "Next           $(Get-NextStep $Data)"
}
$save=$false
$ignored=@($PSBoundParameters.Keys | Where-Object { $_ -in @('Goal','Tools','OtherTool','Connect','Environments','Assistant','Editor') })
if ($ignored.Count -and $Mode -notin @('Configure','Plan')) { Write-Warning "Ignoring $($ignored -join ', '). Use these with -Mode Plan or -Mode Configure." }
if ($Mode -in @('Configure','Plan')) {
    $chosen=@()
    if ($Tools) { $chosen=@(Get-Selection $Tools) }
    elseif ($Goal -eq 'Kit') { $chosen=@('GitHub') }
    elseif ($Goal -eq 'Project') { throw 'Supply -Tools all, none or a comma-separated selection.' }
    $links=@()
    if ($PSBoundParameters.ContainsKey('Connect')) { $links=@(if ($Connect -eq 'all') { $chosen | Where-Object { $_ -ne 'Other' } } elseif ("$Connect".Trim()) { Get-Selection $Connect }) }
    elseif ($Goal -eq 'Project') { $links=@($chosen | Where-Object { $_ -ne 'Other' }) }
    $where=@(if ($Environments) { Get-Selection $Environments @($Places.Keys) })
    $profileData=New-Profile $Goal $chosen "$OtherTool".Trim() $links $where $Assistant $Editor
    $save=$Mode -eq 'Configure'
} elseif ($Mode -eq 'Reset' -or !(Test-Path -LiteralPath $file)) {
    if ($Mode -eq 'Check') { throw 'Run the setup interview first.' }
    $profileData=Get-Interview
    $save=$true
} else {
    try { $stored=Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json }
    catch { throw "Cannot read $file. Run Setup.ps1 -Mode Reset to choose again. $($_.Exception.Message)" }
    $profileData=Update-Profile $stored
}
$plan=Get-TeamPlan $profileData
if ($Mode -eq 'Plan') { $plan | ConvertTo-Json -Depth 4; return }
Show-Summary $profileData $plan -Saved:(!$save)
if ($Mode -eq 'Wizard' -and !$save) {
    $change=(Read-Choice "`nPress Enter to continue with these choices, or C to change them" 'Enter keeps the saved choices and moves on to the checks. C asks the questions again. Nothing is replaced until you save.' {
        param($text)
        if ($text.Trim() -notin @('c','keep')) { throw 'Press Enter or type C.' }
        $text.Trim() -eq 'c'
    } 'keep')[0]
    if ($change) {
        $profileData=Get-Interview
        $plan=Get-TeamPlan $profileData
        $save=$true
        Show-Summary $profileData $plan
    }
}
if ($save) {
    if ($Mode -ne 'Configure' -and !(Read-Yes "`nSave these choices on this PC? [Y/n]" 'This saves your answers only, so you do not have to repeat them. It installs and connects nothing. Choose n to leave everything as it was.' 'y')) { Write-Host 'Nothing was saved or changed.'; return }
    [void][IO.Directory]::CreateDirectory($private)
    $profileData | ConvertTo-Json -Depth 4 | Set-Content -Encoding UTF8 -LiteralPath $file
}
if ($Mode -eq 'Configure') { return }
$inventory = @(Get-Inventory $plan)
if ($inventory.Count) {
    $inventory | Format-Table -AutoSize | Out-Host
    Write-Host 'Detection is local only. Remote operations remain UNVERIFIED.'
}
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
$verified=@(); $seen=@()
if ($profileData.connect.Count) {
    Write-Host 'Access setup   /   use your own approved account' -ForegroundColor Cyan
    Write-Host 'Never provide passwords or tokens to an assistant. You can skip any connection.'
    if ((Read-Host 'Walk through access and read-only checks now? [y/N]') -eq 'y') {
        foreach ($service in $profileData.connect) {
            try {
                & (Join-Path $PSScriptRoot 'Connect.ps1') -Service $service | ForEach-Object {
                    Write-Host $_
                    if ("$_" -like 'PROBE OK*') { $verified+="$_" -replace '^PROBE OK \| ','' }
                    if ("$_" -like 'MANUAL*') { $seen+="$_" -replace '^MANUAL \| ','' }
                }
            } catch { Write-Warning "Connection incomplete for $service. See docs/setup.md." }
        }
    }
}
$done=@($verified | ForEach-Object { ($_ -split ' \| ')[0] })
$open=@($profileData.tools | ForEach-Object {
    if ($_ -eq 'Other') { $profileData.otherTool }
    elseif ($_ -in $done) { "$($Services[$_]) beyond that one check" }
    else { $Services[$_] }
})
$system=if ($env:OS -eq 'Windows_NT') { 'Windows' } else { 'not Windows' }
Write-Host "`nWhere you stand" -ForegroundColor Cyan
Write-Host "Tools          $(Get-ToolText $profileData)"
Write-Host "Environments   $(Get-PlaceText $profileData)$(if ($profileData.environments.Count) { ' (your answer)' }). This PC: $system. Assistant: $(Get-HostLabel $profileData.assistant)."
if ($profileData.environments -contains 'Production' -and $profileData.environments -notcontains 'Development') { Write-Host '               No development target, so anything live stays in PLAN.' }
Write-Host 'Integrations   UNVERIFIED. Setup cannot see inside your assistant. Check its connector or tool settings, and docs/hosts.md.'
Write-Host 'Permitted      Nothing beyond reading and planning. Setup grants no permission to change, publish or share.'
Write-Host "Verified       $(if ($verified.Count) { ($verified -join '; ')+'. Seen from this PC, not by the assistant.' } else { 'nothing yet' })"
if ($seen.Count) { Write-Host "               You confirmed yourself: $($seen -join '; ')" }
Write-Host "Unverified     $(if ($open.Count) { ($open -join ', ')+'. Also account permissions, every write and any access by the assistant.' } else { 'account permissions, every write and any access by the assistant' })"
Write-Host "`nNext" -ForegroundColor Cyan
Write-Host $HostGuide[$profileData.assistant]
Write-Host (Get-NextStep $profileData)
if ($profileData.goal -eq 'Kit') { Write-Host 'Optional: scripts/Connect.ps1 -Service GitHub checks that this PC can read the repository.' }
Write-Host 'See docs/hosts.md for the independent reviewer and docs/setup.md for diagnostics.'
