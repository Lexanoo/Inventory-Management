# Create test user in Auth emulator, try DB access unauthenticated and authenticated
Write-Host "Starting emulator test script"

# Wait a bit for emulators to be ready (emulators:exec will start them)
Start-Sleep -Seconds 2

$email = "testuser+emulator@example.com"
$password = "password123"

Write-Host "Signing up user $email against Auth emulator"

$signupBody = @{ email = $email; password = $password; returnSecureToken = $true } | ConvertTo-Json
try {
  $signup = Invoke-RestMethod -Uri 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=anykey' -Method Post -Body $signupBody -ContentType 'application/json'
} catch {
  Write-Error "Auth signup failed: $_"
  exit 2
}

if (-not $signup.idToken) {
  Write-Error "No idToken returned from Auth emulator"
  exit 3
}

$idToken = $signup.idToken
Write-Host "Received idToken (length ${($idToken).Length})"

Write-Host "Attempting unauthenticated GET on /products (should be denied)"
try {
  $unauthRes = Invoke-RestMethod -Uri 'http://127.0.0.1:9000/products.json' -Method Get -ErrorAction Stop
  Write-Host "Unauthenticated read unexpectedly succeeded: $($unauthRes | ConvertTo-Json)"
} catch {
  Write-Host "Unauthenticated read correctly failed: $($_.Exception.Response.StatusCode)" -ForegroundColor Yellow
}

Write-Host "Attempting authenticated write to /products using idToken"
$writeBody = @{ sample = @{ name = 'Emulator test product'; created = (Get-Date).ToString('o') } } | ConvertTo-Json
try {
  $putRes = Invoke-RestMethod -Uri "http://127.0.0.1:9000/products.json?auth=$idToken" -Method Put -Body $writeBody -ContentType 'application/json'
  Write-Host "Authenticated write succeeded: $($putRes | ConvertTo-Json)"
} catch {
  Write-Error "Authenticated write failed: $_"
  exit 4
}

Write-Host "Attempting authenticated read on /products"
try {
  $readRes = Invoke-RestMethod -Uri "http://127.0.0.1:9000/products.json?auth=$idToken" -Method Get
  Write-Host "Authenticated read result: $($readRes | ConvertTo-Json)"
} catch {
  Write-Error "Authenticated read failed: $_"
  exit 5
}

Write-Host "Emulator auth+db test completed successfully"
exit 0
