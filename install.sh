#!/bin/bash
# CYCLOPUS Bash Installation Script

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
RESET='\033[0m'

echo -e "${CYAN}╔══════════════════════════════════════════════════════════════╗"
echo -e "║${BOLD}      CYCLOPUS Installation Script v2.0.0                    ${CYAN}║"
echo -e "╚══════════════════════════════════════════════════════════════╝${RESET}"

# Detect OS
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if [[ -f /etc/debian_version ]]; then
            echo "debian"
        elif [[ -f /etc/redhat-release ]]; then
            echo "redhat"
        elif [[ -f /etc/arch-release ]]; then
            echo "arch"
        elif [[ -f /etc/alpine-release ]]; then
            echo "alpine"
        else
            echo "linux"
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
        echo "windows"
    else
        echo "unknown"
    fi
}

OS=$(detect_os)
echo -e "${BLUE}Detected OS: ${BOLD}${OS}${RESET}"

# Check Python version
check_python() {
    echo -e "${BLUE}Checking Python...${RESET}"
    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version | cut -d ' ' -f 2)
        echo -e "${GREEN}✅ Python ${PYTHON_VERSION} found${RESET}"
        return 0
    else
        echo -e "${RED}❌ Python 3 not found${RESET}"
        return 1
    fi
}

# Install dependencies based on OS
install_deps() {
    echo -e "${BLUE}Installing system dependencies...${RESET}"
    
    case $OS in
        debian)
            echo -e "${YELLOW}Debian/Ubuntu detected${RESET}"
            sudo apt-get update
            sudo apt-get install -y \
                python3 python3-pip python3-dev \
                nmap curl wget netcat-openbsd bind9-dnsutils \
                traceroute openssh-client iptables arp-scan \
                nikto docker docker-compose git make gcc \
                libffi-dev libssl-dev build-essential \
                tcpdump iproute2 macchanger \
                hashcat wordlists python3-venv
            ;;
        redhat)
            echo -e "${YELLOW}RHEL/CentOS/Fedora detected${RESET}"
            sudo dnf install -y \
                python3 python3-pip python3-devel \
                nmap curl wget nc bind-utils \
                traceroute openssh-clients iptables arp-scan \
                nikto docker docker-compose git make gcc \
                libffi-devel openssl-devel \
                tcpdump iproute macchanger \
                hashcat wordlists python3-virtualenv
            ;;
        arch)
            echo -e "${YELLOW}Arch Linux detected${RESET}"
            sudo pacman -S --needed \
                python python-pip \
                nmap curl wget netcat bind-tools \
                traceroute openssh iptables arp-scan \
                nikto docker docker-compose git make gcc \
                libffi openssl \
                tcpdump iproute2 macchanger \
                hashcat wordlists
            ;;
        alpine)
            echo -e "${YELLOW}Alpine Linux detected${RESET}"
            apk add --no-cache \
                python3 py3-pip python3-dev \
                nmap curl wget netcat-openbsd bind-tools \
                traceroute openssh iptables arp-scan \
                nikto docker docker-compose git make gcc \
                libffi-dev openssl-dev \
                tcpdump iproute2 macchanger \
                hashcat
            ;;
        macos)
            echo -e "${YELLOW}macOS detected${RESET}"
            if ! command -v brew &> /dev/null; then
                echo -e "${RED}❌ Homebrew not found. Installing...${RESET}"
                /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
            fi
            brew install \
                python3 nmap curl wget netcat bind \
                traceroute openssh iptables arp-scan \
                nikto docker docker-compose git make gcc \
                libffi openssl \
                tcpdump macchanger \
                hashcat wordlists
            ;;
        windows)
            echo -e "${YELLOW}Windows detected${RESET}"
            echo -e "${YELLOW}Please install using the Windows installer or WSL${RESET}"
            ;;
        *)
            echo -e "${RED}❌ Unsupported OS: ${OS}${RESET}"
            return 1
            ;;
    esac
}

# Install Python packages
install_python_packages() {
    echo -e "${BLUE}Installing Python packages...${RESET}"
    
    if [ -f "requirements.txt" ]; then
        pip3 install --upgrade pip
        pip3 install -r requirements.txt
        echo -e "${GREEN}✅ Python packages installed${RESET}"
    else
        echo -e "${RED}❌ requirements.txt not found${RESET}"
        return 1
    fi
}

# Create directories
create_directories() {
    echo -e "${BLUE}Creating directory structure...${RESET}"
    
    DIRECTORIES=(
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
    )
    
    for dir in "${DIRECTORIES[@]}"; do
        mkdir -p "$dir"
        echo -e "${GREEN}✅ Created: $dir${RESET}"
    done
}

# Download wordlists
download_wordlists() {
    echo -e "${BLUE}Downloading wordlists...${RESET}"
    
    WORDLIST_DIR=".cyclopus/wordlists"
    mkdir -p "$WORDLIST_DIR"
    
    # Download rockyou.txt if not exists
    if [ ! -f "$WORDLIST_DIR/rockyou.txt" ]; then
        echo -e "${YELLOW}Downloading rockyou.txt...${RESET}"
        wget -O "$WORDLIST_DIR/rockyou.txt.gz" \
            https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt.gz 2>/dev/null || true
        if [ -f "$WORDLIST_DIR/rockyou.txt.gz" ]; then
            gunzip "$WORDLIST_DIR/rockyou.txt.gz"
            echo -e "${GREEN}✅ rockyou.txt downloaded${RESET}"
        fi
    fi
    
    # Download SecLists if not exists
    if [ ! -f "$WORDLIST_DIR/SecLists" ]; then
        echo -e "${YELLOW}Downloading SecLists...${RESET}"
        git clone --depth 1 https://github.com/danielmiessler/SecLists.git "$WORDLIST_DIR/SecLists" 2>/dev/null || true
        if [ -d "$WORDLIST_DIR/SecLists" ]; then
            echo -e "${GREEN}✅ SecLists downloaded${RESET}"
        fi
    fi
}

