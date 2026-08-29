@echo off
:: CYCLOPUS Windows Installation Script
:: Run as Administrator

setlocal enabledelayedexpansion

echo ============================================================
echo      CYCLOPUS Installation Script v2.0.0
echo ============================================================
echo.

:: Check for Administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Please run as Administrator
    echo Right-click and select "Run as administrator"
    pause
    exit /b 1
)

:: Check Python
echo [INFO] Checking Python...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found. Please install Python 3.8+
    echo Download from: https://www.python.org/downloads/
    pause
    exit /b 1
)

:: Get Python version
for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
echo [INFO] Python %PYTHON_VERSION% found

:: Check pip
echo [INFO] Checking pip...
pip --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] pip not found. Installing pip...
    python -m ensurepip --upgrade
)

:: Upgrade pip
echo [INFO] Upgrading pip...
python -m pip install --upgrade pip

:: Install Python packages
echo [INFO] Installing Python packages...
if exist requirements.txt (
    pip install -r requirements.txt
    if !errorlevel! neq 0 (
        echo [WARNING] Some packages may have failed to install
    )
) else (
    echo [ERROR] requirements.txt not found
    pause
    exit /b 1
)

:: Create directories
echo [INFO] Creating directory structure...
for %%d in (
    ".cyclopus"
    "cyclopus_reports"
    "cyclopus_workspaces"
    "cyclopus_payloads"
    "cyclopus_phishing"
    "cyclopus_agents"
    "cyclopus_cracking"
    "cyclopus_docker_scans"
    "cyclopus_arp_logs"
    "cyclopus_mac_logs"
    "cyclopus_nat_logs"
    "cyclopus_email_composer"
    "cyclopus_pdf_reports"
    "cyclopus_ssh_keys"
    "cyclopus_captured_credentials"
    "cyclopus_keylog_exfil"
    "cyclopus_deployments"
    "cyclopus_domain_hosting"
    "cyclopus_spear_phishing"
    "cyclopus_email_templates"
    "cyclopus_dos_logs"
    "cyclopus_c2_logs"
    "cyclopus_network_monitor"
    "cyclopus_transformer_cache"
    "cyclopus_platform_logs"
) do (
    if not exist %%d mkdir %%d
    echo [INFO] Created: %%d
)

:: Check for required tools
echo [INFO] Checking required tools...

set TOOLS=nmap curl wget netcat dig traceroute ssh docker iptables arp-scan nikto hashcat

for %%t in (%TOOLS%) do (
    where %%t >nul 2>&1
    if !errorlevel! equ 0 (
        echo [OK] %%t found
    ) else (
        echo [WARNING] %%t not found
    )
)

:: Check for Chocolatey
where choco >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Chocolatey not found. Installing...
    @"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -InputFormat None -ExecutionPolicy Bypass -Command "[System.Net.ServicePointManager]::SecurityProtocol = 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))" && SET "PATH=%PATH%;%ALLUSERSPROFILE%\chocolatey\bin"
)

:: Install tools via Chocolatey
echo [INFO] Installing tools via Chocolatey...
choco install nmap curl wget netcat dig traceroute openssh docker-desktop git make gcc python -y 2>nul

:: Run dependency check
echo [INFO] Running dependency check...
python requirement-check.py

:: Create shortcut
echo [INFO] Creating desktop shortcut...
powershell -Command "$WshShell = New-Object -comObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('$env:USERPROFILE\Desktop\CYCLOPUS.lnk'); $Shortcut.TargetPath = 'python.exe'; $Shortcut.Arguments = '%~dp0cyclopus.py'; $Shortcut.WorkingDirectory = '%~dp0'; $Shortcut.Save()"

echo.
echo ============================================================
echo [SUCCESS] CYCLOPUS Installation Complete!
echo ============================================================
echo.
echo To start CYCLOPUS:
echo   python cyclopus.py
echo.
echo Or double-click the desktop shortcut.
echo.
echo For more information:
echo   type README.md
echo.
pause