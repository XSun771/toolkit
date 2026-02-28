# Configuration
$GameProcessNames = @("war3", "Warcraft III")
$HelperAppPath = "D:\Game\war3_show_all.exe"
$RepairAppPath = "D:\Game\war3_repair.exe"
$CheckInterval = 2

# Initialize Flag (0: Not Running, 1: Running)
$flag = 0

Write-Host "========================================="
Write-Host "Warcraft 3 Process Monitor Started"
Write-Host "Helper App: $HelperAppPath"
Write-Host "Repair App: $RepairAppPath"
Write-Host "Press Ctrl+C to stop monitoring"
Write-Host "========================================="

# Check if helper app exists at start
if (-not (Test-Path $HelperAppPath)) {
    Write-Warning "WARNING: Helper app not found at $HelperAppPath"
}

# Check if repair app exists at start
if (-not (Test-Path $RepairAppPath)) {
    Write-Warning "WARNING: Repair app not found at $RepairAppPath"
}

while ($true) {
    $isGameRunning = $false
    
    # Detect game process
    foreach ($procName in $GameProcessNames) {
        if (Get-Process -Name $procName -ErrorAction SilentlyContinue) {
            $isGameRunning = $true
            break
        }
    }

    if ($isGameRunning) {
        # Case A: Game is running
        if ($flag -eq 0) {
            # State Change: Not Running -> Running
            $timestamp = Get-Date -Format "HH:mm:ss"
            Write-Host "[$timestamp] Warcraft 3 detected STARTED (Flag: 0 -> 1)"
            $flag = 1
            
            # 1. Launch Helper App (war3_show_all.exe)
            if (Test-Path $HelperAppPath) {
                Start-Process -FilePath $HelperAppPath
                Write-Host "[$timestamp] Launched: $HelperAppPath"
            } else {
                Write-Error "Failed to launch helper app. File not found: $HelperAppPath"
            }

            # 2. Check and Launch Repair App (war3_repair.exe) if not running
            # Extract process name from path (e.g., war3_repair.exe -> war3_repair)
            $RepairProcessName = [System.IO.Path]::GetFileNameWithoutExtension($RepairAppPath)
            
            $isRepairRunning = Get-Process -Name $RepairProcessName -ErrorAction SilentlyContinue
            
            if (-not $isRepairRunning) {
                if (Test-Path $RepairAppPath) {
                    Start-Process -FilePath $RepairAppPath
                    Write-Host "[$timestamp] Repair app was not running. Launched: $RepairAppPath"
                } else {
                    Write-Warning "[$timestamp] Repair app file not found: $RepairAppPath"
                }
            } else {
                Write-Host "[$timestamp] Repair app is already running. Skipping launch."
            }
        }
        # If flag is already 1, do nothing, continue loop
    }
    else {
        # Case B: Game is not running
        if ($flag -eq 1) {
            # State Change: Running -> Not Running
            $timestamp = Get-Date -Format "HH:mm:ss"
            Write-Host "[$timestamp] Warcraft 3 detected CLOSED (Flag: 1 -> 0)"
            $flag = 0
        }
        # If flag is already 0, do nothing
    }

    # Wait before next check
    Start-Sleep -Seconds $CheckInterval
}