param(
    [string]$TargetShare = "\\127.0.0.1\IPC$",
    [string]$DomainUser = "sweetplum\Administrator",
    [int]$Attempts = 12
)

1..$Attempts | ForEach-Object {
    net use $TargetShare /user:$DomainUser "WrongPass$_" 2>$null
}

Write-Host "Completed $Attempts simulated failed logon attempts against $DomainUser."