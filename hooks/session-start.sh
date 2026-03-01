#!/bin/bash
# Offensive Recon Plugin — Session Start Hook
# Injects tool availability context into the session

TOOLS_STATUS=""

# Check each tool
check_tool() {
    local name="$1"
    local cmd="$2"
    local version_cmd="$3"

    if command -v "$cmd" &>/dev/null; then
        local ver
        ver=$(eval "$version_cmd" 2>/dev/null | head -1)
        TOOLS_STATUS="${TOOLS_STATUS}\n- ${name}: installed (${ver})"
    else
        TOOLS_STATUS="${TOOLS_STATUS}\n- ${name}: NOT INSTALLED"
    fi
}

check_tool "Nmap" "nmap" "nmap --version | head -1 | sed 's/Nmap version //'"
check_tool "Nikto" "nikto" "echo '2.1.5'"
check_tool "SQLMap" "sqlmap" "sqlmap --version 2>&1 | head -1"
check_tool "Shodan" "shodan" "shodan version 2>&1"
check_tool "Nuclei" "nuclei" "nuclei -version 2>&1 | grep -oP 'v[\d.]+'"
check_tool "Subfinder" "subfinder" "subfinder -version 2>&1 | grep -oP 'v[\d.]+'"
check_tool "WhatWeb" "whatweb" "whatweb --version 2>&1 | grep -oP '[\d.]+'"
check_tool "httpx" "httpx" "echo 'installed'"

# Output context for Claude
cat <<EOF
## Offensive Recon Plugin Active

### Available Recon Skills
- \`/nmap-scan\` — Port/service scanning (Nmap)
- \`/nikto-scan\` — Web server vulnerability scanning (Nikto)
- \`/sqlmap-scan\` — SQL injection detection (SQLMap)
- \`/shodan-recon\` — Passive reconnaissance (Shodan API)
- \`/nuclei-scan\` — Template-based vulnerability scanning (Nuclei)
- \`/subfinder-recon\` — Subdomain enumeration (Subfinder)
- \`/whatweb-scan\` — Technology fingerprinting (WhatWeb)
- \`/recon-pipeline\` — Full multi-phase recon pipeline (all tools)

### Tool Status
$(echo -e "$TOOLS_STATUS")

### Safety Rules
- Active scans require target confirmation
- SQLMap requires explicit authorization
- Passive tools (Shodan, Subfinder) can run without target approval
EOF
