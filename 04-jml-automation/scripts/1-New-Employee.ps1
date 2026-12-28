
# Joiner: reads a CSV and creates the user in the HR OU

$joiner   = Import-Csv 'C:\joiner.csv'
$sam      = ($joiner.FirstName.Substring(0,1) + $joiner.LastName).ToLower()
$log      = 'C:\run.log'

# Skip if this EmployeeID already exists
if (Get-ADUser -Filter "EmployeeID -eq '$($joiner.EmployeeID)'") {
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Joiner: $sam already exists, skipping"
    return
}

# Creates a temporary password for the user
$password = Read-Host -AsSecureString 'Temporary password'

# Stores user information from joiner.csv in a hashtable
$splat = @{
    Name                  = "$($joiner.FirstName) $($joiner.LastName)"
    SamAccountName        = $sam
    GivenName             = $joiner.FirstName
    Surname               = $joiner.LastName
    EmployeeID            = $joiner.EmployeeID
    Title                 = $joiner.Title
    Department            = $joiner.Department
    Office                = $joiner.Office
    Path                  = 'OU=HR,DC=lab,DC=local'
    AccountPassword       = $password
    ChangePasswordAtLogon = $true
    Enabled               = $true
}

# Creates the AD user using parameters stored in $splat
try {
    New-ADUser @splat -ErrorAction Stop

    # Logs successful account creation
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Joiner: created $sam"

    # Adds the new user to the HR security group
    Add-ADGroupMember -Identity 'GG-HR' -Members $sam -ErrorAction Stop

    # Logs successful group membership change
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Joiner: added $sam to GG-HR"
}
catch {
    # Logs the error if account creation or group assignment fails
    Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Joiner: ERROR - $($_.Exception.Message)"
}
