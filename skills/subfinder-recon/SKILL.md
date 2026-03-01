---
name: subfinder-recon
description: "Passive subdomain enumeration using Subfinder. Discovers subdomains from multiple passive sources without sending traffic to the target. Use when asked to enumerate subdomains or find related hosts."
argument-hint: "<domain> [--recursive] [--sources <source-list>]"
user-invocable: true
allowed-tools: ["Bash", "Read", "Glob", "Grep"]
---

# Subfinder Recon — Passive Subdomain Enumeration

Enumerate subdomains passively using Subfinder. No traffic is sent to the target domain.

**Decision Loop**: Out-of-Loop (passive — API queries only)

## Safety

This skill uses **passive sources only** (certificate transparency logs, search engines, DNS datasets).
No packets are sent to the target domain or its subdomains.

## Arguments

Parse the user's input for:
- `<domain>` — Root domain to enumerate (REQUIRED)
- `--recursive` — Enable recursive subdomain enumeration
- `--sources` — Comma-separated source list

## Execution

```bash
# Basic enumeration
subfinder -d <domain> -o /tmp/subfinder-output.txt -json -oJ /tmp/subfinder-output.json 2>&1 | tee /tmp/subfinder-console.txt

# Recursive (deeper enumeration)
subfinder -d <domain> -recursive -o /tmp/subfinder-output.txt -json -oJ /tmp/subfinder-output.json 2>&1

# With specific sources
subfinder -d <domain> -sources <source-list> -o /tmp/subfinder-output.txt 2>&1
```

## Available Sources

Key passive sources: `crtsh`, `hackertarget`, `threatcrowd`, `virustotal`, `certspotter`, `bufferover`, `securitytrails`, `shodan`

## Output Format

Parse the output and present:

````markdown
## ผลการสำรวจ Subfinder (Subfinder Recon Results)

### ข้อมูลเป้าหมาย (Target Info)
- **โดเมน (Domain)**: `<domain>`
- **ประเภท (Type)**: Passive (no traffic to target)
- **แหล่งข้อมูล (Sources)**: crtsh, hackertarget, virustotal, ...
- **เวลา (Time)**: <timestamp>

### ซับโดเมนที่พบ (Discovered Subdomains)

| # | Subdomain | Source |
|---|-----------|--------|
| 1 | www.example.ac.th | crtsh |
| 2 | mail.example.ac.th | hackertarget |
| 3 | vpn.example.ac.th | virustotal |
| 4 | owa.example.ac.th | certspotter |
| 5 | moodle.example.ac.th | crtsh |

### สถิติ (Statistics)
- ซับโดเมนทั้งหมด (Total subdomains): X
- แหล่งข้อมูลที่ใช้ (Sources queried): Y
- ซับโดเมนที่ไม่ซ้ำ (Unique subdomains): Z

### การจัดหมวดหมู่ (Categorization)

| Category | Subdomains | Examples |
|----------|------------|---------|
| Web Applications | 5 | www, portal, moodle |
| Mail Services | 2 | mail, owa |
| Infrastructure | 3 | vpn, dns, ns1 |
| API/Services | 2 | api, sso |

### คำแนะนำถัดไป (Next Steps)
1. Run `/whatweb-scan` on each subdomain for technology detection
2. Run `/nmap-scan` on key subdomains for port discovery
3. Run `/nuclei-scan` with target list for vulnerability scanning
4. Save subdomain list: `/tmp/subfinder-output.txt`
````

## Piping to Other Tools

The output file can feed into other skills:
```bash
# Feed into httpx for live host detection
cat /tmp/subfinder-output.txt | httpx -silent -o /tmp/live-hosts.txt

# Feed into nuclei for mass scanning
nuclei -l /tmp/subfinder-output.txt -s critical,high
```

## Error Handling

- If subfinder not found: "Subfinder is not installed. Install from: https://github.com/projectdiscovery/subfinder"
- If no results: "No subdomains found. The domain may have limited exposure or sources may require API keys."
- If API key needed: "Some sources require API keys. Configure in `~/.config/subfinder/provider-config.yaml`"
