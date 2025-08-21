# --- EDIT THESE ---
$TaskName = "<Task Name>"
$TaskPath = "\<Your Task Folder>\"      # must end with a trailing backslash
$StateDir = "C:\<Some Temp Folder>"            # where to store backup + state
# ------------------

New-Item -ItemType Directory -Path $StateDir -ErrorAction SilentlyContinue | Out-Null

$task = Get-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath

$origUser = $task.Principal.UserId
$origLogonType = $task.Principal.LogonType

if ($origUser -eq "SYSTEM") {
  Write-Host "Task already runs as SYSTEM. Nothing to switch."
  return
}

# Save state (so Part 2 doesn’t need you to retype the gMSA)
$state = @{ TaskName=$TaskName; TaskPath=$TaskPath; UserId=$origUser; LogonType=$origLogonType; Time=(Get-Date) }
$statePath = Join-Path $StateDir "ScheduledTask-$($TaskName)-state.json"
$state | ConvertTo-Json | Set-Content -Path $statePath -Encoding UTF8

# Backup the current XML
$backupPath = Join-Path $StateDir "ScheduledTask-$($TaskName)-backup-$(Get-Date -f yyyyMMdd-HHmmss).xml"
Export-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath | Set-Content -Path $backupPath -Encoding UTF8
Write-Host "Backup written to $backupPath"
Write-Host "Original RunAs: $origUser (LogonType: $origLogonType). State saved to $statePath"

# Flip to Local System (no password prompt)
$full = "$TaskPath$TaskName"
cmd /c schtasks /Change /TN "$full" /RU "SYSTEM" | Out-Null
Write-Host "Switched $full to run as SYSTEM. You can now edit the task in the GUI."
