# --- EDIT THESE ---
$TaskName = "<Task Name>"
$TaskPath = "\<Your Task Folder>\"
$StateDir = "C:\<Some Temp Folder>"
# Optional: set if you prefer to pass the gMSA manually (e.g. '<DOMAIN>\<gMSA_account>$')
$GmsaUser = $null
# ------------------

$full = "$TaskPath$TaskName"
$statePath = Join-Path $StateDir "ScheduledTask-$($TaskName)-state.json"

if (-not $GmsaUser) {
  if (-not (Test-Path $statePath)) { throw "State file not found: $statePath. Provide - $GmsaUser - manually." }
  $state = Get-Content $statePath | ConvertFrom-Json
  $GmsaUser = $state.UserId
}

# Ensure trailing $ for gMSA
if ($GmsaUser -notmatch '\$$') { $GmsaUser += '$' }

# Restore gMSA. For gMSA, password is empty and 'Do not store password' is implied.
cmd /c schtasks /Change /TN "$full" /RU "$GmsaUser" /RP "" | Out-Null

# Sanity output
$task = Get-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath
Write-Host "Restored RunAs to: $($task.Principal.UserId) (LogonType: $($task.Principal.LogonType))"
