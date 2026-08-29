# CYCLOPUS PowerShell Installation Script
# Run as Administrator

param(
    [switch]$InstallTools,
    [switch]$SkipDocker,
    [switch]$SkipPython,
    [switch]$Help
)

if ($Help) {
    Write-Host "CYCLOPUS Installation Script"
    Write-Host ""
    Write-Host "Usage: .\install.ps1 [options]"
    Write-Host ""
    Write-Host "Options:"
    Write-Host "  -InstallTools   Install system tools via Chocolatey"
    Write-Host "  -SkipDocker     Skip Docker installation"
    Write-Host "  -SkipPython     Skip Python package installation"
    Write-Host "  -Help           Show this help message"
    exit 0
}

# Check for Administrator
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "ERROR: Please run as Administrator" -ForegroundColor Red
    Write-Host "Right-click and select 'Run as administrator'" -ForegroundColor Yellow
    exit 1
}

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "     CYCLOPUS Installation Script v2.0.0" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Check Python
if (-not $SkipPython) {
    Write-Host "Checking Python..." -ForegroundColor Blue
    try {
        $pythonVersion = python --version 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Python found: $pythonVersion" -ForegroundColor Green
        } else {
            Write-Host "Python not found" -ForegroundColor Red
            Write-Host "Installing Python..." -ForegroundColor Yellow
            
            # Install Python via Chocolatey
            if (Get-Command choco -ErrorAction SilentlyContinue) {
                choco install python -y
            } else {
                Write-Host "Installing Chocolatey..." -ForegroundColor Yellow
                Set-ExecutionPolicy Bypass -Scope Process -Force
                [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
                iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
                choco install python -y
            }
            
            # Refresh PATH
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
            python --version
        }
    } catch {
        Write-Host "ERROR: Python installation failed" -ForegroundColor Red
        Write-Host "Please install Python 3.8+ manually from: https://www.python.org/downloads/" -ForegroundColor Yellow
        exit 1
    }
}

# Upgrade pip
Write-Host "Upgrading pip..." -ForegroundColor Blue
python -m pip install --upgrade pip

# Install Python packages
if (-not $SkipPython) {
    Write-Host "Installing Python packages..." -ForegroundColor Blue
    if (Test-Path "requirements.txt") {
        pip install -r requirements.txt
        if ($LASTEXITCODE -ne 0) {
            Write-Host "WARNING: Some packages may have failed to install" -ForegroundColor Yellow
        }
    } else {
        Write-Host "ERROR: requirements.txt not found" -ForegroundColor Red
        exit 1
    }
}

# Install system tools
if ($InstallTools) {
    Write-Host "Installing system tools..." -ForegroundColor Blue
    
    # Check for Chocolatey
    if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
        Write-Host "Installing Chocolatey..." -ForegroundColor Yellow
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    }
    
    $tools = @("nmap", "curl", "wget", "netcat", "dig", "traceroute", "openssh", "docker-desktop", "git", "make", "gcc")
    foreach ($tool in $tools) {
        Write-Host "Installing $tool..." -ForegroundColor Yellow
        choco install $tool -y --ignore-checksums
    }
}

# Create directories
Write-Host "Creating directory structure..." -ForegroundColor Blue

$directories = @(
    ".cyclopus",
    "cyclopus_reports",
    "cyclopus_workspaces",
    "cyclopus_payloads",
    "cyclopus_phishing",
    "cyclopus_agents",
    "cyclopus_cracking",
    "cyclopus_docker_scans",
    "cyclopus_arp_logs",
    "cyclopus_mac_logs",
    "cyclopus_nat_logs",
    "cyclopus_email_composer",
    "cyclopus_pdf_reports",
    "cyclopus_ssh_keys",
    "cyclopus_captured_credentials",
    "cyclopus_keylog_exfil",
    "cyclopus_deployments",
    "cyclopus_domain_hosting",
    "cyclopus_spear_phishing",
    "cyclopus_email_templates",
    "cyclopus_dos_logs",
    "cyclopus_c2_logs",
    "cyclopus_network_monitor",
    "cyclopus_transformer_cache",
    "cyclopus_platform_logs"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir | Out-Null
        Write-Host "Created: $dir" -ForegroundColor Green
    }
}

# Download wordlists
Write-Host "Downloading wordlists..." -ForegroundColor Blue

$wordlistDir = ".cyclopus\wordlists"
New-Item -ItemType Directory -Path $wordlistDir -Force | Out-Null

# Download rockyou.txt
$rockyouPath = Join-Path $wordlistDir "rockyou.txt"
if (-not (Test-Path $rockyouPath)) {
    Write-Host "Downloading rockyou.txt..." -ForegroundColor Yellow
    try {
        Invoke-WebRequest -Uri "https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt.gz" -OutFile "$rockyouPath.gz"
        if (Test-Path "$rockyouPath.gz") {
            # Unzip using 7zip or PowerShell
            if (Get-Command 7z -ErrorAction SilentlyContinue) {
                7z e "$rockyouPath.gz" -o"$wordlistDir"
            } else {
                # Use PowerShell to decompress
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                [System.IO.Compression.GZipStream]::new(
                    [System.IO.File]::OpenRead("$rockyouPath.gz"),
                    [System.IO.Compression.CompressionMode]::Decompress
                )
                # Copy to destination
                $gzStream = [System.IO.Compression.GZipStream]::new(
                    [System.IO.File]::OpenRead("$rockyouPath.gz"),
                    [System.IO.Compression.CompressionMode]::Decompress
                )
                $outStream = [System.IO.File]::OpenWrite($rockyouPath)
                $gzStream.CopyTo($outStream)
                $gzStream.Close()
                $outStream.Close()
            }
            Write-Host "✅ rockyou.txt downloaded" -ForegroundColor Green
        }
    } catch {
        Write-Host "WARNING: Could not download rockyou.txt" -ForegroundColor Yellow
    }
}

# Run dependency check
Write-Host "Running dependency check..." -ForegroundColor Blue
python requirement-check.py

# Create desktop shortcut
Write-Host "Creating desktop shortcut..." -ForegroundColor Blue
$desktopPath = [Environment]::GetFolderPath("Desktop")
$shortcutPath = Join-Path $desktopPath "CYCLOPUS.lnk"
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$targetPath = "python.exe"
$arguments = "$scriptPath\cyclopus.py"

$WshShell = New-Object -comObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut($shortcutPath)
$Shortcut.TargetPath = $targetPath
$Shortcut.Arguments = $arguments
$Shortcut.WorkingDirectory = $scriptPath
$Shortcut.Save()

Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  CYCLOPUS Installation Complete!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host ""
Write-Host "To start CYCLOPUS:" -ForegroundColor Cyan
Write-Host "  python cyclopus.py" -ForegroundColor White
Write-Host ""
Write-Host "Or double-click the desktop shortcut." -ForegroundColor Cyan
Write-Host ""
Write-Host "For more information:" -ForegroundColor Cyan
Write-Host "  type README.md" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to exit"