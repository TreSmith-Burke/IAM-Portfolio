## The Purpose of This Lab
This lab demonstrates how PowerShell can automate creating, moving and disabling user accounts. It saves time compared with using the graphical interface, keeps each step consistent and records the changes in a log.

## Business Context
Organizations may manage hundreds or even thousands of user accounts, so it's important that users only belong to the groups their role requires. Employees get hired, transfer, get promoted and leave the company. Automating these changes speeds up the process and reduces the chance of something being missed.

## What This Lab Covers
- Joiner: create a user from a CSV and add them to `GG-HR`
- Mover: update department and title, swap `GG-HR` for `GG-IT`, and move to the IT OU
- Leaver: record groups, disable the account, remove `GG-` groups and move to DisabledUsers
- Log each step to `run.log`

## Joiner (user is created and added to an OU and security group)
- Create a CSV with the user's information to import into AD.
- Optionally, run `Get-ADUser` first to confirm the user doesn't already exist.
- Check the CSV with `Get-Content C:\joiner.csv`.
- Run the saved script and enter a temporary password when prompted.
- If there's no prompt, the `EmployeeID` probably already exists. Check `run.log`.

User is created and is apart of HR (includes OUs and Security Groups) ↓

![Joiner: new user in HR](https://github.com/TreSmith-Burke/IAM-Portfolio/blob/3c637192b41e3e6cdbdbe3f32c776e70b1cdf9d2/04-jml-automation/screenshots/1-joiner.png)

**Note:** Refresh ADUC (F5) after each stage to see the changes.

## Mover (user moves to another OU and security group)
- Check the CSV with `Get-Content C:\mover.csv`.
- Run the mover script.
- In ADUC, confirm the user is in the new OU and security group.



The User has now transferred into a new role that is in the IT dept ↓


![Mover: moves into IT](https://github.com/TreSmith-Burke/IAM-Portfolio/blob/3c637192b41e3e6cdbdbe3f32c776e70b1cdf9d2/04-jml-automation/screenshots/2-mover.png)
  

## Leaver (user is disabled and loses access)
- Check the CSV with `Get-Content C:\leaver.csv`.
- Run the leaver script.
- Confirm the user is disabled, moved to the DisabledUsers OU and removed from their role groups.

User has left the company and will have account disabled   ↓



![Leaver: user has left company](https://github.com/TreSmith-Burke/IAM-Portfolio/blob/3c637192b41e3e6cdbdbe3f32c776e70b1cdf9d2/04-jml-automation/screenshots/3-leaver.png)

## Logs
- The log tracks user changes for the joiner, mover and leaver.
- It shows accounts created or disabled, groups added or removed, and OU moves. 

Logs from JML are created based on each change triggered. ↓

![Logs of JML stored locally](https://github.com/TreSmith-Burke/IAM-Portfolio/blob/3c637192b41e3e6cdbdbe3f32c776e70b1cdf9d2/04-jml-automation/screenshots/4-logs.png) 

# Limitations:
- Each Script does have to be ran manually.
- During account setup if criteria of password isn't met account will be created as disabled.
- Logs are only stored locally.
- Data source is heavily relied on and must be accurate. Wrong data entry will get applied.
