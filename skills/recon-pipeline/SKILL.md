---
name: recon-pipeline
description: "Full multi-phase reconnaissance pipeline orchestrating all tools. Phase 1: Passive recon (shodan, subfinder, whatweb). Phase 2: Discovery (nmap). Phase 3: Assessment (nuclei, nikto, sqlmap conditional). Use when asked for a complete security assessment or full recon."
argument-hint: "<target-domain> [--phases 1-3|all] [--skip-sqlmap]"
user-invocable: true
allowed-tools: ["Bash", "Read", "Glob", "Grep", "Agent", "Write"]
---

# Recon Pipeline — Full Multi-Phase Reconnaissance

Orchestrate a complete security reconnaissance workflow across all available tools.

**Decision Loop**: In-the-Loop (full pipeline requires explicit authorization)

## Safety — CRITICAL Authorization Required

Before starting the pipeline:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔍 Recon Pipeline — Full Security Assessment
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

เป้าหมาย (Target): <target-domain>
เฟส (Phases): <1-3 or all>

เครื่องมือที่จะใช้ (Tools to be used):
  Phase 1 (Passive):  Shodan, Subfinder, WhatWeb (level 1)
  Phase 2 (Discovery): Nmap (standard mode)
  Phase 3 (Assessment): Nuclei (ncsa+high), Nikto, SQLMap (detect only, if forms found)

⚠️ Phase 2-3 จะส่ง traffic ไปยังเป้าหมาย (will send traffic to target)
⚠️ ต้องได้รับอนุญาตจากเจ้าของเป้าหมาย (authorization from target owner required)

ยืนยันดำเนินการ? (Confirm execution?) [y/N]
```

Do NOT proceed without explicit user confirmation.

## Arguments

- `<target-domain>` — Primary domain to assess (REQUIRED)
- `--phases` — Which phases to run (default: `all`)
- `--skip-sqlmap` — Skip SQL injection testing

## Pipeline Architecture

```
Phase 1: Passive Recon (no traffic to target)
├── Shodan API lookup (host info, known vulns)
├── Subfinder (subdomain enumeration)
└── WhatWeb level 1 (technology detection)
         │
         ▼ (discovered subdomains + IPs)
Phase 2: Discovery (active scanning)
├── httpx (live host verification)
└── Nmap standard scan (ports + services)
         │
         ▼ (live hosts + open ports + services)
Phase 3: Assessment (vulnerability scanning)
├── Nuclei (NCSA templates + critical/high)
├── Nikto (web server vulnerabilities)
└── SQLMap detect (if web forms found, optional)
         │
         ▼
Finding Analyst Agent
├── Deduplicate across tools
├── Map to OWASP / NCSA categories
├── Assign severity ratings
└── Generate combined report
```

## Execution Steps

### Phase 1: Passive Recon

Use the `recon-orchestrator` agent to coordinate:

```
Launch Agent: recon-orchestrator

Task: Execute Phase 1 passive reconnaissance against <target-domain>

1. Run Shodan lookup:
   shodan host <resolved-ip> > /tmp/recon/phase1-shodan.txt 2>&1
   shodan domain <domain> >> /tmp/recon/phase1-shodan.txt 2>&1

2. Run Subfinder:
   subfinder -d <domain> -o /tmp/recon/phase1-subdomains.txt -json -oJ /tmp/recon/phase1-subfinder.json 2>&1

3. Run WhatWeb on main domain:
   whatweb -a 1 --log-json=/tmp/recon/phase1-whatweb.json "https://<domain>" 2>&1

Collect all results and prepare Phase 2 target list.
```

### Phase 2: Discovery

```
1. Verify live hosts:
   cat /tmp/recon/phase1-subdomains.txt | httpx -silent -o /tmp/recon/phase2-live.txt

2. Run Nmap on live hosts (top 20 or fewer):
   sudo nmap -sV -T3 -iL /tmp/recon/phase2-live.txt -oN /tmp/recon/phase2-nmap.txt -oX /tmp/recon/phase2-nmap.xml 2>&1
   # Limit to first 20 subdomains to avoid excessive scanning
