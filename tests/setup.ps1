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
Assert-True ($Services.Count -eq 9) 'service count'
Assert-True ($HostsList.Count -eq $HostGuide.Count) 'host coverage'
$keys=@($Services.Keys)
for ($mask=0;$mask -lt 512;$mask++) {
    $selection=@(for ($i=0;$i -lt 9;$i++) { if ($mask -band (1 -shl $i)) { $keys[$i] } })
    $plan=Get-TeamPlan ([pscustomobject]@{schema=1;tools=$selection;assistant='ChatGPT';editor='Existing'})
    $expected=@(foreach ($s in $selection){$Packages[$s]})
    $expected=@($expected | Sort-Object -Unique)
    Assert-True ((@($plan.apps | Sort-Object) -join ',') -eq ($expected -join ',')) "packages $mask"
    Assert-True (!$plan.extensions.Count -and $plan.devops -eq ($selection -contains 'AzureDevOps')) "extension scope $mask"
}
Assert-True ((@(Get-Selection '1,3,1,SQLServer') -join ',') -eq 'PowerBI,SQLServer') 'selection deduplication'
foreach ($bad in @('0','-1','10','PowerBI;echo','all,none')) {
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
    foreach ($dir in @('hosts','docs','.agents','templates')) {
        Copy-Item -LiteralPath (Join-Path $root $dir) -Destination $temp -Recurse -Force
    }
    $generate=Join-Path $temp 'scripts/Handbook.ps1'
    $kitId=Join-Path $temp 'templates/task/kit.txt'
    $originalId=[IO.File]::ReadAllText($kitId).Trim()
    Assert-True ($originalId -cmatch '^0\.4\.0\+[a-f0-9]{64}$') 'instruction ID format'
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
        if (!$wizardAnswers.Count) { throw "Unexpected prompt $Prompt" }
        $wizardAnswers.Dequeue()
    }
    function Give([string[]]$Values) { foreach ($v in $Values) { $wizardAnswers.Enqueue($v) } }
    Give @('none','1','n','n')
    & $setup 6>$null
    Assert-True (!(Test-Path -LiteralPath $profilePath)) 'decline saves nothing'
    Give @('none','2','n','y')
    & $setup 6>$null
    $first=[IO.File]::ReadAllText($profilePath)
    & $setup 6>$null
    Assert-True ($first -ceq [IO.File]::ReadAllText($profilePath)) 'idempotent'
    & $setup -Mode Configure -Tools 'PowerBI,HaloITSM' -Assistant Copilot 6>$null
    $saved=Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    Assert-True ($saved.tools.Count -eq 2 -and $saved.editor -eq 'Code' -and @($saved.PSObject.Properties).Count -eq 4) 'local selection fields'
    $saved.tools=@('bad')
    $saved | ConvertTo-Json | Set-Content -LiteralPath $profilePath
    $rejected=$false
    try { & $setup -Mode Check 6>$null } catch { $rejected=$true }
    Assert-True $rejected 'tampered profile'
    Give @('none','4','n','y')
    & $setup -Mode Reset 6>$null

    $log=Join-Path $temp 'probe.log'
    $env:TEAM_TEST_LOG=$log
    foreach ($program in @('az','acli','sqlcmd','snow','databricks','dbt','code','winget')) {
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
    foreach ($program in @('az','acli','sqlcmd','snow','databricks','dbt','code','winget')){
        Assert-True ((Split-Path -Parent (Find-Application $program)) -eq $temp) "stub $program"
    }
    'name: example' | Set-Content -LiteralPath (Join-Path $temp 'dbt_project.yml')
    $guid='00000000-0000-0000-0000-000000000001'
    $answersByTool=@{
        PowerBI=@('n',$guid);Fabric=@('n',$guid);SQLServer=@('db\instance','sample')
        Snowflake=@('dev');Databricks=@('dev');dbt=@($temp,'dev','y')
        Jira=@('n','DEMO-1');HaloITSM=@('y');AzureDevOps=@('n','example','sandbox')
    }
    foreach ($service in $keys) {
        Give @('y')
        Give $answersByTool[$service]
        $output=(& $connect -Service $service *>&1 | Out-String)
        Assert-True ($output -notmatch 'PRIVATE_TEST_VALUE') 'suppress probe output'
        if ($service -eq 'HaloITSM') { Assert-True ($output -match 'MANUAL') 'human only' }
        else { Assert-True ($output -match 'PROBE OK') "probe $service $output" }
        Assert-True (!$wizardAnswers.Count) 'consumed prompts'
    }
    Assert-True (@(Get-Content -LiteralPath $log).Count -eq 8) '8 vendor probes'
    $env:TEAM_TEST_RESULT='5'
    Give @('y','dev')
    $output=(& $connect -Service Snowflake *>&1 | Out-String)
    Assert-True ($output -match 'UNVERIFIED' -and $output -notmatch 'PROBE OK') 'nonzero exit'
    Give @('y','n','bad&command')
    $rejected=$false
    try { & $connect -Service PowerBI 6>$null } catch { $rejected=$true }
    Assert-True $rejected 'reject invalid workspace'
    Assert-True (@(Get-Content -LiteralPath $log).Count -eq 9) 'no call on invalid target'
    # A corrected connection must be usable after a failed attempt. End on the
    # verified retry so shell wrappers see its result instead of the test failure.
    $env:TEAM_TEST_RESULT='0'
    Give @('y','dev')
    $output=(& $connect -Service Snowflake *>&1 | Out-String)
    Assert-True ($output -match 'PROBE OK' -and $LASTEXITCODE -eq 0) 'retry after failure'
    if ($env:OS -eq 'Windows_NT') {
        $plan=Get-TeamPlan ([pscustomobject]@{schema=1;tools=@('SQLServer');assistant='Copilot';editor='Code'})
        $inventory=@(Get-Inventory $plan)
        Assert-True (@($inventory | Where-Object State -eq 'DETECTED').Count -eq 2) 'existing VS Code and sqlcmd'
        Install-Selections $inventory *> $null
        $calls=Get-Content -LiteralPath $log -Raw
        Assert-True ($calls -match '--install-extension GitHub.copilot-chat' -and $calls -match '--install-extension ms-mssql.mssql') 'selected extensions'
        Assert-True ($calls -notmatch 'install --id') 'skip existing apps'
    }
    Write-Host 'PASS | 512 tool subsets, 8 hosts, profile lifecycle, 8 simulated probes and manual HaloITSM'
} finally {
    $env:PATH=$oldPath
    $env:TEAM_TEST_RESULT=$null
    $env:TEAM_TEST_LOG=$null
    Remove-Item -LiteralPath $temp -Recurse -Force
}
