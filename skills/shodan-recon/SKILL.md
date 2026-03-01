---
name: shodan-recon
description: "Passive reconnaissance using Shodan API. Modes: host lookup, search, domain info, DNS, honeypot check. No packets sent to target — API-based only. Use when asked to look up host info, check exposed services, or do passive recon."
argument-hint: "[host <ip>] [search <query>] [domain <domain>] [dns <domain>] [honeyscore <ip>]"
user-invocable: true
allowed-tools: ["Bash", "Read", "Glob", "Grep"]
---

# Shodan Recon — Passive Intelligence Gathering

Query Shodan API for passive reconnaissance data. No packets are sent to the target.

**Decision Loop**: Out-of-Loop (passive — no active scanning)

## Safety

This skill uses **only the Shodan API** — no direct connection to the target is made.
It is safe for passive reconnaissance without target notification.

Verify Shodan API key is configured:
```bash
shodan info 2>&1
```
If not configured: "Shodan API key not set. Run: `shodan init <API_KEY>`"

## Modes

### 1. Host Lookup (`host <ip>`)

```bash
shodan host <ip> 2>&1 | tee /tmp/shodan-host.txt
```

### 2. Search (`search <query>`)

```bash
shodan search --fields ip_str,port,org,hostnames "<query>" --limit 20 2>&1 | tee /tmp/shodan-search.txt
```

### 3. Domain Info (`domain <domain>`)

```bash
shodan domain <domain> 2>&1 | tee /tmp/shodan-domain.txt
```

### 4. DNS Resolve (`dns <domain>`)

```bash
shodan resolve <domain> 2>&1 | tee /tmp/shodan-dns.txt
```

### 5. Honeypot Score (`honeyscore <ip>`)

```bash
shodan honeyscore <ip> 2>&1
```

## Default Behavior

If no mode specified, infer from input:
- IP address → `host` mode
- Domain name → `domain` mode
- Search query → `search` mode

## Output Format

````markdown
## ผลการสำรวจ Shodan (Shodan Recon Results)

### ข้อมูลเป้าหมาย (Target Info)
- **เป้าหมาย (Target)**: `<target>`
- **โหมด (Mode)**: host lookup
- **ประเภท (Type)**: Passive (API-based, no packets sent)

### ข้อมูลโฮสต์ (Host Information)
- **IP**: 203.0.113.10
- **Organization**: Example University
- **Country**: Thailand
- **City**: Bangkok
- **ASN**: AS64496
- **Last Updated**: 2026-02-15

### พอร์ตและบริการที่เปิด (Open Ports & Services)

| Port | Protocol | Service | Product | Version |
|------|----------|---------|---------|---------|
| 22 | tcp | ssh | OpenSSH | 8.9p1 |
| 80 | tcp | http | Apache | 2.4.52 |
| 443 | tcp | https | nginx | 1.18.0 |

### ช่องโหว่ที่ทราบ (Known Vulnerabilities)
*(from Shodan CVE data)*

| CVE | CVSS | Service | Description |
|-----|------|---------|-------------|
| CVE-2023-XXXXX | 7.5 | Apache 2.4.52 | HTTP Request Smuggling |

### SSL/TLS Information
- **Certificate**: Let's Encrypt
- **Expires**: 2026-05-01
- **Protocols**: TLS 1.2, TLS 1.3

### Honeypot Score
- **Score**: 0.1 (Likely real system)

### สรุป (Summary)
- พอร์ตที่เปิด (Open ports): X
- ช่องโหว่ที่ทราบ (Known CVEs): Y
- เทคโนโลยี (Technologies): Apache, nginx, OpenSSH

### คำแนะนำถัดไป (Next Steps)
1. Run `/nmap-scan <ip>` to verify open ports
2. Run `/nuclei-scan <ip>` to test known vulnerabilities
3. Run `/whatweb-scan <domain>` for technology details
4. Run `/subfinder-recon <domain>` for subdomain enumeration
````

## Error Handling

- If API key not set: Guide user to `shodan init <API_KEY>`
- If rate limited: "Shodan API rate limit reached. Wait or upgrade plan."
- If no results: "No data found in Shodan for this target."
