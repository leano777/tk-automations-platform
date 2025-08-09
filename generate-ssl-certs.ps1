# PowerShell script to generate self-signed SSL certificates for N8N development
# Run this script before starting the Docker containers for the first time

param(
    [string]$Domain = "localhost",
    [string]$Country = "CA",
    [string]$State = "Ontario",
    [string]$City = "Toronto", 
    [string]$Organization = "N8N Automation",
    [int]$ValidDays = 365
)

Write-Host "Generating self-signed SSL certificates for domain: $Domain" -ForegroundColor Green

# Create SSL directory if it doesn't exist
$sslDir = ".\nginx\ssl"
if (-not (Test-Path $sslDir)) {
    New-Item -ItemType Directory -Path $sslDir -Force
}

# Check if OpenSSL is available
try {
    & openssl version
} catch {
    Write-Host "OpenSSL not found. Please install OpenSSL or use Docker to generate certificates." -ForegroundColor Red
    Write-Host "Alternative: Use the Docker command provided below to generate certificates inside a container." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Docker command to generate certificates:" -ForegroundColor Cyan
    Write-Host "docker run --rm -v `"${pwd}\nginx\ssl:/certs`" alpine/openssl req -x509 -nodes -days $ValidDays -newkey rsa:2048 -keyout /certs/nginx-selfsigned.key -out /certs/nginx-selfsigned.crt -subj `"/C=$Country/ST=$State/L=$City/O=$Organization/CN=$Domain`""
    exit 1
}

# Generate private key
Write-Host "Generating private key..." -ForegroundColor Yellow
& openssl genrsa -out "$sslDir\nginx-selfsigned.key" 2048

# Generate certificate signing request and certificate
Write-Host "Generating certificate..." -ForegroundColor Yellow
& openssl req -x509 -nodes -days $ValidDays -newkey rsa:2048 -keyout "$sslDir\nginx-selfsigned.key" -out "$sslDir\nginx-selfsigned.crt" -subj "/C=$Country/ST=$State/L=$City/O=$Organization/CN=$Domain"

# Set appropriate permissions (Windows equivalent)
Write-Host "Setting file permissions..." -ForegroundColor Yellow
icacls "$sslDir\nginx-selfsigned.key" /inheritance:r /grant:r "$env:USERNAME:(R)"
icacls "$sslDir\nginx-selfsigned.crt" /inheritance:r /grant:r "$env:USERNAME:(R)" /grant "Everyone:(R)"

Write-Host ""
Write-Host "SSL certificates generated successfully!" -ForegroundColor Green
Write-Host "Certificate: $sslDir\nginx-selfsigned.crt" -ForegroundColor Cyan
Write-Host "Private Key: $sslDir\nginx-selfsigned.key" -ForegroundColor Cyan
Write-Host ""
Write-Host "Note: These are self-signed certificates for development use only." -ForegroundColor Yellow
Write-Host "For production, use Let's Encrypt certificates with the certbot container." -ForegroundColor Yellow
Write-Host ""
Write-Host "To view certificate details:" -ForegroundColor Cyan
Write-Host "openssl x509 -in $sslDir\nginx-selfsigned.crt -text -noout"
