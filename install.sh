#!/bin/bash

# IGT-SDN Installation Script
# Created for IGT-SDN - Integrated Security Testing Framework

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Display banner
display_banner() {
    echo -e "${GREEN}"
    echo '╔══════════════════════════════════════════╗'
    echo '║ ██╗ ██████╗ ████████╗   ███████╗██████╗ ███╗   ██╗ ║'
    echo '║ ██║██╔════╝ ╚══██╔══╝   ██╔════╝██╔══██╗████╗  ██║ ║'
    echo '║ ██║██║  ███╗   ██║█████╗██║     ██║  ██║██╔██╗ ██║ ║'
    echo '║ ██║██║   ██║   ██║╚════╝██║     ██║  ██║██║╚██╗██║ ║'
    echo '║ ██║╚██████╔╝   ██║      ███████╗██████╔╝██║ ╚████║ ║'
    echo '║ ╚═╝ ╚═════╝    ╚═╝      ╚══════╝╚═════╝ ╚═╝  ╚═══╝ ║'
    echo '╠══════════════════════════════════════════╣'
    echo '║          I N S T A L L A T I O N         ║'
    echo '╚══════════════════════════════════════════╝'
    echo -e "${NC}"
}

# Check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        echo -e "${YELLOW}[!] Running as root user${NC}"
        return 0
    else
        echo -e "${YELLOW}[!] Running as normal user${NC}"
        return 1
    fi
}

# Detect package manager
detect_package_manager() {
    if command -v apt &> /dev/null; then
        echo "apt"
    elif command -v yum &> /dev/null; then
        echo "yum"
    elif command -v dnf &> /dev/null; then
        echo "dnf"
    elif command -v pacman &> /dev/null; then
        echo "pacman"
    else
        echo "unknown"
    fi
}

# Install dependencies
install_dependencies() {
    local pkg_manager=$(detect_package_manager)
    
    echo -e "${BLUE}[*] Installing dependencies using $pkg_manager${NC}"
    
    case $pkg_manager in
        "apt")
            sudo apt update
            sudo apt install -y curl tcpdump nmap whois dnsutils net-tools
            ;;
        "yum")
            sudo yum update -y
            sudo yum install -y curl tcpdump nmap whois bind-utils net-tools
            ;;
        "dnf")
            sudo dnf update -y
            sudo dnf install -y curl tcpdump nmap whois bind-utils net-tools
            ;;
        "pacman")
            sudo pacman -Syu --noconfirm
            sudo pacman -S --noconfirm curl tcpdump nmap whois dnsutils net-tools
            ;;
        *)
            echo -e "${RED}[!] Could not detect package manager${NC}"
            echo -e "${YELLOW}[!] Please manually install: curl, tcpdump, nmap, whois, dnsutils${NC}"
            return 1
            ;;
    esac
    
    return 0
}

# Install optional tools
install_optional_tools() {
    echo -e "${BLUE}[*] Installing optional tools${NC}"
    
    local pkg_manager=$(detect_package_manager)
    
    case $pkg_manager in
        "apt")
            sudo apt install -y nikto dirb sshpass wireless-tools python3 python3-pip
            ;;
        "yum"|"dnf")
            sudo $pkg_manager install -y nikto dirb sshpass wireless-tools python3 python3-pip
            ;;
        "pacman")
            sudo pacman -S --noconfirm nikto dirb sshpass wireless_tools python python-pip
            ;;
    esac
    
    # Install Python packages
    if command -v pip3 &> /dev/null; then
        pip3 install requests beautifulsoup4
    elif command -v pip &> /dev/null; then
        pip install requests beautifulsoup4
    fi
}

# Check existing installation
check_existing_installation() {
    if [[ -f "run.sh" ]]; then
        echo -e "${GREEN}[+] run.sh script found${NC}"
        return 0
    else
        echo -e "${RED}[!] run.sh not found in current directory${NC}"
        return 1
    fi
}

# Make script executable
make_executable() {
    echo -e "${BLUE}[*] Setting executable permissions${NC}"
    chmod +x run.sh
    
    if [[ -f "install.sh" ]]; then
        chmod +x install.sh
    fi
}

# Create desktop entry (optional)
create_desktop_entry() {
    if [[ -d "/usr/share/applications" ]] && check_root; then
        echo -e "${BLUE}[*] Creating desktop entry${NC}"
        
        cat > /usr/share/applications/igt-sdn.desktop << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=IGT-SDN
Comment=Integrated Security Testing Framework
Exec=/bin/bash -c "cd $(pwd) && ./run.sh"
Icon=terminal
Terminal=true
Categories=System;Security;
Keywords=security;testing;penetration;
EOF
        
        echo -e "${GREEN}[+] Desktop entry created${NC}"
    fi
}

# Create symlink in PATH
create_symlink() {
    if check_root; then
        echo -e "${BLUE}[*] Creating system symlink${NC}"
        sudo ln -sf "$(pwd)/run.sh" /usr/local/bin/igt-sdn
        echo -e "${GREEN}[+] Symlink created: /usr/local/bin/igt-sdn${NC}"
    else
        echo -e "${YELLOW}[!] Skipping system symlink (requires root)${NC}"
    fi
}

