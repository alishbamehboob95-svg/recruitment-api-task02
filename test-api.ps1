# Start API server in background job
$job = Start-Job -ScriptBlock { Set-Location $using:PWD; .\api.ps1 }
Start-Sleep -Seconds 2

Write-Host "--- T01: NORMAL INPUT (LIST & CREATE APPLICATION) ---"
$listRes = Invoke-RestMethod -Uri "http://localhost:8080/applications" -Method GET
Write-Host "LIST Endpoint: Loaded $($listRes.count) records."
$createBody = '{"application_id":"APPLICATION-0025","role":"owner","status":"open","submitted_date":"Submitted Date 6","reviewer_role":"recruiter"}'
$createRes = Invoke-RestMethod -Uri "http://localhost:8080/applications" -Method POST -Body $createBody -ContentType "application/json"
Write-Host "Expected: Application created (APPLICATION-0025)"
Write-Host "Observed: $($createRes.message) ($($createRes.data.application_id))`n"

Write-Host "--- T02: MISSING OR EMPTY INPUT (CREATE WITHOUT STATUS) ---"
$missingBody = '{"application_id":"APPLICATION-0026","role":"agent","status":"","submitted_date":"Submitted Date 6","reviewer_role":"recruiter"}'
try {
    Invoke-RestMethod -Uri "http://localhost:8080/applications" -Method POST -Body $missingBody -ContentType "application/json" | Out-Null
} catch {
    $errStream = $_.Exception.Response.GetResponseStream()
    $errMsg = (New-Object System.IO.StreamReader($errStream)).ReadToEnd() | ConvertFrom-Json
    Write-Host "Expected: Missing required input field."
    Write-Host "Observed: $($errMsg.error)`n"
}

Write-Host "--- T03: CONSTRAINT VIOLATION (VIEWER TRIES TO UPDATE STATUS) ---"
$violationBody = '{"status":"closed","reviewer_role":"viewer"}'
try {
    Invoke-RestMethod -Uri "http://localhost:8080/applications/APPLICATION-0002/status" -Method PATCH -Body $violationBody -ContentType "application/json" | Out-Null
} catch {
    $errStream = $_.Exception.Response.GetResponseStream()
    $errMsg = (New-Object System.IO.StreamReader($errStream)).ReadToEnd() | ConvertFrom-Json
    Write-Host "Expected: Access Denied: viewer cannot change status."
    Write-Host "Observed: $($errMsg.error)`n"
}

Stop-Job $job; Remove-Job $job
