if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

$serviceName = "OVRService"
$userName = "YOUR_USERNAME_HERE!!!!!!!!!!!!!!!!!"

$userSid = (New-Object System.Security.Principal.NTAccount($userName)).Translate([System.Security.Principal.SecurityIdentifier]).Value

$currentSddl = [string](sc.exe sdshow $serviceName)

if ($currentSddl -notmatch $userSid) {
    $cleanSddl = $currentSddl.Trim()
    
    $newAce = "(A;;RPWP;;;$userSid)"
    
    if ($cleanSddl -match "S:") {
        $parts = $cleanSddl -split "S:"
        $updatedSddl = $parts[0] + $newAce + "S:" + $parts[1]
    } else {
        $updatedSddl = $cleanSddl + $newAce
    }
    
    sc.exe sdset $serviceName $updatedSddl
}

$finalSddl = [string](sc.exe sdshow $serviceName)
if ($finalSddl -match $userSid) {
    Write-Host "[SUCCESS] Permission successfully applied for $userName ($userSid) on $serviceName." -ForegroundColor Green
} else {
    Write-Host "[ERROR] Failed to apply permission for $userName." -ForegroundColor Red
}

Write-Host "Press any key to exit..."
[void]$Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")