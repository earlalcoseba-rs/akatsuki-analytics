# Build from a clean tracked checkout. Only tracked source and the release binary are packaged.
[CmdletBinding()]
param([string]$Target)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $root
try {
    $argsBuild=@('build','--release','--locked')
    $exe='target/release/akatsuki-analytics.exe'
    if ($Target) {
        if ($Target -notin @('x86_64-pc-windows-gnu','x86_64-pc-windows-msvc')) { throw 'Expected a Windows x64 target.' }
        $argsBuild+=@('--target',$Target)
        $exe="target/$Target/release/akatsuki-analytics.exe"
    } elseif ($env:OS -ne 'Windows_NT') { throw 'Supply an installed Windows x64 target.' }
    & cargo @argsBuild
    if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
    $out=Join-Path $root 'dist'
    [void][IO.Directory]::CreateDirectory($out)
    $stage=Join-Path $out ([guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($stage)
    try {
        $files=@(& git ls-files)
        if ($LASTEXITCODE -ne 0 -or 'Start.cmd' -notin $files) { throw 'Use a git checkout.' }
        foreach ($file in $files) {
            if ($file -notmatch '^(\.agents/skills/|\.github/agents/|\.github/copilot-instructions\.md$|docs/|examples/|hosts/|templates/|start/|plugins/|\.claude-plugin/|scripts/(Setup|Catalog|Connect|Handbook)\.ps1$|README\.md$|CHANGELOG\.md$|AGENTS\.md$|CLAUDE\.md$|Start\.cmd$|\.gitignore$)') { continue }
            $dst=Join-Path $stage $file
            [void][IO.Directory]::CreateDirectory((Split-Path -Parent $dst))
            Copy-Item -LiteralPath $file -Destination $dst
        }
        Copy-Item -LiteralPath $exe -Destination (Join-Path $stage 'akatsuki-analytics.exe')
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $zip=Join-Path $out 'akatsuki-analytics-windows-x64.zip'
        if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip }
        [IO.Compression.ZipFile]::CreateFromDirectory($stage,$zip)
        $hash=(Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash
        "$hash  akatsuki-analytics-windows-x64.zip" | Set-Content -Encoding ASCII -LiteralPath ($zip+'.sha256')
        Write-Host "Packaged $zip | SHA256 $hash"
    } finally { Remove-Item -LiteralPath $stage -Recurse -Force }
} finally { Pop-Location }
