#!/usr/bin/env python3
# requirement-check.py - CYCLOPUS Dependency Checker

import os
import sys
import subprocess
import importlib.metadata
import shutil
import platform
from typing import Dict, List, Tuple, Optional

# ANSI Colors
class Colors:
    RESET = '\033[0m'
    RED = '\033[91m'
    GREEN = '\033[92m'
    YELLOW = '\033[93m'
    BLUE = '\033[94m'
    MAGENTA = '\033[95m'
    CYAN = '\033[96m'
    BOLD = '\033[1m'

def print_header():
    """Print the header banner"""
    header = f"""
{Colors.CYAN}╔══════════════════════════════════════════════════════════════════╗
║{Colors.BOLD}      CYCLOPUS Dependency Checker & Environment Validator        {Colors.CYAN}║
╚══════════════════════════════════════════════════════════════════╝{Colors.RESET}
"""
    print(header)

def check_python_version() -> bool:
    """Check Python version"""
    version = sys.version_info
    required = (3, 8)
    current = (version.major, version.minor)
    
    print(f"{Colors.BLUE}Python Version:{Colors.RESET} {version.major}.{version.minor}.{version.micro}")
    
    if current >= required:
        print(f"{Colors.GREEN}✅ Python {version.major}.{version.minor} OK{Colors.RESET}")
        return True
    else:
        print(f"{Colors.RED}❌ Python {required[0]}.{required[1]}+ required{Colors.RESET}")
        return False

def check_pip_packages() -> Tuple[int, int]:
    """Check required pip packages"""
    required_packages = {
        "requests": ">=2.31.0",
        "psutil": ">=5.9.0",
        "cryptography": ">=41.0.0",
        "paramiko": ">=3.3.0",
        "discord.py": ">=2.3.0",
        "telethon": ">=1.34.0",
        "slack-sdk": ">=3.27.0",
        "Flask": ">=3.0.0",
        "Flask-SocketIO": ">=5.3.0",
        "scapy": ">=2.5.0",
        "dnspython": ">=2.4.0",
        "matplotlib": ">=3.7.0",
        "reportlab": ">=4.0.0",
        "pynput": ">=1.7.6",
        "beautifulsoup4": ">=4.12.0",
        "PyYAML": ">=6.0",
        "tqdm": ">=4.66.0",
        "rich": ">=13.6.0",
        "click": ">=8.1.0",
        "python-dotenv": ">=1.0.0",
        "pyfiglet": ">=1.0.2",
        "termcolor": ">=2.3.0",
        "whois": ">=0.9.3",
        "qrcode": ">=7.4.2",
        "pyshorteners": ">=1.0.1",
        "pyautogui": ">=0.9.54",
        "pyperclip": ">=1.8.2",
        "netifaces": ">=0.11.0",
        "pywhatkit": ">=5.4",
        "google-api-python-client": ">=2.95.0",
    }
    
    installed = 0
    missing = 0
    outdated = 0
    
    print(f"\n{Colors.BLUE}Checking Python Packages...{Colors.RESET}")
    
    for package, version_required in sorted(required_packages.items()):
        try:
            version = importlib.metadata.version(package)
            print(f"{Colors.GREEN}✅{Colors.RESET} {package} {version}")
            installed += 1
        except importlib.metadata.PackageNotFoundError:
            print(f"{Colors.RED}❌{Colors.RESET} {package} {Colors.RED}NOT INSTALLED{Colors.RESET}")
            missing += 1
        except Exception as e:
            print(f"{Colors.YELLOW}⚠️{Colors.RESET} {package} - {e}")
            outdated += 1
    
    return installed, missing, outdated

def check_system_tools() -> List[str]:
    """Check required system tools"""
    required_tools = [
        "nmap",
        "curl",
        "wget",
        "nc",
        "dig",
        "traceroute",
        "ssh",
        "docker",
        "iptables",
        "arp-scan",
        "nikto",
        "hashcat",
        "signal-cli",
        "python3",
        "pip3",
        "git",
        "make",
        "gcc",
    ]
    
    available = []
    missing = []
    
    print(f"\n{Colors.BLUE}Checking System Tools...{Colors.RESET}")
    
    for tool in required_tools:
        if shutil.which(tool):
            print(f"{Colors.GREEN}✅{Colors.RESET} {tool}")
            available.append(tool)
        else:
            print(f"{Colors.RED}❌{Colors.RESET} {tool} {Colors.RED}NOT FOUND{Colors.RESET}")
            missing.append(tool)
    
    return available, missing

def check_docker_status() -> Dict:
    """Check Docker status and connectivity"""
    status = {
        "available": False,
        "version": None,
        "running": False,
        "images": []
    }
    
    try:
        result = subprocess.run(["docker", "--version"], capture_output=True, text=True, timeout=5)
        if result.returncode == 0:
            status["available"] = True
            status["version"] = result.stdout.strip()
            print(f"{Colors.GREEN}✅{Colors.RESET} Docker {status['version']}")
            
            result = subprocess.run(["docker", "ps", "-q"], capture_output=True, text=True, timeout=5)
            if result.returncode == 0 and result.stdout.strip():
                status["running"] = True
                print(f"{Colors.GREEN}✅{Colors.RESET} Docker containers running")
            
            result = subprocess.run(["docker", "images", "--format", "{{.Repository}}"], capture_output=True, text=True, timeout=5)
            if result.returncode == 0:
                status["images"] = [img for img in result.stdout.strip().split('\n') if img]
        else:
            print(f"{Colors.RED}❌{Colors.RESET} Docker not available")
    except Exception as e:
        print(f"{Colors.RED}❌{Colors.RESET} Docker error: {e}")
    
    return status

