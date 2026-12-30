# One probe per run. Profiles cannot supply commands, arguments or URLs.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Service)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'Catalog.ps1')
if ($Service -notin $Services.Keys -or $Service -eq 'Other') { throw 'Unknown service.' }
function Read-Field([string]$Prompt,[string]$Pattern='^[A-Za-z0-9_][A-Za-z0-9_.-]{0,127}$') {
    $value=Read-Host $Prompt
    if ($value -cnotmatch $Pattern) { throw 'Invalid identifier. For other formats use your approved client.' }
    $value
}
function Invoke-Login([string[]]$Options) {
    if ((Read-Host "Start $cli interactive sign-in on this device? [y/N]") -ne 'y') { return }
    & $exe @Options | Out-Host
    if ($LASTEXITCODE -ne 0) { throw 'Sign-in did not complete.' }
}
function Invoke-Probe([string[]]$Options,[string]$Operation,[string]$Scope='local CLI identity only') {
    $ErrorActionPreference='Continue'
    # Windows PowerShell can report failure when a working program writes a notice. Trust its exit code.
    $global:LASTEXITCODE=-1
    & $exe @Options *> $null
    if ($LASTEXITCODE -eq 0) { Write-Output "PROBE OK | $Service | $Operation | $Scope" }
    else { Write-Warning "UNVERIFIED | $Service | $Operation | exit $LASTEXITCODE. Check account and target in the vendor client." }
}
Write-Host "$($Services[$Service])   /   use an approved test target. Check the active account first."
if ((Read-Host 'Start this access step? [y/N]') -ne 'y') { Write-Host "SKIPPED | $Service"; return }
if ($Service -eq 'HaloITSM') {
    Write-Host 'Use your approved HaloITSM portal and SSO. Open an authorized test ticket without editing it.'
    if ((Read-Host 'Could you read the intended test ticket? [y/N]') -eq 'y') {
        Write-Output 'MANUAL | HaloITSM | human ticket view only. Agent access is UNVERIFIED.'
    } else { Write-Warning 'UNVERIFIED | HaloITSM | ticket read' }
    return
}
$cli = @{PowerBI='az';Fabric='az';AzureDevOps='az';SQLServer='sqlcmd';Snowflake='snow';Databricks='databricks';dbt='dbt';Jira='acli';Confluence='acli';GitHub='git'}[$Service]
$exe=Find-Application $cli
if (!$exe) { Write-Warning "UNAVAILABLE | $Service | $cli. Reopen setup after installation."; return }
Write-Host "Using $exe"
if ($cli -eq 'az') { Invoke-Login @('login','--allow-no-subscriptions','--output','none') }
switch ($Service) {
    { $_ -in @('PowerBI','Fabric') } {
        $id=Read-Field 'Approved workspace GUID to read' '^[A-Fa-f0-9]{8}(-[A-Fa-f0-9]{4}){3}-[A-Fa-f0-9]{12}$'
        $resource='https://analysis.windows.net/powerbi/api'
        $url="https://api.powerbi.com/v1.0/myorg/groups/$id"
        if ($Service -eq 'Fabric') {
            $resource='https://api.fabric.microsoft.com'
            $url="$resource/v1/workspaces/$id"
        }
        Invoke-Probe @('rest','--method','get','--url',$url,'--resource',$resource,'--output','none') 'workspace metadata GET'
    }
    AzureDevOps {
        $org=Read-Field 'Organization slug' '^[a-zA-Z0-9][a-zA-Z0-9-]{0,49}$'
        $project=Read-Field 'Project ID or simple name'
        $old=$env:AZURE_EXTENSION_USE_DYNAMIC_INSTALL
        try {
            $env:AZURE_EXTENSION_USE_DYNAMIC_INSTALL='no'
            Invoke-Probe @('devops','project','show','--organization',"https://dev.azure.com/$org",'--project',$project,'--output','none') 'project metadata'
        } finally { $env:AZURE_EXTENSION_USE_DYNAMIC_INSTALL=$old }
    }
    SQLServer {
        $server=Read-Field 'Server (host, host\instance or host,port)' '^[a-zA-Z0-9][a-zA-Z0-9.-]*(\\[a-zA-Z0-9_]+|,[0-9]{1,5})?$'
        $db=Read-Field 'Database name'
        Invoke-Probe @('-E','-S',$server,'-d',$db,'-l','8','-b','-Q','SELECT 1 AS AccessCheck;') 'integrated connection and SELECT 1'
    }
    Snowflake {
        Write-Host 'Use an approved SSO profile. If needed run snow connection add in a separate terminal first.'
        $profileName=Read-Field 'Snowflake CLI connection name'
        Invoke-Probe @('connection','test','--connection',$profileName) 'profile connection test'
    }
    Databricks {
        Write-Host 'For a new profile, sign in separately with databricks auth login --host <workspace-url> --profile <name>.'
        $profileName=Read-Field 'Databricks CLI profile name'
        Invoke-Probe @('current-user','me','--profile',$profileName) 'workspace identity'
    }
    dbt {
        Write-Host 'dbt debug uses project configuration, can create local logs and may incur warehouse cost.'
        $folder=Read-Host 'Trusted local dbt project folder (absolute path)'
        if (!$folder -or ![IO.Path]::IsPathRooted($folder) -or !(Test-Path -LiteralPath (Join-Path $folder 'dbt_project.yml') -PathType Leaf)) { throw 'Missing dbt project.' }
        $target=Read-Field 'Approved development target'
        if ((Read-Host 'Run dbt debug for that target? [y/N]') -ne 'y') { Write-Host 'SKIPPED | dbt'; return }
        Push-Location -LiteralPath $folder
        try { Invoke-Probe @('debug','--target',$target) 'development target debug' } finally { Pop-Location }
    }
    GitHub {
        $repo=Read-Field 'Repository to read, as owner/name' '^[A-Za-z0-9][A-Za-z0-9-]{0,38}/[A-Za-z0-9_.-]{1,100}$'
        $quiet=@{GIT_TERMINAL_PROMPT='0';GCM_INTERACTIVE='never';GIT_ASKPASS=$null;SSH_ASKPASS=$null}
        $saved=@{}
        foreach ($key in $quiet.Keys) { $saved[$key]=[Environment]::GetEnvironmentVariable($key) }
        try {
            # Never open a sign-in window from a read check.
            foreach ($key in $quiet.Keys) { [Environment]::SetEnvironmentVariable($key,$quiet[$key]) }
            Invoke-Probe @('-c','core.askPass=','ls-remote','--heads',"https://github.com/$repo.git") 'branch names read' 'readable from this PC, account access not shown'
        } finally { foreach ($key in $saved.Keys) { [Environment]::SetEnvironmentVariable($key,$saved[$key]) } }
    }
    Jira {
        Invoke-Login @('jira','auth','login','--web')
        $key=Read-Field 'Approved test issue key' '^[A-Z][A-Z0-9_]*-[1-9][0-9]*$'
        Invoke-Probe @('jira','workitem','view',$key,'--fields','summary') 'issue summary read'
    }
    Confluence {
        # Its sign-in is separate from Jira's, even in the same program.
        Invoke-Login @('confluence','auth','login','--web')
        $page=Read-Field 'Approved test page ID (the number in its web address)' '^[1-9][0-9]{0,18}$'
        Invoke-Probe @('confluence','page','view','--id',$page) 'page read'
    }
}
