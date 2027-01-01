# Offline. All vendor calls in this test go to local doubles.
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'scripts/Catalog.ps1')
function Assert-True($Test,[string]$Label) { if (!$Test) { throw "Failed - $Label" } }
& (Join-Path $root 'scripts/Handbook.ps1') -Check
foreach ($file in (Get-ChildItem -LiteralPath (Join-Path $root 'scripts') -Filter '*.ps1')) {
    $parseErrors=$null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$null,[ref]$parseErrors)
    Assert-True (!$parseErrors) $file.Name
}
Assert-True ($Services.Count -eq 12 -and @($Services.Keys)[10] -eq 'GitHub' -and @($Services.Keys)[11] -eq 'Other') 'service order'
Assert-True ($HostsList.Count -eq $HostGuide.Count) 'host coverage'
$keys=@($Services.Keys | Where-Object { $_ -ne 'Other' })
for ($mask=0;$mask -lt 2048;$mask++) {
    $selection=@(for ($i=0;$i -lt 11;$i++) { if ($mask -band (1 -shl $i)) { $keys[$i] } })
    $plan=Get-TeamPlan (New-Profile 'Project' $selection '' $selection @() 'ChatGPT' 'Existing')
    $expected=@(foreach ($s in $selection){$Packages[$s]})
    $expected=@($expected | Sort-Object -Unique)
    Assert-True ((@($plan.apps | Sort-Object) -join ',') -eq ($expected -join ',')) "packages $mask"
    Assert-True (!$plan.extensions.Count -and $plan.devops -eq ($selection -contains 'AzureDevOps')) "extension scope $mask"
}
Assert-True ((@(Get-Selection '1,3,1,SQLServer') -join ',') -eq 'PowerBI,SQLServer') 'selection deduplication'
Assert-True ((Get-Selection '11,12') -join ',' -eq 'GitHub,Other') 'two-digit choices'
Assert-True ((Get-Selection all) -notcontains 'Other') 'all leaves out unnamed tools'
foreach ($bad in @('0','-1','13','100','PowerBI;echo','all,none')) {
    $rejected=$false
    try { Get-Selection $bad } catch { $rejected=$true }
    Assert-True $rejected 'invalid selection'
}
$temp=Join-Path ([IO.Path]::GetTempPath()) ('team-test-'+[guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($temp)
$oldPath=$env:PATH
try {
    Copy-Item -LiteralPath (Join-Path $root 'scripts') -Destination $temp -Recurse
    # Rebuild from canonical sources in an isolated checkout, never in the user's tree.
    foreach ($dir in @('hosts','docs','.agents','templates','examples','start','plugins')) {
        Copy-Item -LiteralPath (Join-Path $root $dir) -Destination $temp -Recurse -Force
    }
    Copy-Item -LiteralPath (Join-Path $root 'README.md') -Destination $temp
    $generate=Join-Path $temp 'scripts/Handbook.ps1'
    $kitId=Join-Path $temp 'templates/task/kit.txt'
    $originalId=[IO.File]::ReadAllText($kitId).Trim()
    Assert-True ($originalId -cmatch '^[0-9]+\.[0-9]+\.[0-9]+\+[a-f0-9]{64}$') 'instruction ID format'
    $copies=Join-Path $temp 'copies'
    [void][IO.Directory]::CreateDirectory($copies)
    $lead=Join-Path $copies 'elephant.txt'
    $book=Join-Path $copies 'team.txt'
    $utf8=[Text.UTF8Encoding]::new($false)
    function Expect-Drift([string]$FileName) {
        $rejected=$false
        try { & $generate -Copies $copies }
        catch { $rejected=$_.Exception.Message.Contains($FileName) }
        Assert-True $rejected "missing or mixed file $FileName"
    }
    Expect-Drift 'elephant.txt'
    Copy-Item -LiteralPath (Join-Path $root 'hosts/elephant.txt') -Destination $lead
    Expect-Drift 'team.txt'
    $canonical=[IO.File]::ReadAllText((Join-Path $root 'hosts/team.txt'))
    [IO.File]::WriteAllText($book,($canonical -replace '\r?\n',"`r`n"),$utf8)
    & $generate -Copies $copies
    $unchanged=[IO.File]::ReadAllText($lead)
    [IO.File]::WriteAllText($book,'old handbook',$utf8)
    Expect-Drift 'team.txt'
    Assert-True ([IO.File]::ReadAllText($book) -ceq 'old handbook') 'check is read-only'
    [IO.File]::WriteAllText($book,$canonical,$utf8)
    & $generate -Copies $copies
    Assert-True ([IO.File]::ReadAllText($lead) -ceq $unchanged) 'preserve correct coordinator'
    [IO.File]::AppendAllText((Join-Path $temp 'docs/setup.md'),'test change',$utf8)
    Expect-Drift 'team.txt'
    & $generate
    Assert-True ([IO.File]::ReadAllText($kitId).Trim() -cne $originalId) 'kit change detected'
    Expect-Drift 'team.txt'
    Copy-Item -LiteralPath (Join-Path $temp 'hosts/team.txt') -Destination $book -Force
    & $generate -Copies $copies
    # A damaged or altered skill file is rejected, and generating repairs it.
    $skill=Join-Path $temp 'start/kuchiyose-no-jutsu.zip'
    foreach ($case in @('damaged','renamed','altered')) {
        if ($case -eq 'damaged') { [IO.File]::WriteAllText($skill,'not a zip',$utf8) }
        else {
            $zip=[IO.Compression.ZipFile]::Open($skill,[IO.Compression.ZipArchiveMode]::Update)
            try {
                $zip.GetEntry('skills/kuchiyose-no-jutsu/SKILL.md').Delete()
                $entry=$zip.CreateEntry($(if ($case -eq 'renamed') { 'skills/kuchiyose-no-jutsu/skill.md' } else { 'skills/kuchiyose-no-jutsu/SKILL.md' }))
                $writer=[IO.StreamWriter]::new($entry.Open(),$utf8)
                try { $writer.Write('changed') } finally { $writer.Dispose() }
            } finally { $zip.Dispose() }
        }
        $rejected=$false
        try { & $generate -Check } catch { $rejected=$_.Exception.Message.Contains('kuchiyose-no-jutsu.zip') }
        Assert-True $rejected "skill file $case"
        & $generate
        & $generate -Check
    }
    # Installed copies update by version, so every change raises it and a repeat run does not.
    $version={ [version][IO.File]::ReadAllText((Join-Path $temp 'start/version.txt')).Trim() }
    $before=& $version
    & $generate
    Assert-True ((& $version) -eq $before) 'unchanged plugin keeps its version'
    $synced=Join-Path $temp 'plugins/akatsuki-analytics/skills/kuchiyose-no-jutsu/SKILL.md'
    [IO.File]::AppendAllText($synced,'changed',$utf8)
    $rejected=$false
    try { & $generate -Check } catch { $rejected=$_.Exception.Message.Contains('akatsuki-analytics') }
    Assert-True $rejected 'altered plugin folder'
    & $generate
    & $generate -Check
    Assert-True ((& $version) -gt $before) 'changed plugin gets a higher version'
    Assert-True ([IO.File]::ReadAllText((Join-Path $temp 'README.md')).Contains(" v$(& $version)")) 'front page shows the version'
    [IO.File]::AppendAllText((Join-Path $temp 'hosts/elephant.txt'),'updated',$utf8)
    Expect-Drift 'kit.txt'
    & $generate
    Expect-Drift 'elephant.txt'
    Copy-Item -LiteralPath (Join-Path $temp 'hosts/elephant.txt') -Destination $lead -Force
    & $generate -Copies $copies
    Write-Host 'PASS | instruction ID, missing files, line endings, drift and targeted refresh'
    $setup=Join-Path $temp 'scripts/Setup.ps1'
    $connect=Join-Path $temp 'scripts/Connect.ps1'
    $profilePath=Join-Path $temp 'work/profile.json'
    foreach ($client in $HostsList) {
        $plan=& $setup -Mode Plan -Tools all -Assistant $client | ConvertFrom-Json
        Assert-True ($plan.devops -and $plan.apps.Count -ge 9) "full $client"
        Assert-True ($HostGuide[$client]) "host guide $client"
    }
    Assert-True (!(Test-Path -LiteralPath $profilePath)) 'plan is read-only'
    $wizardAnswers=[Collections.Generic.Queue[string]]::new()
    function Read-Host([string]$Prompt) {
        # Asked only on Windows and only when a listed program is missing, so it depends on the PC.
        if ($Prompt -like 'Type INSTALL*') { return '' }
        if (!$wizardAnswers.Count) { throw "Unexpected prompt $Prompt" }
        $wizardAnswers.Dequeue()
    }
    function Give([string[]]$Values) { foreach ($v in $Values) { $wizardAnswers.Enqueue($v) } }
    function Get-Saved { [IO.File]::ReadAllText($profilePath) }
    # Try is the default. It never asks about tools.
    Give @('?','','','n')
    $output=(& $setup *>&1 | Out-String -Width 4096)
    Assert-True (!(Test-Path -LiteralPath $profilePath) -and !$wizardAnswers.Count) 'decline saves nothing'
    foreach ($part in @('Your choices','Will look for  nothing','Will not','Saved in','Next  ')) { Assert-True ($output.Contains($part)) "summary $part" }
    Assert-True ($output.IndexOf('Summary') -lt $output.IndexOf('Nothing was saved')) 'summary comes before saving'
    Give @('1','2','?','maybe','y')
    & $setup 6>$null
    Assert-True (!$wizardAnswers.Count) 'help at the save question keeps the answers'
    $first=Get-Saved
    Give @('')
    & $setup 6>$null
    Assert-True ($first -ceq (Get-Saved)) 'idempotent'
    Give @('?','C','3','6','n')
    & $setup 6>$null
    Assert-True ($first -ceq (Get-Saved) -and !$wizardAnswers.Count) 'edit then decline keeps the saved file'
    # Kit has no tool question and records GitHub for use only.
    Give @('C','3','6','y')
    $output=(& $setup *>&1 | Out-String -Width 4096)
    $saved=Get-Saved | ConvertFrom-Json
    Assert-True ($saved.goal -eq 'Kit' -and ($saved.tools -join ',') -eq 'GitHub' -and !$saved.connect.Count -and $output -match 'improving this kit') 'kit goal'
    # Project keeps used, connected and unlisted tools apart. Blank tool answers ask again.
    Give @('C','2','1','','1,3,11,12','bad;name','Tableau, Looker','4','2','3','n','y','n')
    $output=(& $setup *>&1 | Out-String -Width 4096)
    $saved=Get-Saved | ConvertFrom-Json
    Assert-True (!$wizardAnswers.Count -and ($saved.tools -join ',') -eq 'PowerBI,SQLServer,GitHub,Other' -and $saved.otherTool -eq 'Tableau, Looker') 'used tools'
    Assert-True (($saved.connect -join ',') -eq 'SQLServer' -and ($saved.environments -join ',') -eq 'Production') 'connected tool and environment'
    Assert-True (((Get-TeamPlan $saved).apps -join ',') -eq 'Microsoft.Sqlcmd') 'only the connected tool is planned'
    foreach ($part in @('Tools  ','Environments  ','Integrations   UNVERIFIED','Permitted  ','Verified       nothing yet','Unverified  ','No development target')) { Assert-True ($output.Contains($part)) "status $part" }
    Assert-True ($output.Contains('Tableau, Looker')) 'unlisted tool is reported'
    # A 0.3 or 0.4 profile keeps its plan and its file.
    '{"schema":1,"tools":["PowerBI","AzureDevOps"],"assistant":"Copilot","editor":"Code"}' | Set-Content -Encoding UTF8 -LiteralPath $profilePath
    $old=Get-Saved
    $plan=Get-TeamPlan ($old | ConvertFrom-Json)
    Assert-True (($plan.apps -join ',') -eq 'Microsoft.VisualStudioCode,Microsoft.PowerBI,DaxStudio.DaxStudio,Microsoft.AzureCLI,Git.Git' -and $plan.devops -and ($plan.extensions -join ',') -eq 'GitHub.copilot-chat,analysis-services.powerbi-modeling-mcp') 'old profile plan'
    & $setup -Mode Check 6>$null
    Give @('','n')
    & $setup 6>$null
    Assert-True ($old -ceq (Get-Saved)) 'old profile is not rewritten'
    # Command line. The 0.4 form still means use and connect.
    $plan=& $setup -Mode Plan -Tools 'PowerBI' -Assistant ChatGPT | ConvertFrom-Json
    Assert-True ($plan.apps.Count -eq 3) '0.4 command'
    foreach ($case in @(
        @{Goal='Try'},@{Goal='Kit'},@{Goal='Try';Tools='none'},@{Goal='Project';Tools='PowerBI,Fabric';Connect='none'},
        @{Goal='Project';Tools='Other';OtherTool='Tableau'})) {
        Assert-True (!(& $setup -Mode Plan @case | ConvertFrom-Json).apps.Count) 'nothing to install'
    }
    $plan=& $setup -Mode Plan -Goal Kit -Connect GitHub | ConvertFrom-Json
    Assert-True (($plan.apps -join ',') -eq 'Git.Git') 'kit can connect GitHub'
    $plan=& $setup -Mode Plan -Tools 'PowerBI,Other' -OtherTool X -Connect all | ConvertFrom-Json
    Assert-True ($plan.apps.Count -eq 3) 'connect all leaves out other'
    # What the person reads must match what is stored, whatever case was typed.
    $labels=@{ChatGPT='ChatGPT (browser or app)';Claude='Claude (browser or app)';M365='Microsoft 365 Copilot (browser or app)';Copilot='GitHub Copilot in VS Code';Codex='Codex in VS Code';ClaudeCode='Claude Code';Existing='Another assistant, or not sure yet';Manual='No assistant, just the written guides'}
    foreach ($client in $HostsList) {
        $output=(& $setup -Mode Configure -Goal kit -Assistant $client.ToLowerInvariant() *>&1 | Out-String -Width 4096)
        $saved=Get-Saved | ConvertFrom-Json
        Assert-True ($output -match [regex]::Escape("Assistant: $($labels[$client])") -and $saved.assistant -ceq $client -and $saved.goal -ceq 'Kit') "label $client"
        Assert-True ($output -match 'saving now') 'configure says it saves'
    }
    # Order of the listed choices. Changing it changes what a typed number means.
    Assert-True (($HostsList -join ',') -eq 'ChatGPT,Claude,M365,Copilot,Codex,ClaudeCode,Existing,Manual') 'host order'
    Assert-True ((@($Goals.Keys) -join ',') -eq 'Try,Project,Kit' -and (@($Places.Keys) -join ',') -eq 'Development,Test,Production,LocalFiles') 'goal and environment order'
    Assert-True ($Places['Development'] -match '^A development' -and $Places['Test'] -match '^A test' -and $Places['Production'] -eq 'Production' -and $Places['LocalFiles'] -match '^Files') 'environment labels'
    # A connected project names what will be looked for. Enter at the connect question means none.
    $output=(& $setup -Mode Configure -Tools ' PowerBI , SQLServer ' -Connect SQLServer -Environments 'Production,LocalFiles' *>&1 | Out-String -Width 4096)
    Assert-True ($output -match 'Will look for  Microsoft\.Sqlcmd\. Missing ones are installed only if you type INSTALL' -and $output -match 'production, files on this PC') 'summary lists the plan'
    Give @('C','2','1','1,12',' Tableau ','','1,2','y')
    & $setup 6>$null
    $saved=Get-Saved | ConvertFrom-Json
    Assert-True (!$wizardAnswers.Count -and !$saved.connect.Count -and $saved.otherTool -ceq 'Tableau') 'enter connects nothing'
    $plan=Get-TeamPlan (New-Profile 'Project' @('PowerBI','SQLServer') '' @('SQLServer') @() 'Copilot' 'Code')
    Assert-True (($plan.extensions -join ',') -eq 'GitHub.copilot-chat,ms-mssql.mssql') 'no extension for an unconnected tool'
    Assert-True (!(& $setup -Mode Plan -Tools PowerBI -Connect '' | ConvertFrom-Json).apps.Count) 'empty connect means none'
    foreach ($name in @(('a'*80),'Tableau, Looker','9 Lives')) { Assert-True (Test-OtherName $name) "accept name $name" }
    foreach ($name in @('',('a'*81),'-x','.x',"caf$([char]233)","a`n",'a;b','$(x)')) { Assert-True (!(Test-OtherName $name)) "reject name $name" }
    $output=(& $setup -Mode Configure -Goal Try -Assistant Claude *>&1 | Out-String -Width 4096)
    Assert-True ($output.Contains('Will not       sign in, change permissions, change business data or publish without asking you')) 'will not text'
    Give @('')
    $output=(& $setup *>&1 | Out-String -Width 4096)
    Assert-True ($output.Contains('Permitted      Nothing beyond reading and planning. Setup grants no permission to change, publish or share.')) 'permitted text'
    # Only the exact word installs.
    $source=[IO.File]::ReadAllText($setup)
    Assert-True ($source -match "or Enter to skip'\) -ceq 'INSTALL'\) \{\s+Install-Selections" -and ([regex]::Matches($source,'Install-Selections')).Count -eq 1) 'install gate'
    $output=(& $setup -Mode Check -Goal Kit *>&1 | Out-String -Width 4096)
    Assert-True ($output -match 'Ignoring Goal') 'ignored options are reported'
    foreach ($case in @(
        @{},@{Goal='Try';Environments='Production'},@{Goal='Kit';Environments='Test'},@{Goal='Try';Tools='PowerBI'},@{Goal='Try';Connect='PowerBI'},@{Goal='Kit';Tools='PowerBI'},
        @{Tools='PowerBI';Connect='Fabric'},@{Tools='Other'},@{Tools='PowerBI';OtherTool='X'},
        @{Tools='Other';OtherTool='X';Connect='Other'},@{Tools='Other';OtherTool='a|b'},@{Tools='PowerBI';Environments='Moon'})) {
        $rejected=$false
        try { & $setup -Mode Plan @case } catch { $rejected=$true }
        Assert-True $rejected "reject $($case | ConvertTo-Json -Compress)"
    }
    & $setup -Mode Configure -Tools 'PowerBI,HaloITSM' -Assistant Copilot 6>$null
    $saved=Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    Assert-True ($saved.tools.Count -eq 2 -and $saved.editor -eq 'Code' -and @($saved.PSObject.Properties).Count -eq 8) 'local selection fields'
    $saved.tools=@('bad')
    $saved | ConvertTo-Json | Set-Content -LiteralPath $profilePath
    $rejected=$false
    try { & $setup -Mode Check 6>$null } catch { $rejected=$true }
    Assert-True $rejected 'tampered profile'
    [IO.File]::WriteAllText($profilePath,'{broken',$utf8)
    $message=''
    try { & $setup -Mode Check 6>$null } catch { $message=$_.Exception.Message }
    Assert-True ($message -match 'Mode Reset') 'damaged profile names the repair'
    if ($env:OS -eq 'Windows_NT') {
        # Opening Start.cmd inside a ZIP gives Windows that one file only.
        $alone=Join-Path $temp 'Kit (1) & copy'
        [void][IO.Directory]::CreateDirectory($alone)
        $launcher=Join-Path $alone 'Start.cmd'
        Copy-Item -LiteralPath (Join-Path $root 'Start.cmd') -Destination $launcher
        $empty=Join-Path $temp 'empty.txt'
        [IO.File]::WriteAllText($empty,'')
        $started=Start-Process -FilePath $launcher -RedirectStandardInput $empty -RedirectStandardOutput (Join-Path $temp 'start.log') -Wait -PassThru -WindowStyle Hidden
        Assert-True ($started.ExitCode -eq 1 -and [IO.File]::ReadAllText((Join-Path $temp 'start.log')) -match 'Extract the whole ZIP') 'launcher inside a ZIP'
    }
    Give @('1','3','y')
    & $setup -Mode Reset 6>$null

    $log=Join-Path $temp 'probe.log'
    $env:TEAM_TEST_LOG=$log
    foreach ($program in @('az','acli','sqlcmd','snow','databricks','dbt','code','winget','git')) {
        $stub=Join-Path $temp $program
        if ($env:OS -eq 'Windows_NT') {
            @('@echo off','echo %* >> "%TEAM_TEST_LOG%"','echo PRIVATE_TEST_VALUE','exit /b %TEAM_TEST_RESULT%') | Set-Content -Encoding ASCII -LiteralPath ($stub+'.cmd')
        } else {
            @('#!/bin/sh','echo "$*" >> "$TEAM_TEST_LOG"','echo PRIVATE_TEST_VALUE','exit "$TEAM_TEST_RESULT"') | Set-Content -Encoding ASCII -LiteralPath $stub
            & chmod +x $stub
        }
    }
    $env:PATH=$temp
    $env:TEAM_TEST_RESULT='0'
    foreach ($program in @('az','acli','sqlcmd','snow','databricks','dbt','code','winget','git')){
        Assert-True ((Split-Path -Parent (Find-Application $program)) -eq $temp) "stub $program"
    }
    'name: example' | Set-Content -LiteralPath (Join-Path $temp 'dbt_project.yml')
    $guid='00000000-0000-0000-0000-000000000001'
    $answersByTool=@{
        PowerBI=@('n',$guid);Fabric=@('n',$guid);SQLServer=@('db\instance','sample')
        Snowflake=@('dev');Databricks=@('dev');dbt=@($temp,'dev','y')
        Jira=@('n','DEMO-1');Confluence=@('n','123456');HaloITSM=@('y');AzureDevOps=@('n','example','sandbox');GitHub=@('example/kit')
    }
    foreach ($service in $keys) {
        Give @('y')
        Give $answersByTool[$service]
        $output=(& $connect -Service $service *>&1 | Out-String -Width 4096)
        Assert-True ($output -notmatch 'PRIVATE_TEST_VALUE') 'suppress probe output'
        if ($service -eq 'HaloITSM') { Assert-True ($output -match 'MANUAL') 'human only' }
        else { Assert-True ($output -match 'PROBE OK') "probe $service $output" }
        Assert-True (!$wizardAnswers.Count) 'consumed prompts'
    }
    # Exact commands, so a check can never quietly turn into a change.
    $sent=@(
        "rest --method get --url https://api.powerbi.com/v1.0/myorg/groups/$guid --resource https://analysis.windows.net/powerbi/api --output none"
        "rest --method get --url https://api.fabric.microsoft.com/v1/workspaces/$guid --resource https://api.fabric.microsoft.com --output none"
        '-E -S db\instance -d sample -l 8 -b -Q SELECT 1 AS AccessCheck;'
        'connection test --connection dev'
        'current-user me --profile dev'
        'debug --target dev'
        'jira workitem view DEMO-1 --fields summary'
        'confluence page view --id 123456'
        'devops project show --organization https://dev.azure.com/example --project sandbox --output none'
        '-c core.askPass= ls-remote --heads https://github.com/example/kit.git'
    )
    $got=@(Get-Content -LiteralPath $log | ForEach-Object { ($_ -replace '"','').Trim() })
    Assert-True (($got -join "`n") -ceq ($sent -join "`n")) "vendor commands $($got -join ' / ')"
    Assert-True ([IO.File]::ReadAllText($connect).Contains("AZURE_EXTENSION_USE_DYNAMIC_INSTALL='no'")) 'no silent extension install'
    $env:TEAM_TEST_RESULT='5'
    Give @('y','dev')
    $output=(& $connect -Service Snowflake *>&1 | Out-String -Width 4096)
    Assert-True ($output -match 'UNVERIFIED' -and $output -notmatch 'PROBE OK') 'nonzero exit'
    Give @('y','n','bad&command')
    $rejected=$false
    try { & $connect -Service PowerBI 6>$null } catch { $rejected=$true }
    Assert-True $rejected 'reject invalid workspace'
    Give @('y','n','https://example.atlassian.net/wiki/pages/123456')
    $rejected=$false
    try { & $connect -Service Confluence 6>$null } catch { $rejected=$true }
    Assert-True $rejected 'reject a page address in place of its number'
    Assert-True (@(Get-Content -LiteralPath $log).Count -eq 11) 'no call on invalid target'
    # A corrected connection must be usable after a failed attempt. End on the
    # verified retry so shell wrappers see its result instead of the test failure.
    $env:TEAM_TEST_RESULT='0'
    Give @('y','dev')
    $output=(& $connect -Service Snowflake *>&1 | Out-String -Width 4096)
    Assert-True ($output -match 'PROBE OK' -and $LASTEXITCODE -eq 0) 'retry after failure'
    # A successful check reaches the closing status with the right scope.
    & $setup -Mode Configure -Tools GitHub -Assistant Claude 6>$null
    Give @('','y','y','example/kit')
    $output=(& $setup *>&1 | Out-String -Width 4096)
    Assert-True (!$wizardAnswers.Count -and $output -match 'Verified       GitHub \| branch names read \| readable from this PC, account access not shown\. Seen from this PC, not by the assistant\.' -and
        $output -match 'Unverified     GitHub beyond that one check\. Also account permissions, every write and any access by the assistant\.') "verified status $output"
    & $setup -Mode Configure -Tools HaloITSM -Assistant Claude 6>$null
    Give @('','y','y','y')
    $output=(& $setup *>&1 | Out-String -Width 4096)
    Assert-True (!$wizardAnswers.Count -and $output -match 'Verified       nothing yet' -and $output -match 'You confirmed yourself: HaloITSM' -and $output -match 'Unverified     HaloITSM') 'manual check is reported but not verified'
    # The read check must silence every sign-in prompt, then restore the settings.
    $before=@($env:GIT_ASKPASS,$env:GIT_TERMINAL_PROMPT,$env:GCM_INTERACTIVE)
    $env:GIT_ASKPASS='ask'; $env:GIT_TERMINAL_PROMPT='1'; $env:GCM_INTERACTIVE='auto'
    function Invoke-GitSpy { $script:spy="$env:GIT_TERMINAL_PROMPT|$env:GCM_INTERACTIVE|$env:GIT_ASKPASS|$args"; $global:LASTEXITCODE=0 }
    function Find-Spy { 'Invoke-GitSpy' }
    $text=[IO.File]::ReadAllText($connect).Replace('. (Join-Path $PSScriptRoot ''Catalog.ps1'')','').Replace('Find-Application','Find-Spy')
    Give @('y','example/kit')
    & ([scriptblock]::Create($text)) -Service GitHub *> $null
    Assert-True ($spy -eq '0|never||-c core.askPass= ls-remote --heads https://github.com/example/kit.git') "quiet read $spy"
    Assert-True ($env:GIT_ASKPASS -eq 'ask' -and $env:GIT_TERMINAL_PROMPT -eq '1' -and $env:GCM_INTERACTIVE -eq 'auto') 'settings restored'
    $env:GIT_ASKPASS=$before[0]; $env:GIT_TERMINAL_PROMPT=$before[1]; $env:GCM_INTERACTIVE=$before[2]
    foreach ($bad in @('example','example/kit;x','../kit')) {
        Give @('y',$bad)
        $rejected=$false
        try { & $connect -Service GitHub 6>$null } catch { $rejected=$true }
        Assert-True $rejected 'reject repository name'
    }
    $rejected=$false
    try { & $connect -Service Other } catch { $rejected=$true }
    Assert-True $rejected 'unlisted tools have no check'
    if ($env:OS -eq 'Windows_NT') {
        $plan=Get-TeamPlan (New-Profile 'Project' @('SQLServer') '' @('SQLServer') @() 'Copilot' 'Code')
        $inventory=@(Get-Inventory $plan)
        Assert-True (@($inventory | Where-Object State -eq 'DETECTED').Count -eq 2) 'existing VS Code and sqlcmd'
        Install-Selections $inventory *> $null
        $calls=Get-Content -LiteralPath $log -Raw
        Assert-True ($calls -match '--install-extension GitHub.copilot-chat' -and $calls -match '--install-extension ms-mssql.mssql') 'selected extensions'
        Assert-True ($calls -notmatch 'install --id') 'skip existing apps'
    }
    Write-Host 'PASS | 2048 tool subsets, 8 hosts, 3 goals, profile lifecycle and upgrade, 10 simulated probes and manual HaloITSM'
} finally {
    $env:PATH=$oldPath
    $env:TEAM_TEST_RESULT=$null
    $env:TEAM_TEST_LOG=$null
    Remove-Item -LiteralPath $temp -Recurse -Force
}