# Setup Docker
setup_docker() {
    echo -e "${BLUE}Setting up Docker...${RESET}"
    
    if command -v docker &> /dev/null; then
        echo -e "${GREEN}✅ Docker found${RESET}"
        
        # Add current user to docker group
        if [[ "$OS" != "windows" ]] && [[ "$OS" != "macos" ]]; then
            sudo usermod -aG docker "$USER" 2>/dev/null || true
            echo -e "${YELLOW}Added user to docker group (requires logout)${RESET}"
        fi
        
        # Check if docker-compose is available
        if ! command -v docker-compose &> /dev/null; then
            echo -e "${YELLOW}⚠️ docker-compose not found${RESET}"
            echo -e "${YELLOW}Installing docker-compose...${RESET}"
            sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
                -o /usr/local/bin/docker-compose
            sudo chmod +x /usr/local/bin/docker-compose
            echo -e "${GREEN}✅ docker-compose installed${RESET}"
        fi
    else
        echo -e "${RED}❌ Docker not found${RESET}"
        echo -e "${YELLOW}Install Docker from: https://docs.docker.com/get-docker/${RESET}"
    fi
}

# Setup signal-cli
setup_signal() {
    echo -e "${BLUE}Setting up signal-cli...${RESET}"
    
    if command -v signal-cli &> /dev/null; then
        echo -e "${GREEN}✅ signal-cli found${RESET}"
        return
    fi
    
    echo -e "${YELLOW}Installing signal-cli...${RESET}"
    
    if [[ "$OS" == "debian" ]] || [[ "$OS" == "alpine" ]]; then
        wget -O /tmp/signal-cli.tar.gz \
            "https://github.com/AsamK/signal-cli/releases/download/v0.12.4/signal-cli-0.12.4.tar.gz"
        sudo tar -xzf /tmp/signal-cli.tar.gz -C /opt/
        sudo ln -sf "/opt/signal-cli-0.12.4/bin/signal-cli" /usr/local/bin/signal-cli
        rm /tmp/signal-cli.tar.gz
        echo -e "${GREEN}✅ signal-cli installed${RESET}"
    else
        echo -e "${YELLOW}Please install signal-cli manually${RESET}"
    fi
}

# Create service file
create_service() {
    echo -e "${BLUE}Creating systemd service...${RESET}"
    
    if [[ "$OS" == "debian" ]] || [[ "$OS" == "redhat" ]]; then
        cat > /tmp/cyclopus.service << EOF
[Unit]
Description=CYCLOPUS Security Platform
After=network.target docker.service

[Service]
Type=simple
User=$USER
WorkingDirectory=$(pwd)
Environment="PYTHONUNBUFFERED=1"
ExecStart=/usr/bin/python3 $(pwd)/cyclopus.py
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF
        
        sudo mv /tmp/cyclopus.service /etc/systemd/system/
        sudo systemctl daemon-reload
        echo -e "${GREEN}✅ Service created: cyclopus.service${RESET}"
        echo -e "${YELLOW}To start: sudo systemctl start cyclopus${RESET}"
        echo -e "${YELLOW}To enable: sudo systemctl enable cyclopus${RESET}"
    fi
}

# Create alias
create_alias() {
    echo -e "${BLUE}Creating shell alias...${RESET}"
    
    SHELL_RC="$HOME/.bashrc"
    if [[ "$SHELL" == *"zsh"* ]]; then
        SHELL_RC="$HOME/.zshrc"
    fi
    
    if ! grep -q "alias cyclopus" "$SHELL_RC" 2>/dev/null; then
        echo "alias cyclopus='python3 $(pwd)/cyclopus.py'" >> "$SHELL_RC"
        echo -e "${GREEN}✅ Alias added to $SHELL_RC${RESET}"
        echo -e "${YELLOW}Run: source $SHELL_RC${RESET}"
    fi
}

# Main installation
main() {
    echo -e "\n${CYAN}Starting installation...${RESET}\n"
    
    # Step 1: Check Python
    if ! check_python; then
        echo -e "${RED}❌ Python 3 is required. Please install Python 3.8+${RESET}"
        exit 1
    fi
    
    # Step 2: Install system dependencies
    install_deps || echo -e "${YELLOW}⚠️ Some dependencies may have failed${RESET}"
    
    # Step 3: Install Python packages
    install_python_packages || echo -e "${YELLOW}⚠️ Some packages may have failed${RESET}"
    
    # Step 4: Create directories
    create_directories
    
    # Step 5: Download wordlists
    download_wordlists
    
    # Step 6: Setup Docker
    setup_docker
    
    # Step 7: Setup signal-cli
    setup_signal
    
    # Step 8: Create service
    create_service
    
    # Step 9: Create alias
    create_alias
    
    # Step 10: Run dependency check
    echo -e "\n${BLUE}Running dependency check...${RESET}"
    python3 requirement-check.py || echo -e "${YELLOW}⚠️ Dependency check completed with warnings${RESET}"
    
    echo -e "\n${GREEN}${BOLD}🎉 CYCLOPUS Installation Complete!${RESET}"
    echo -e "\n${CYAN}To start CYCLOPUS:${RESET}"
    echo -e "  ${BOLD}python3 cyclopus.py${RESET}"
    echo -e "\n${CYAN}Or using Docker:${RESET}"
    echo -e "  ${BOLD}docker-compose up -d${RESET}"
    echo -e "\n${CYAN}For more info:${RESET}"
    echo -e "  ${BOLD}cat README.md${RESET}"
}

# Run main with error handling
main "$@"