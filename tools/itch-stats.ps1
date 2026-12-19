# Windows PowerShell 5.1 or PowerShell 7. Run with -Setup once, then without arguments.
[CmdletBinding()]
param([switch]$Setup)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Windows DPAPI is required.' }
# A PowerShell 7 parent can put incompatible modules first in PSModulePath.
Import-Module "$PSHOME\Modules\Microsoft.PowerShell.Security\Microsoft.PowerShell.Security.psd1" -ErrorAction Stop
$folder = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'CatStreetTools\stats'
$keyFile = Join-Path $folder 'itch.dpapi'
$history = Join-Path $folder '1509536.csv'
if ($Setup) {
    Write-Host 'Cat Street | One-time itch.io setup'
    Write-Host 'Open https://itch.io/api-keys and generate a personal key with profile:games.'
    Write-Host 'Paste the key here only. Input is masked. Press Enter to verify and save.'
    $secret = Read-Host 'itch.io API key' -AsSecureString
} elseif ((Test-Path -LiteralPath $keyFile) -and (Get-Item -LiteralPath $keyFile).Length) {
    $secret = Get-Content -LiteralPath $keyFile -Raw | ConvertTo-SecureString
} else {
    throw 'No key configured. Run tools\itch-stats.ps1 -Setup first.'
}
function Get-ItchReport {
    param([Security.SecureString]$secret)
    $token = [Net.NetworkCredential]::new('', $secret).Password.Trim()
    if (!$token -or $token -match '\s') { throw 'Invalid key format.' }
    $options = @{
        Method = 'Get'
        MaximumRedirection = 0
        TimeoutSec = 25
        UserAgent = 'CatStreetStats/1.0'
        Headers = @{Authorization="Bearer $token"; Accept='application/json'}
    }
    $endpoint = 'profile/games'
    try {
        return Invoke-RestMethod @options -Uri "https://api.itch.io/$endpoint"
    } catch {
        $status = [int]$_.Exception.Response.StatusCode
        $detail = $_.ErrorDetails.Message
        if ($status -eq 401) { throw 'Key rejected. Check the key or generate a new personal key.' }
        if ($status -eq 403 -and $detail -match 'does not permit.*profile:games') {
            throw 'Key lacks profile:games. Use a personal key from https://itch.io/api-keys, not a desktop or wharf key.'
        }
        if ($detail -match '<html|<!DOCTYPE') { throw "HTTP $status at $endpoint. HTML instead of API data. Check network filtering." }
        throw "Request failed at $endpoint (HTTP $status). No snapshot saved."
    }
}
$response = Get-ItchReport $secret
$game = $response.games | Where-Object { $_.id -eq 1509536 }
if ($null -eq $game.views_count -or $null -eq $game.downloads_count) {
    throw 'Cat Street totals missing. Check the account and API permissions.'
}
New-Item -ItemType Directory -Force -Path $folder | Out-Null
if ($Setup) {
    $encrypted = $secret | ConvertFrom-SecureString
    $encrypted | Set-Content -LiteralPath $keyFile -Encoding ascii -NoNewline
    Write-Host 'Cat Street API access verified. Key saved with Windows DPAPI.'
}
$row = [pscustomobject]@{
    UTC = [DateTime]::UtcNow.ToString('o')
    Views = [long]$game.views_count
    Downloads = [long]$game.downloads_count
    BrowserPlays = $game.browser_plays_count
}
$previous = if (Test-Path -LiteralPath $history) { Import-Csv -LiteralPath $history | Select-Object -Last 1 }
$row | Export-Csv -LiteralPath $history -Append -NoTypeInformation -Encoding ascii
Write-Output "Cat Street | $($row.UTC)"
foreach ($name in 'Views','Downloads','BrowserPlays') {
    if ($null -eq $row.$name) {
        Write-Output "$name unavailable via API"
        continue
    }
    $delta = if ($previous -and $previous.$name -ne '') {
        ' ({0:+0;-0;0} since {1})' -f ($row.$name - [long]$previous.$name), $previous.UTC
    }
    Write-Output "$name $($row.$name)$delta"
}
Write-Output "History: $history"
