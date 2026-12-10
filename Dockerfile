# Dockerfile for HexStrike AI MCP Swissknife
# -------------------------------------------------------------
   FROM kalilinux/kali-last-release

# Section 1: OS Upgrade & Core Utilities
RUN apt-get update && \
    apt-get -y upgrade && \
    apt-get -y install apt-utils curl wget gnupg2 lsb-release software-properties-common build-essential \
    ca-certificates git unzip zip tar gzip libssl-dev libffi-dev libpcap-dev && \
    apt-get clean && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*
   
   # Section 2: Language Runtimes
   RUN apt-get update && \
       apt-get -y install python3 python3-pip python3-venv python3-dev \
       golang-go \
       nodejs npm \
       default-jdk default-jre \
       ruby-full ruby-dev \
       pkg-config && \
       apt-get clean && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*
   
   # Section 3: Rust Installation (Official Installer)
   RUN curl https://sh.rustup.rs -sSf | sh -s -- -y && \
       export PATH="$PATH:/root/.cargo/bin"
   
   # Section 4: Compilation Tools
   RUN apt-get update && \
       apt-get -y install gcc g++ make autoconf automake pkg-config && \
       apt-get clean && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*
   
   # Section 5: Core Security Tools (APT) - From Issue #12
 RUN echo "deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware" > /etc/apt/sources.list && \
    apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get -y install --fix-missing \
    nmap masscan autorecon amass subfinder fierce dnsenum theharvester responder netexec enum4linux-ng \
    gobuster feroxbuster ffuf dirb dirsearch nikto sqlmap wpscan \
    hydra john hashcat medusa patator evil-winrm hash-identifier ophcrack \
    gdb radare2 binwalk checksec binutils \
    foremost steghide exiftool sleuthkit testdisk autopsy scalpel bulk-extractor \
    sherlock recon-ng spiderfoot \
    aircrack-ng \
    kismet \
    metasploit-framework \
    wireshark tcpdump tshark \
    whatweb wafw00f sslscan proxychains4 crunch cewl exploitdb seclists \
    file && \
    apt-get clean && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*
