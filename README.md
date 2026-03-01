# Offensive Recon Plugin for Claude Code

A Claude Code plugin providing **8 skills + 2 agents** for multi-phase offensive reconnaissance and security assessment.

## Skills

| Skill | Tool | Type | Description |
|-------|------|------|-------------|
| `/nmap-scan` | Nmap | Active | Port scanning, service detection, OS fingerprinting |
| `/nikto-scan` | Nikto | Active | Web server vulnerability scanning |
| `/sqlmap-scan` | SQLMap | Active | SQL injection detection and testing |
| `/shodan-recon` | Shodan | Passive | API-based host/domain intelligence |
| `/nuclei-scan` | Nuclei | Active | Template-based vulnerability scanning |
| `/subfinder-recon` | Subfinder | Passive | Subdomain enumeration |
| `/whatweb-scan` | WhatWeb | Passive/Active | Technology fingerprinting |
| `/recon-pipeline` | All | Orchestrated | Full 3-phase recon pipeline |

## Agents

| Agent | Role |
|-------|------|
| `recon-orchestrator` | Coordinates tools across Passive → Discovery → Assessment phases |
| `finding-analyst` | Deduplicates findings, maps to OWASP Top 10 / NCSA categories |

## Pipeline Architecture

```
Phase 1: Passive Recon (no traffic to target)
├── Shodan (host info, known CVEs)
├── Subfinder (subdomain enumeration)
└── WhatWeb level 1 (tech fingerprinting)
         │
Phase 2: Discovery (active scanning)
├── httpx (live host verification)
└── Nmap (port/service detection)
         │
Phase 3: Assessment (vulnerability scanning)
├── Nuclei (template-based scanning)
├── Nikto (web server vulnerabilities)
└── SQLMap (SQL injection, conditional)
         │
Finding Analyst → Combined Report
```

## Prerequisites

Install the required tools:

```bash
# Core tools
sudo apt install nmap nikto sqlmap whatweb

# Go-based tools (Nuclei, Subfinder, httpx)
# Download from ProjectDiscovery releases:
# https://github.com/projectdiscovery/nuclei/releases
# https://github.com/projectdiscovery/subfinder/releases
# https://github.com/projectdiscovery/httpx/releases

# Shodan CLI
pip install shodan
shodan init <YOUR_API_KEY>
```

## Installation

### As a Claude Code Plugin

```bash
# Clone to your plugins directory
git clone https://github.com/mahuttha/offensive-recon.git \
  ~/.claude/plugins/marketplaces/offensive-recon

# Add to ~/.claude/settings.json under enabledPlugins:
# "offensive-recon@offensive-recon": true
```

### Custom Nuclei Templates (Optional)

If you have custom templates (e.g., NCSA Website Security Standard):

```bash
export NUCLEI_NCSA_TEMPLATES="/path/to/your/templates/"
```

## Safety Model

- **Passive tools** (Shodan, Subfinder, WhatWeb level 1) — run without confirmation
- **Active scans** (Nmap, Nikto, Nuclei, WhatWeb level 3-4) — require target confirmation
- **SQLMap** — requires legal warning acknowledgment + explicit authorization
- **recon-pipeline** — full authorization with phase-by-phase breakdown

## Output

All output is bilingual (Thai + English) with:
- Severity tables (CRITICAL / HIGH / MEDIUM / LOW / INFO)
- OWASP Top 10 (2021) mapping
- NCSA Website Security Standard mapping (when applicable)
- Actionable next-step recommendations

## Integration

Works alongside other Claude Code security plugins:
- `devsecops-ai-team` — Defensive security scanning (SAST, SCA, Container, IaC)
- `shannon-pentest` — Autonomous penetration testing
- `cybersecurity-pro` — Security document generation

## License

MIT