```

### Phase 3: Assessment

```
1. Run Nuclei with NCSA templates + critical/high:
   nuclei -l /tmp/recon/phase2-live.txt -t "${NUCLEI_NCSA_TEMPLATES:-./scanner_configs/ncsa/}" -s critical,high -jsonl -o /tmp/recon/phase3-nuclei.jsonl 2>&1

2. Run Nikto on web ports (top 5 targets):
   for target in $(head -5 /tmp/recon/phase2-live.txt); do
     nikto -h "$target" -Tuning 12345789 -Format json -output "/tmp/recon/phase3-nikto-$(echo $target | tr '/:' '_').json" 2>&1
   done

3. SQLMap (if --skip-sqlmap not set AND forms/params found):
   # Only run if Nuclei or Nikto found form-based endpoints
   # sqlmap -u "<url-with-params>" --batch --smart --risk 1 --level 1
```

### Analysis Phase

Use the `finding-analyst` agent:

```
Launch Agent: finding-analyst

Task: Analyze combined results from all phases.

Input files:
- /tmp/recon/phase1-shodan.txt
- /tmp/recon/phase1-subfinder.json
- /tmp/recon/phase1-whatweb.json
- /tmp/recon/phase2-nmap.txt
- /tmp/recon/phase3-nuclei.jsonl
- /tmp/recon/phase3-nikto-*.json

Produce:
1. Deduplicated finding list
2. OWASP Top 10 mapping
3. NCSA Standard mapping
4. Severity-ranked summary
5. Combined bilingual report
```

## Output Format

````markdown
## รายงานการสำรวจแบบครบวงจร (Full Recon Pipeline Report)

### ข้อมูลเป้าหมาย (Target Summary)
- **โดเมน (Domain)**: `<domain>`
- **ซับโดเมน (Subdomains found)**: X
- **โฮสต์ที่ active (Live hosts)**: Y
- **พอร์ตที่เปิด (Open ports)**: Z
- **เวลาทั้งหมด (Total time)**: MM:SS

### Phase 1: Passive Recon Results
*(Shodan + Subfinder + WhatWeb summary)*

### Phase 2: Discovery Results
*(Nmap port/service summary)*

### Phase 3: Assessment Results
*(Nuclei + Nikto + SQLMap findings)*

### ผลการตรวจพบรวม (Combined Findings)

| # | Severity | Tool | Finding | Target | OWASP | NCSA |
|---|----------|------|---------|--------|-------|------|
| 1 | CRITICAL | nuclei | RCE in Apache | www.example.ac.th | A06 | 4.1 |
| 2 | HIGH | nikto | Directory listing | portal.example.ac.th | A01 | 1.2 |
| 3 | MEDIUM | nmap | Outdated SSH | 10.1.1.1 | A06 | 3.1 |

### สรุปความเสี่ยง (Risk Summary)
- **CRITICAL**: X findings
- **HIGH**: Y findings
- **MEDIUM**: Z findings
- **LOW**: W findings

### NCSA Standard Compliance Gap

| NCSA Item | Status | Findings |
|-----------|--------|----------|
| 1.1 HTTP Security Headers | FAIL | Missing CSP, HSTS |
| 2.1 Transport Security | PASS | TLS 1.3 enabled |
| 3.1 Authentication | WARN | Default creds found |

### คำแนะนำ (Recommendations)
1. Priority fixes for CRITICAL/HIGH findings
2. Remediation timeline by severity
3. Re-scan schedule

### เครื่องมือที่ใช้ (Tools Used)
| Tool | Version | Phase | Duration |
|------|---------|-------|----------|
| Shodan | 1.31.0 | 1 | 5s |
| Subfinder | 2.12.0 | 1 | 30s |
| WhatWeb | 0.5.5 | 1 | 10s |
| Nmap | 7.94 | 2 | 2m |
| Nuclei | 3.7.0 | 3 | 5m |
| Nikto | 2.1.5 | 3 | 3m |
````

## Error Handling

- If any tool fails, continue with remaining tools and note the failure
- Create `/tmp/recon/` directory at start: `mkdir -p /tmp/recon`
- Log all commands: `echo "<cmd>" >> /tmp/recon/pipeline.log`
- If target unreachable at Phase 2, stop and report Phase 1 results only
