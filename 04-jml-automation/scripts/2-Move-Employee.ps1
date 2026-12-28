# Mover: finds a user by EmployeeID and moves them from HR to IT

$mover = Import-Csv 'C:\mover.csv'
$log   = 'C:\run.log'

# Find the user. Stop if not found.
$user = Get-ADUser -Filter "EmployeeID -eq '$($mover.EmployeeID)'" -Properties Department

if (-not $user) {
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Mover: EmployeeID $($mover.EmployeeID) not found, stopping"
    return
}

$sam = $user.SamAccountName

# Record where they are now
Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Mover: $sam was in $($user.Department), $($user.DistinguishedName)"

try {
    # Update department and title
    Set-ADUser -Identity $sam -Department $mover.Department -Title $mover.Title -ErrorAction Stop
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Mover: updated $sam to $($mover.Department), $($mover.Title)"

    # Remove the user from the previous HR security group
    Remove-ADGroupMember -Identity 'GG-HR' -Members $sam -Confirm:$false -ErrorAction Stop
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Mover: removed $sam from GG-HR"

    # Add the user to the new IT security group
    Add-ADGroupMember -Identity 'GG-IT' -Members $sam -ErrorAction Stop
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Mover: added $sam to GG-IT"

    # Move the user into the IT OU
    Move-ADObject -Identity $user.ObjectGUID -TargetPath 'OU=IT,DC=lab,DC=local' -ErrorAction Stop
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Mover: moved $sam to OU=IT"
}
catch {
    # Logs the error if an account update or group change fails
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Mover: ERROR - $($_.Exception.Message)"
}
