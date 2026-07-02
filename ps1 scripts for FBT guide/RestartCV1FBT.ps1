$WindowAPI = Add-Type -MemberDefinition @"
    [DllImport("user32.dll")]
    public static extern bool ShowWindowAsync(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll")]
    public static extern bool FlashWindowEx(ref FLASHWINFO pwfi);

    [StructLayout(LayoutKind.Sequential)]
    public struct FLASHWINFO {
        public uint cbSize;
        public IntPtr hwnd;
        public uint dwFlags;
        public uint uCount;
        public uint dwTimeout;
    }
"@ -Name "Win32WindowManager" -Namespace "Win32API" -PassThru

$service = Get-Service -Name "OVRService" -ErrorAction SilentlyContinue

if ($service -and $service.Status -eq 'Running') {
    Stop-Process -Name "ovr_test" -Force -ErrorAction SilentlyContinue

    Stop-Service -Name "OVRService" -Force -ErrorAction SilentlyContinue

    Stop-Process -Name "OculusDash" -Force -ErrorAction SilentlyContinue

    Start-Service -Name "OVRService" -ErrorAction SilentlyContinue

    $maxWaitSeconds = 7
    $elapsedSeconds = 0
    $clientStarted = $false

    while ($true) {
        Start-Sleep -Seconds 1
        $elapsedSeconds++
        
        $metaProcesses = Get-Process -Name "Client" -ErrorAction SilentlyContinue
        
        if (-not $metaProcesses -and -not $clientStarted -and $elapsedSeconds -ge $maxWaitSeconds) {
            Start-Process "cmd.exe" -ArgumentList "/c start `"`" `"C:\Program Files\Meta Horizon\Support\oculus-client\client.exe`"" -WindowStyle Hidden
            $clientStarted = $true
        }
        
        if ($metaProcesses) {
            foreach ($proc in $metaProcesses) {
                if ($proc.MainWindowHandle -ne 0) {
                    [Win32API.Win32WindowManager]::ShowWindowAsync($proc.MainWindowHandle, 2) | Out-Null
                    
                    $fInfo = New-Object Win32API.Win32WindowManager+FLASHWINFO
                    $fInfo.cbSize = [System.Runtime.InteropServices.Marshal]::SizeOf($fInfo)
                    $fInfo.hwnd = $proc.MainWindowHandle
                    $fInfo.dwFlags = 0
                    $fInfo.uCount = 0
                    $fInfo.dwTimeout = 0
                    [Win32API.Win32WindowManager]::FlashWindowEx([ref]$fInfo) | Out-Null
                }
            }
        }
        
    $dashProcesses = Get-Process -Name "ODTKRA", "OculusDash" -ErrorAction SilentlyContinue
        if ($dashProcesses) {
            Start-Sleep -Seconds 5
            break
        }
    }

    $steamX86 = ${env:ProgramFiles(x86)}
    $wsh = New-Object -ComObject WScript.Shell

    $wsh.Run("`"$steamX86\Steam\steamapps\common\SteamVR\drivers\OculusTouchLink\ovr_test.exe`"", 0, $false)
}