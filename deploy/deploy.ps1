<#
.SYNOPSIS
    Deploy the Cloud Connector schema + RLS + procedures to Azure SQL.
.PARAMETER Server
    Azure SQL server, e.g. myserver.database.windows.net
.EXAMPLE
    .\deploy.ps1 -Server "myserver.database.windows.net" -Database "multitenant" `
                 -User "admin" -Password (Read-Host -AsSecureString)
#>
param(
    [Parameter(Mandatory)] [string] $Server,
    [Parameter(Mandatory)] [string] $Database,
    [Parameter(Mandatory)] [string] $User,
    [Parameter(Mandatory)] [SecureString] $Password
)

$ErrorActionPreference = 'Stop'
$plain = (New-Object System.Net.NetworkCredential('', $Password)).Password
$cmd = @('sqlcmd', '-S', $Server, '-d', $Database, '-U', $User, '-P', $plain, '-b')

$stages = @(
    'sql/001_schema.sql',
    'sql/002_security_function.sql',
    'sql/003_security_policy.sql',
    'sql/004_indexes.sql',
    'sql/006_audit.sql'
) + (Get-ChildItem 'sql/procedures' -Filter '*.sql' | ForEach-Object { $_.FullName }) `
  + (Get-ChildItem 'sql/views'      -Filter '*.sql' | ForEach-Object { $_.FullName }) `
  + @('sql/005_seed_tenants.sql')                    `
  + (Get-ChildItem 'sql/tests'      -Filter '*.sql' | ForEach-Object { $_.FullName })

foreach ($s in $stages) {
    Write-Host "  -> $s"
    & $cmd[0] $cmd[1..($cmd.Length - 1)] '-i' $s
    if ($LASTEXITCODE -ne 0) { throw "sqlcmd failed for $s" }
}
Write-Host 'Deployment complete.'