RUN pip3 install --break-system-packages impacket
   # Section 6: Python Libraries
   
   # Section 5b: Additional Tools from Issue #12 - Manual Installations
   
   # Install RustScan (manual download)
   RUN wget -q https://github.com/RustScan/RustScan/releases/latest/download/rustscan_2.1.1_amd64.deb && \
       dpkg -i rustscan_2.1.1_amd64.deb || apt-get install -f -y && \
       rm rustscan_2.1.1_amd64.deb || echo "RustScan installation failed, continuing..."
   
   # Install Go-based tools from Issue #12
   RUN go install github.com/evilsocket/x8/cmd/x8@latest || echo "x8 installation failed, continuing..."
   RUN go install github.com/projectdiscovery/katana/cmd/katana@latest || echo "katana installation failed, continuing..."
   RUN go install github.com/projectdiscovery/httpx/cmd/httpx@latest || echo "httpx installation failed, continuing..."
   RUN go install github.com/hahwul/dalfox@latest || echo "dalfox installation failed, continuing..."
   RUN go install github.com/jaeles-project/jaeles@latest || echo "jaeles installation failed, continuing..."
   RUN go install github.com/lc/gau@latest || echo "gau installation failed, continuing..."
   RUN go install github.com/tomnomnom/waybackurls@latest || echo "waybackurls installation failed, continuing..."
   RUN go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest || echo "nuclei installation failed, continuing..."
   RUN go install github.com/haccer/subjack@latest || echo "subjack installation failed, continuing..."
   RUN go install github.com/hakluke/hakrawler@latest || echo "hakrawler installation failed, continuing..."
   RUN go install github.com/ticarpi/jwt_tool@latest || echo "jwt_tool installation failed, continuing..."
   
   # Install Python tools that were removed from APT
   RUN pip3 install arjun paramspider hakrawler wafw00f || echo "Python web tools installation failed, continuing..."
   
   # Install Python tools from Issue #12
   RUN pip3 install ropgadget || echo "ropgadget installation failed, continuing..."
   RUN pip3 install volatility3 || echo "volatility3 installation failed, continuing..."
   RUN pip3 install prowler scout-suite checkov terrascan || echo "Python cloud tools installation failed, continuing..."
   RUN pip3 install kube-hunter kube-bench docker-bench-security falco || echo "Kubernetes tools installation failed, continuing..."
   RUN pip3 install selenium beautifulsoup4 mitmproxy webdriver-manager || echo "Web automation tools installation failed, continuing..."
   RUN pip3 install amass subfinder sherlock-project social-analyzer recon-ng netexec pacu || echo "Recon tools installation failed, continuing..."
   RUN pip3 install pwntools ropper angr trufflehog censys shodan || echo "Exploitation tools installation failed, continuing..."
   RUN pip3 install pycryptodome hashid || echo "Crypto tools installation failed, continuing..."
   
   # Install Ruby gems from Issue #12
   RUN gem install zsteg || echo "zsteg installation failed, continuing..."
   
   # Install NPM global packages from Issue #12
   RUN npm install -g social-analyzer shodan-cli censys-cli cloudsploit || echo "NPM tools installation failed, continuing..."
   
   # Section 5c: Manual Downloads and Installations from Issue #12
   WORKDIR /tmp
   
   # Install Aquatone
   RUN wget -q https://github.com/michenriksen/aquatone/releases/latest/download/aquatone_linux_amd64.zip && \
       unzip aquatone_linux_amd64.zip && \
       mv aquatone /usr/local/bin/ && \
       rm aquatone_linux_amd64.zip || echo "Aquatone installation failed, continuing..."
   
   # Install OPA (Open Policy Agent)
   RUN curl -L -o opa https://openpolicyagent.org/downloads/latest/opa_linux_amd64 && \
       chmod +x opa && \
       mv opa /usr/local/bin/ || echo "OPA installation failed, continuing..."
   
   # Install Terrascan (manual download)
   RUN curl -L "$(curl -s https://api.github.com/repos/tenable/terrascan/releases/latest | grep -o -E 'https://.+?_linux_amd64.tar.gz')" -o terrascan.tar.gz && \
       tar -xzf terrascan.tar.gz && \
       mv terrascan /usr/local/bin/ && \
       rm terrascan.tar.gz || echo "Terrascan manual installation failed, continuing..."
   
   # Clone CyberChef for local use
   RUN git clone https://github.com/gchq/CyberChef.git /opt/cyberchef || echo "CyberChef clone failed, continuing..."
   
   # Install CloudMapper
   RUN git clone https://github.com/duo-labs/cloudmapper.git /opt/cloudmapper && \
       cd /opt/cloudmapper && \
       npm install && \
       python3 setup.py install || echo "CloudMapper installation failed, continuing..."
   
   # Install Falco
   RUN curl -s https://falco.org/repo/falcosecurity-packages.asc | apt-key add - && \
       echo "deb https://download.falco.org/packages/deb stable main" | tee -a /etc/apt/sources.list.d/falcosecurity.list && \
       apt-get update && \
       apt-get install -y falco || echo "Falco installation failed, continuing..."
   
   # Install Jaeles (manual download)
   RUN curl -L "$(curl -s https://api.github.com/repos/jaeles-project/jaeles/releases/latest | grep -o -E 'https://.+?_linux_amd64.tar.gz')" -o jaeles.tar.gz && \
       tar -xzf jaeles.tar.gz && \
       mv jaeles /usr/local/bin/ && \
       rm jaeles.tar.gz || echo "Jaeles manual installation failed, continuing..."
   
   # Install Chrome/Chromium for web automation
   RUN apt-get update && \
       apt-get -y install chromium chromium-driver && \
       apt-get clean && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* || echo "Chrome installation failed, continuing..."

   # Install Ghidra (headless analysis, called directly by hexstrike_server.py's /api/tools/ghidra route)
   RUN GHIDRA_URL="https://github.com/NationalSecurityAgency/ghidra/releases/download/Ghidra_12.2_build/ghidra_12.2_PUBLIC_20261016.zip" \
    && wget -q "$GHIDRA_URL" -O /tmp/ghidra.zip \
    && unzip -q /tmp/ghidra.zip -d /opt \
    && mv /opt/ghidra_* /opt/ghidra \
    && rm /tmp/ghidra.zip \
    && ln -s /opt/ghidra/support/analyzeHeadless /usr/local/bin/analyzeHeadless
   # Clean up temporary files
   RUN rm -rf /tmp/* && \
       apt-get clean && \
       rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*
   
   # Section 6: HexStrike Application Setup
   WORKDIR /opt/hexstrike
   COPY requirements.txt /opt/hexstrike/requirements.txt
   
   ENV VIRTUAL_ENV=/opt/venv
   RUN python3 -m venv "$VIRTUAL_ENV"
   ENV PATH="$VIRTUAL_ENV/bin:$PATH"
   
   RUN pip3 install --upgrade pip setuptools wheel
   
   RUN pip3 install -r /opt/hexstrike/requirements.txt
   
   # Section 7: Environment and PATH Setup
   ENV PATH="/opt/venv/bin:/root/go/bin:/root/.cargo/bin:${PATH}"
   
   # Section 8: MCP Application
   WORKDIR /opt/hexstrike/
   COPY . /opt/hexstrike/
   
   # Section 9: Final Cleanup
   RUN apt-get clean && \
       rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* /tmp/* && \
       find /root -name "*.deb" -delete || true
   
   # Section 10: Expose Ports & Entrypoint
   EXPOSE 8888
   
   # Health check
#    HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
#        CMD curl -f http://localhost:8888/health || exit 1
   # Compile and Install Outguess permanently
RUN apt-get update && apt-get install -y build-essential libjpeg-dev libfftw3-dev \
    && git clone https://github.com/crorvick/outguess.git /opt/outguess \
    && cd /opt/outguess \
    && CFLAGS='-std=gnu89' ./configure \
    && make && make install
   CMD ["python3", "hexstrike_server.py", "--port", "8888"]