# Verify installation
verify_installation() {
    echo -e "${BLUE}[*] Verifying installation${NC}"
    
    local missing_tools=()
    
    # Check essential tools
    for tool in curl nmap whois dig; do
        if ! command -v $tool &> /dev/null; then
            missing_tools+=("$tool")
        fi
    done
    
    if [[ ${#missing_tools[@]} -eq 0 ]]; then
        echo -e "${GREEN}[+] All essential tools are installed${NC}"
    else
        echo -e "${YELLOW}[!] Missing tools: ${missing_tools[*]}${NC}"
    fi
    
    # Check main script
    if [[ -x "run.sh" ]]; then
        echo -e "${GREEN}[+] run.sh script is ready to use${NC}"
    else
        echo -e "${RED}[!] run.sh script is not executable${NC}"
    fi
}

# Display usage information
show_usage() {
    echo -e "${GREEN}"
    echo "Usage: ./install.sh [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -h, --help          Show this help message"
    echo "  -b, --basic         Basic installation (essential tools only)"
    echo "  -f, --full          Full installation (all optional tools)"
    echo "  -d, --desktop       Create desktop entry (requires root)"
    echo "  -s, --symlink       Create system symlink (requires root)"
    echo ""
    echo "Examples:"
    echo "  ./install.sh         # Interactive installation"
    echo "  ./install.sh --full  # Full automated installation"
    echo "  sudo ./install.sh -d # Install with desktop entry"
    echo -e "${NC}"
}

# Main installation function
main_installation() {
    local basic_only=$1
    local create_desktop=$2
    local create_sym=$3
    
    display_banner
    
    echo -e "${YELLOW}[!] Starting IGT-SDN Installation${NC}"
    echo -e "${CYAN}=========================================${NC}"
    
    # Check if script exists
    if ! check_existing_installation; then
        echo -e "${RED}[!] Please run this script from the IGT-SDN directory${NC}"
        exit 1
    fi
    
    # Install dependencies
    if ! install_dependencies; then
        echo -e "${RED}[!] Failed to install dependencies${NC}"
        exit 1
    fi
    
    # Install optional tools if not basic mode
    if [[ $basic_only -eq 0 ]]; then
        install_optional_tools
    else
        echo -e "${YELLOW}[!] Skipping optional tools (basic mode)${NC}"
    fi
    
    # Make executable
    make_executable
    
    # Create desktop entry if requested
    if [[ $create_desktop -eq 1 ]]; then
        create_desktop_entry
    fi
    
    # Create symlink if requested
    if [[ $create_sym -eq 1 ]]; then
        create_symlink
    fi
    
    # Verify installation
    verify_installation
    
    echo -e "${GREEN}"
    echo "╔══════════════════════════════════════════╗"
    echo "║        INSTALLATION COMPLETE!           ║"
    echo "╠══════════════════════════════════════════╣"
    echo "║ To start IGT-SDN:                        ║"
    echo "║   ./run.sh                               ║"
    echo "║                                          ║"
    echo "║ If symlink was created:                  ║"
    echo "║   igt-sdn                                ║"
    echo "╚══════════════════════════════════════════╝"
    echo -e "${NC}"
    
    echo -e "${YELLOW}[!] Important: Use only for authorized testing!${NC}"
}

# Parse command line arguments
parse_arguments() {
    local basic_only=0
    local create_desktop=0
    local create_sym=0
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_usage
                exit 0
                ;;
            -b|--basic)
                basic_only=1
                ;;
            -f|--full)
                basic_only=0
                ;;
            -d|--desktop)
                create_desktop=1
                ;;
            -s|--symlink)
                create_sym=1
                ;;
            *)
                echo -e "${RED}[!] Unknown option: $1${NC}"
                show_usage
                exit 1
                ;;
        esac
        shift
    done
    
    main_installation $basic_only $create_desktop $create_sym
}

# Interactive installation
interactive_installation() {
    display_banner
    
    echo -e "${YELLOW}[?] IGT-SDN Interactive Installation${NC}"
    echo ""
    
    # Check root
    check_root
    echo ""
    
    # Installation type
    echo -e "${BLUE}[?] Select installation type:${NC}"
    echo "1) Basic (essential tools only)"
    echo "2) Full (all optional tools)"
    echo "3) Custom"
    read -p "Enter choice [1-3]: " install_type
    
    case $install_type in
        1) basic_only=1 ;;
        2) basic_only=0 ;;
        3) basic_only=0 ;;
        *) basic_only=0 ;;
    esac
    
    # Additional options
    create_desktop=0
    create_sym=0
    
    if [[ $install_type -eq 3 ]] || [[ $install_type -eq 2 ]]; then
        if check_root; then
            read -p "Create desktop entry? [y/N]: " desktop_choice
            if [[ $desktop_choice =~ ^[Yy]$ ]]; then
                create_desktop=1
            fi
            
            read -p "Create system symlink? [y/N]: " sym_choice
            if [[ $sym_choice =~ ^[Yy]$ ]]; then
                create_sym=1
            fi
        fi
    fi
    
    main_installation $basic_only $create_desktop $create_sym
}

# Check if arguments provided
if [[ $# -eq 0 ]]; then
    interactive_installation
else
    parse_arguments "$@"
fi
