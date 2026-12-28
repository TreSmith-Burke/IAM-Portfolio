# Leaver: Finds a user by EmployeeID, disables the account, removes role groups and moves it to DisabledUsers

$log = 'C:\run.log'

# Stop on any error and log it
$ErrorActionPreference = 'Stop'
trap {
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Leaver: ERROR - $($_.Exception.Message)"
    break
}

$leaver = Import-Csv 'C:\leaver.csv'

# Find the user. Stop if not found.
$user = Get-ADUser -Filter "EmployeeID -eq '$($leaver.EmployeeID)'"
if (-not $user) {
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Leaver: EmployeeID $($leaver.EmployeeID) not found, stopping"
    return
}
$sam = $user.SamAccountName

# Record groups first, before changing anything
$groups    = Get-ADPrincipalGroupMembership $sam
$groupFile = "C:\${sam}_groups_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
$groups | Select-Object Name | Export-Csv $groupFile -NoTypeInformation
Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Leaver: exported groups for $sam to $groupFile"

# Disable the account
Disable-ADAccount -Identity $sam
Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Leaver: disabled $sam"

# Remove role groups only (leave Domain Users alone)
foreach ($group in $groups | Where-Object Name -like 'GG-*') {
    Remove-ADGroupMember -Identity $group.DistinguishedName -Members $sam -Confirm:$false
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Leaver: removed $sam from $($group.Name)"
}

# Move the account to the DisabledUsers OU
Move-ADObject -Identity $user.ObjectGUID -TargetPath 'OU=DisabledUsers,DC=lab,DC=local'
Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Leaver: moved $sam to DisabledUsers"

