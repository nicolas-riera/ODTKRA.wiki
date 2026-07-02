$service = Get-Service -Name "OVRService" -ErrorAction SilentlyContinue

if ($service -and $service.Status -eq 'Running') {
    Stop-Process -Name "ovr_test" -Force -ErrorAction SilentlyContinue

    Stop-Service -Name "OVRService" -Force -ErrorAction SilentlyContinue

    Stop-Process -Name "OculusDash" -Force -ErrorAction SilentlyContinue
}