def check_network_connectivity() -> Dict:
    """Check network connectivity"""
    endpoints = [
        ("8.8.8.8", 80),
        ("1.1.1.1", 80),
        ("google.com", 80),
        ("github.com", 80),
    ]
    
    results = {}
    
    print(f"\n{Colors.BLUE}Checking Network Connectivity...{Colors.RESET}")
    
    for host, port in endpoints:
        try:
            import socket
            sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            sock.settimeout(3)
            result = sock.connect_ex((host, port))
            sock.close()
            
            if result == 0:
                print(f"{Colors.GREEN}✅{Colors.RESET} {host}:{port} reachable")
                results[f"{host}:{port}"] = True
            else:
                print(f"{Colors.YELLOW}⚠️{Colors.RESET} {host}:{port} not reachable")
                results[f"{host}:{port}"] = False
        except Exception as e:
            print(f"{Colors.RED}❌{Colors.RESET} {host}:{port} error: {e}")
            results[f"{host}:{port}"] = False
    
    return results

def check_directory_permissions():
    """Check directory permissions"""
    directories = [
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
        "cyclopus_platform_logs",
    ]
    
    print(f"\n{Colors.BLUE}Checking Directory Permissions...{Colors.RESET}")
    
    for directory in directories:
        try:
            os.makedirs(directory, exist_ok=True)
            if os.access(directory, os.W_OK):
                print(f"{Colors.GREEN}✅{Colors.RESET} {directory} writeable")
            else:
                print(f"{Colors.RED}❌{Colors.RESET} {directory} not writeable")
        except Exception as e:
            print(f"{Colors.RED}❌{Colors.RESET} {directory}: {e}")

def print_summary(installed: int, missing: int, outdated: int, 
                  available_tools: List[str], missing_tools: List[str],
                  docker_status: Dict):
    """Print final summary"""
    print(f"\n{Colors.CYAN}{'='*60}{Colors.RESET}")
    print(f"{Colors.BOLD}📊 Summary Report{Colors.RESET}")
    print(f"{Colors.CYAN}{'='*60}{Colors.RESET}")
    
    # Python Packages
    total = installed + missing + outdated
    print(f"\n{Colors.BLUE}📦 Python Packages:{Colors.RESET}")
    print(f"   ✅ Installed: {Colors.GREEN}{installed}{Colors.RESET}")
    print(f"   ❌ Missing: {Colors.RED}{missing}{Colors.RESET}")
    print(f"   ⚠️ Outdated: {Colors.YELLOW}{outdated}{Colors.RESET}")
    print(f"   📊 Total: {total}")
    
    if missing > 0:
        print(f"\n{Colors.YELLOW}💡 To install missing packages:{Colors.RESET}")
        print(f"   pip install -r requirements.txt")
    
    # System Tools
    print(f"\n{Colors.BLUE}🔧 System Tools:{Colors.RESET}")
    print(f"   ✅ Available: {Colors.GREEN}{len(available_tools)}{Colors.RESET}")
    print(f"   ❌ Missing: {Colors.RED}{len(missing_tools)}{Colors.RESET}")
    
    if missing_tools:
        print(f"\n{Colors.YELLOW}💡 Missing tools: {', '.join(missing_tools)}{Colors.RESET}")
        print(f"   Install using your package manager:")
        
        system = platform.system().lower()
        if system == 'linux':
            print(f"   apt-get install {' '.join(missing_tools)}")
        elif system == 'darwin':
            print(f"   brew install {' '.join(missing_tools)}")
        elif system == 'windows':
            print(f"   Use Chocolatey: choco install {' '.join(missing_tools)}")
    
    # Docker Status
    print(f"\n{Colors.BLUE}🐳 Docker:{Colors.RESET}")
    print(f"   Available: {'✅' if docker_status['available'] else '❌'}")
    if docker_status['available']:
        print(f"   Version: {docker_status['version']}")
        print(f"   Running: {'✅' if docker_status['running'] else '❌'}")
        print(f"   Images: {len(docker_status['images'])}")
    
    # Overall status
    print(f"\n{Colors.CYAN}{'='*60}{Colors.RESET}")
    if missing == 0 and not missing_tools:
        print(f"{Colors.GREEN}✅ All dependencies satisfied! Ready to run CYCLOPUS.{Colors.RESET}")
    else:
        print(f"{Colors.YELLOW}⚠️ Some dependencies are missing. Install them before running.{Colors.RESET}")
    
    print(f"{Colors.CYAN}{'='*60}{Colors.RESET}")

def main():
    """Main entry point"""
    print_header()
    
    # Check Python version
    python_ok = check_python_version()
    if not python_ok:
        print(f"{Colors.RED}❌ Python version check failed. Exiting.{Colors.RESET}")
        sys.exit(1)
    
    # Check pip packages
    installed, missing, outdated = check_pip_packages()
    
    # Check system tools
    available_tools, missing_tools = check_system_tools()
    
    # Check Docker
    docker_status = check_docker_status()
    
    # Check network
    check_network_connectivity()
    
    # Check directories
    check_directory_permissions()
    
    # Print summary
    print_summary(installed, missing, outdated, available_tools, missing_tools, docker_status)
    
    return 0

if __name__ == "__main__":
    sys.exit(main())