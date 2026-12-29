# Static catalog. Profiles contain selections only. Never load commands from a profile.
$Services = [ordered]@{
    'PowerBI'    = 'Power BI Desktop and Service'
    'Fabric'     = 'Microsoft Fabric'
    'SQLServer'  = 'Microsoft SQL Server'
    'Snowflake'  = 'Snowflake'
    'Databricks' = 'Databricks'
    'dbt'        = 'dbt'
    'Jira'       = 'Jira Cloud'
    'HaloITSM'   = 'HaloITSM'
    'AzureDevOps'= 'Azure DevOps Services'
}
$HostsList = @('ChatGPT','Claude','Copilot','M365','Codex','ClaudeCode','Existing','Manual')
$HostsText = @('ChatGPT Project','Claude Project','GitHub Copilot Enterprise in VS Code','Microsoft 365 Copilot','Codex in VS Code','Claude Code (existing client)','Other AI assistant','Manual / no assistant')
$HostGuide = @{
    ChatGPT='Create a ChatGPT Project. Copy hosts/elephant.txt to Project instructions. Add hosts/team.txt as a project source.'
    Claude='Create a Claude Project. Copy hosts/elephant.txt to project instructions. Add hosts/team.txt to project knowledge.'
    Copilot='Open this folder in VS Code. Sign in with your licensed GitHub account and select Elephant in Copilot Chat.'
    M365='Open Agent Builder in Microsoft 365 Copilot. Configure Elephant with hosts/elephant.txt and hosts/team.txt.'
    Codex='Sign in to Codex in VS Code and open this folder. Start with AGENTS.md.'
    ClaudeCode='Start your approved Claude Code client in this folder. CLAUDE.md imports AGENTS.md.'
    Existing='Load hosts/elephant.txt and hosts/team.txt in an approved conversation.'
    Manual='Use templates/task and the checklists in hosts/team.txt.'
}
$PackageMap = [ordered]@{
    'Microsoft.VisualStudioCode' = 'code'
    'Git.Git' = 'git'
    'Microsoft.AzureCLI' = 'az'
    'Microsoft.PowerBI' = 'PBIDesktop'
    'DaxStudio.DaxStudio' = 'DaxStudio'
    'Microsoft.Sqlcmd' = 'sqlcmd'
    'Snowflake.SnowflakeCLI' = 'snow'
    'Databricks.DatabricksCLI' = 'databricks'
    'dbtLabs.dbt' = 'dbt'
    'Atlassian.AtlassianCLI' = 'acli'
}
$Packages = @{
    PowerBI=@('Microsoft.PowerBI','DaxStudio.DaxStudio','Microsoft.AzureCLI')
    Fabric=@('Microsoft.AzureCLI')
    SQLServer=@('Microsoft.Sqlcmd')
    Snowflake=@('Snowflake.SnowflakeCLI')
    Databricks=@('Databricks.DatabricksCLI')
    dbt=@('dbtLabs.dbt')
    Jira=@('Atlassian.AtlassianCLI')
    HaloITSM=@()
    AzureDevOps=@('Git.Git','Microsoft.AzureCLI')
}
$Extensions = @{
    PowerBI='analysis-services.powerbi-modeling-mcp'
    SQLServer='ms-mssql.mssql'
    Fabric='fabric.vscode-fabric'
    Snowflake='snowflake.snowflake-vsc'
    Databricks='databricks.databricks'
    dbt='dbtlabsinc.dbt'
    Jira='atlassian.atlascode'
}
function Get-Selection([string]$Answer) {
    $keys = @($Services.Keys)
    if ($Answer -eq 'all') { return $keys }
    if ($Answer -eq 'none') { return }
    if ([string]::IsNullOrWhiteSpace($Answer)) { throw 'Choose numbers, all or none.' }
    $items = foreach ($token in ($Answer.Trim() -split '[,\s]+')) {
        if ($token -match '^[1-9]$') { $keys[[int]$token - 1] }
        elseif ($keys -contains $token) { $keys | Where-Object { $_ -eq $token } }
        else { throw "Unknown tool '$token'. Use the listed numbers or names." }
    }
    $items | Select-Object -Unique
}
function Get-TeamPlan($Profile) {
    if ($Profile.schema -ne 1 -or $Profile.assistant -notin $HostsList -or
        $Profile.editor -notin @('Code','Existing') -or $Profile.tools -isnot [array]) {
        throw 'Invalid local profile. Run Setup.ps1 -Mode Reset to choose again.'
    }
    $apps = @()
    $addons = @()
    if ($Profile.editor -eq 'Code') { $apps += 'Microsoft.VisualStudioCode' }
    if ($Profile.assistant -eq 'Copilot') { $addons += 'GitHub.copilot-chat' }
    if ($Profile.assistant -eq 'Codex') { $addons += 'openai.chatgpt' }
    if ($addons.Count -and $Profile.editor -ne 'Code') { throw 'Selected assistant needs VS Code.' }
    foreach ($key in $Profile.tools) {
        if ($key -isnot [string] -or $key -notin $Services.Keys) { throw 'Unknown tool in profile.' }
        $apps += $Packages[$key]
        if ($Profile.editor -eq 'Code' -and $Extensions.ContainsKey($key)) { $addons += $Extensions[$key] }
    }
    [pscustomobject]@{
        apps=@($apps | Select-Object -Unique)
        extensions=@($addons | Select-Object -Unique)
        devops=($Profile.tools -contains 'AzureDevOps')
    }
}
function Find-Application([string]$Name) {
    $app = Get-Command -Name $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($app) { return $app.Source }
    if ($env:OS -ne 'Windows_NT') { return }
    $locations = @{
        'PBIDesktop'=@("$env:ProgramFiles\Microsoft Power BI Desktop\bin\PBIDesktop.exe")
        'DaxStudio'=@("$env:ProgramFiles\DAX Studio\DaxStudio.exe","$env:LOCALAPPDATA\DAX Studio\DaxStudio.exe")
        'code'=@("$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd","$env:ProgramFiles\Microsoft VS Code\bin\code.cmd")
        'az'=@("$env:ProgramFiles\Microsoft SDKs\Azure\CLI2\wbin\az.cmd")
    }
    foreach ($file in @($locations[$Name])) {
        if ($file -and (Test-Path -LiteralPath $file -PathType Leaf)) { return $file }
    }
    if ($Name -eq 'PBIDesktop' -and (Get-Command Get-AppxPackage -ErrorAction SilentlyContinue)) {
        if (Get-AppxPackage -Name Microsoft.MicrosoftPowerBIDesktop -ErrorAction SilentlyContinue) { return 'Microsoft Store' }
    }
}
function Get-Inventory($Plan) {
    $ErrorActionPreference = 'Continue'
    foreach ($item in $Plan.apps) {
        $present = Find-Application $PackageMap[$item]
        [pscustomobject]@{Type='WinGet';Name=$item;State=$(if($present){'DETECTED'}else{'NOT DETECTED'})}
    }
    if ($Plan.extensions.Count) {
        $editor = Find-Application 'code'
        $installed = @()
        if ($editor) { $installed = @(& $editor --list-extensions 2>$null) }
        foreach ($ext in $Plan.extensions) {
            [pscustomobject]@{Type='VS Code';Name=$ext;State=$(if($installed -contains $ext){'DETECTED'}else{'NOT DETECTED'})}
        }
    }
    if ($Plan.devops) {
        $azPath = Find-Application 'az'
        $present = $false
        if ($azPath) {
            & $azPath extension show --name azure-devops --output none 2>$null
            $present = $LASTEXITCODE -eq 0
        }
        [pscustomobject]@{Type='Azure CLI';Name='azure-devops';State=$(if($present){'DETECTED'}else{'NOT DETECTED'})}
    }
}
function Install-Selections($Rows) {
    if ($env:OS -ne 'Windows_NT') { throw 'Automatic installation is for Windows. Use the provider links in docs/setup.md.' }
    $failed = @()
    foreach ($row in $Rows) {
        if ($row.State -eq 'DETECTED') { continue }
        $id = $row.Name
        Write-Host "Setting up $id"
        switch ($row.Type) {
            'WinGet' { $program = Find-Application 'winget'; $options = @('install','--id',$id,'--exact','--source','winget','--no-upgrade') }
            'VS Code' { $program = Find-Application 'code'; $options = @('--install-extension',$id) }
            'Azure CLI' { $program = Find-Application 'az'; $options = @('extension','add','--name','azure-devops') }
            default { throw 'Unexpected installation channel.' }
        }
        if (!$program) { Write-Warning "Installer unavailable for $id. Restart the terminal after installing prerequisites."; $failed += $id; continue }
        & $program @options
        if ($LASTEXITCODE -ne 0) { Write-Warning "Setup for $id returned $LASTEXITCODE. Check the installer output."; $failed += $id }
    }
    if ($failed.Count) { Write-Warning "Needs attention: $($failed -join ', ')" }
}
