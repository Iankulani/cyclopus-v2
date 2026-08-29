# CYCLOPUS Dockerfile
# Multi-stage build for Cybersecurity Command & Control Platform

FROM alpine:3.19 AS builder

# Install build dependencies
RUN apk add --no-cache \
    python3 \
    py3-pip \
    py3-setuptools \
    py3-wheel \
    build-base \
    libffi-dev \
    openssl-dev \
    cargo \
    rust \
    gcc \
    musl-dev \
    python3-dev \
    linux-headers \
    nmap \
    curl \
    wget \
    netcat-openbsd \
    bind-tools \
    tcpdump \
    traceroute \
    iproute2 \
    iptables \
    arp-scan \
    macchanger \
    nikto \
    docker \
    docker-compose \
    git \
    bash \
    zsh \
    fish \
    tmux \
    vim \
    nano \
    htop \
    ncurses \
    openssh

# Install hashcat
RUN wget https://github.com/hashcat/hashcat/archive/refs/tags/v6.2.6.tar.gz && \
    tar -xzf v6.2.6.tar.gz && \
    cd hashcat-6.2.6 && \
    make && \
    make install && \
    cd .. && \
    rm -rf hashcat-6.2.6 v6.2.6.tar.gz

# Install signal-cli
RUN wget https://github.com/AsamK/signal-cli/releases/download/v0.12.4/signal-cli-0.12.4.tar.gz && \
    tar -xzf signal-cli-0.12.4.tar.gz && \
    mv signal-cli-0.12.4 /opt/signal-cli && \
    ln -s /opt/signal-cli/bin/signal-cli /usr/local/bin/signal-cli && \
    rm signal-cli-0.12.4.tar.gz

# Create application directory
WORKDIR /app

# Copy requirements first for better caching
COPY requirements.txt .

# Install Python dependencies
RUN pip3 install --no-cache-dir --upgrade pip && \
    pip3 install --no-cache-dir -r requirements.txt && \
    pip3 install --no-cache-dir \
    scapy \
    whois \
    pyshorteners \
    pywhatkit

# Create necessary directories
RUN mkdir -p /app/.cyclopus \
    /app/cyclopus_reports \
    /app/cyclopus_workspaces \
    /app/cyclopus_payloads \
    /app/cyclopus_phishing \
    /app/cyclopus_agents \
    /app/cyclopus_cracking \
    /app/cyclopus_docker_scans \
    /app/cyclopus_arp_logs \
    /app/cyclopus_mac_logs \
    /app/cyclopus_nat_logs \
    /app/cyclopus_email_composer \
    /app/cyclopus_pdf_reports \
    /app/cyclopus_ssh_keys \
    /app/cyclopus_ssh_config \
    /app/cyclopus_captured_credentials \
    /app/cyclopus_keylog_exfil \
    /app/cyclopus_deployments \
    /app/cyclopus_domain_hosting \
    /app/cyclopus_spear_phishing \
    /app/cyclopus_email_templates \
    /app/cyclopus_dos_logs \
    /app/cyclopus_c2_logs \
    /app/cyclopus_network_monitor \
    /app/cyclopus_transformer_cache \
    /app/cyclopus_platform_logs

# Copy application files
COPY cyclopus.py .
COPY requirement-check.py .
COPY test-commands.py .
COPY setup.py .
COPY cyclopus.yml .

# Create entrypoint script
RUN echo '#!/bin/bash\n\
echo "🦒 CYCLOPUS Starting..."\n\
echo "========================================="\n\
echo "Container: $(hostname)"\n\
echo "IP Address: $(hostname -I | awk "{print $1}")"\n\
echo "========================================="\n\
\n\
# Check if running as root\n\
if [ "$EUID" -eq 0 ]; then\n\
    echo "⚠️ Running as root - enabling advanced features"\n\
    # Enable IP forwarding for ARP spoofing\n\
    echo 1 > /proc/sys/net/ipv4/ip_forward\n\
    # Set up iptables for NAT\n\
    iptables -t nat -A POSTROUTING -j MASQUERADE\n\
    iptables -A FORWARD -j ACCEPT\n\
else\n\
    echo "⚠️ Not running as root - some features limited"\n\
fi\n\
\n\
# Run dependency check\n\
python3 requirement-check.py\n\
\n\
# Run the main application\n\
if [ "$1" = "test" ]; then\n\
    python3 test-commands.py\n\
elif [ "$1" = "shell" ]; then\n\
    /bin/bash\n\
else\n\
    python3 cyclopus.py\n\
fi\n\
' > /entrypoint.sh && chmod +x /entrypoint.sh

# Final stage
FROM alpine:3.19

# Install runtime dependencies
RUN apk add --no-cache \
    python3 \
    py3-pip \
    nmap \
    curl \
    wget \
    netcat-openbsd \
    bind-tools \
    tcpdump \
    traceroute \
    iproute2 \
    iptables \
    arp-scan \
    nikto \
    docker \
    bash \
    tmux \
    openssh \
    net-tools

# Copy installed packages from builder
COPY --from=builder /usr/lib/python3.11/site-packages /usr/lib/python3.11/site-packages
COPY --from=builder /usr/local/bin /usr/local/bin
COPY --from=builder /usr/local/sbin /usr/local/sbin
COPY --from=builder /opt/signal-cli /opt/signal-cli
COPY --from=builder /usr/local/bin/hashcat /usr/local/bin/hashcat

# Copy application
COPY --from=builder /app /app
COPY --from=builder /entrypoint.sh /entrypoint.sh

# Set working directory
WORKDIR /app

# Expose ports
EXPOSE 5000 8080 8000 8888

# Environment variables
ENV PYTHONUNBUFFERED=1 \
    CYCLOPUS_HOME=/app/.cyclopus \
    PATH="/usr/local/bin:${PATH}"

# Entrypoint
ENTRYPOINT ["/entrypoint.sh"]
CMD ["start"]