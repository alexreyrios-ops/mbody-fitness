# Watchdog: keeps the MBody static site server alive.
# Restarts node .server.cjs whenever it exits, forever, with a short cooldown
# to avoid a tight crash loop. Logs to watchdog.log next to this script.

$ErrorActionPreference = "SilentlyContinue"
Set-Location -Path $PSScriptRoot
$logFile = Join-Path $PSScriptRoot "watchdog.log"

function Log($msg) {
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $logFile -Value "[$ts] $msg"
}

Log "Watchdog started (PID $PID)."

while ($true) {
    # Skip relaunch if something is already answering on 4321 (avoid double-serving)
    $listening = Get-NetTCPConnection -LocalPort 4321 -State Listen -ErrorAction SilentlyContinue
    if ($listening) {
        Log "Port 4321 already has a listener; waiting."
        Start-Sleep -Seconds 5
        continue
    }

    Log "Starting node .server.cjs ..."
    $proc = Start-Process -FilePath "node" -ArgumentList ".server.cjs" -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -PassThru
    Log "Started with PID $($proc.Id)."
    $proc.WaitForExit()
    Log "Server process exited (code $($proc.ExitCode)). Restarting in 2s..."
    Start-Sleep -Seconds 2
}
