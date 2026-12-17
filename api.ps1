# Load synthetic records into memory from practice-data.csv
$applications = [System.Collections.ArrayList]@(Import-Csv "practice-data.csv")
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8080/")
$listener.Start()

Write-Host "API Server running at http://localhost:8080/ (Press Ctrl+C to stop)"

while ($listener.IsListening) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response
    $path = $request.Url.AbsolutePath
    $method = $request.HttpMethod
    $statusCode = 200
    $result = @{}

    try {
        # 1. LIST ENDPOINT: GET /applications
        if ($method -eq "GET" -and $path -eq "/applications") {
            $result = @{ count = $applications.Count; data = $applications }
        }
        # 2. CREATE ENDPOINT: POST /applications
        elseif ($method -eq "POST" -and $path -eq "/applications") {
            $reader = New-Object System.IO.StreamReader($request.InputStream)
            $body = $reader.ReadToEnd() | ConvertFrom-Json
            if (-not $body.application_id -or -not $body.role -or -not $body.status -or -not $body.submitted_date -or -not $body.reviewer_role) {
                $statusCode = 400
                $result = @{ error = "Missing required input field." }
            } else {
                $newRec = [PSCustomObject]@{
                    application_id = $body.application_id
                    role           = $body.role
                    status         = $body.status
                    submitted_date = $body.submitted_date
                    reviewer_role  = $body.reviewer_role
                }
                [void]$applications.Add($newRec)
                $statusCode = 201
                $result = @{ message = "Application created"; data = $newRec }
            }
        }
        # 3. STATUS ENDPOINT: PATCH /applications/{id}/status
        elseif ($method -eq "PATCH" -and $path -match "^/applications/([^/]+)/status$") {
            $appId = $matches[1]
            $reader = New-Object System.IO.StreamReader($request.InputStream)
            $body = $reader.ReadToEnd() | ConvertFrom-Json
            $app = $applications | Where-Object { $_.application_id -eq $appId }

            if (-not $app) {
                $statusCode = 404
                $result = @{ error = "Application not found." }
            } elseif ($body.reviewer_role -eq "viewer") {
                $statusCode = 403
                $result = @{ error = "Access Denied: viewer cannot change status." }
            } elseif (@("open", "pending", "closed") -notcontains $body.status) {
                $statusCode = 400
                $result = @{ error = "Invalid status value." }
            } else {
                $app.status = $body.status
                $result = @{ message = "Status updated to $($body.status)"; data = $app }
            }
        }
        else {
            $statusCode = 404
            $result = @{ error = "Endpoint not found." }
        }
    } catch {
        $statusCode = 400
        $result = @{ error = "Invalid JSON payload." }
    }

    $response.StatusCode = $statusCode
    $response.ContentType = "application/json"
    $buffer = [System.Text.Encoding]::UTF8.GetBytes(($result | ConvertTo-Json -Depth 5))
    $response.OutputStream.Write($buffer, 0, $buffer.Length)
    $response.Close()
}
