---
name: nuclei-scan
description: "Template-based vulnerability scanning using Nuclei. Leverages existing NCSA templates and community templates. Modes: ncsa (custom university templates), full (all templates), severity filter. Use when asked to scan for vulnerabilities using templates."
argument-hint: "[<target>] [--mode ncsa|full|critical|high] [--templates <path>]"
user-invocable: true
allowed-tools: ["Bash", "Read", "Glob", "Grep"]
---

# Nuclei Scan — Template-Based Vulnerability Assessment

Run template-based vulnerability scanning using Nuclei against an authorized target.

**Decision Loop**: In-the-Loop (target approval required before scanning)

## Safety — MUST Confirm Before Scanning

Before executing ANY scan:

1. Display the target and template set to the user
2. Ask for explicit confirmation: "ยืนยันการสแกนเป้าหมาย (Confirm scan target): `<target>`?"
3. Do NOT proceed without user approval

## Arguments

Parse the user's input for:
- `<target>` — URL or IP (REQUIRED)
- `--mode` — Template selection mode (default: `ncsa`)
- `--templates` — Custom template path override

## Scan Modes

| Mode | Templates | Description |
|------|-----------|-------------|
| `ncsa` | `scanner_configs/ncsa/*.yaml` | NCSA Website Security Standard v1.0 templates (6 custom) |
| `full` | All community templates | Full Nuclei template library |
| `critical` | `-s critical` | Critical severity only |
| `high` | `-s critical,high` | Critical + High severity |

## NCSA Templates

If you have custom NCSA templates, set the `NUCLEI_NCSA_TEMPLATES` environment variable:
```bash
export NUCLEI_NCSA_TEMPLATES="/path/to/your/ncsa-templates/"
```

Check for existing NCSA templates:
```bash
ls -la ${NUCLEI_NCSA_TEMPLATES:-./scanner_configs/ncsa/}*.yaml 2>/dev/null || echo "No NCSA templates found — will use community templates"
```

## Execution

After user confirmation, run:

```bash
NCSA_TEMPLATES="${NUCLEI_NCSA_TEMPLATES:-./scanner_configs/ncsa/}"

case "<mode>" in
  ncsa)
    nuclei -u "<target>" -t "${NCSA_TEMPLATES}" -jsonl -o /tmp/nuclei-output.jsonl 2>&1 | tee /tmp/nuclei-console.txt
    ;;
  full)
    nuclei -u "<target>" -jsonl -o /tmp/nuclei-output.jsonl 2>&1 | tee /tmp/nuclei-console.txt
    ;;
  critical)
    nuclei -u "<target>" -s critical -jsonl -o /tmp/nuclei-output.jsonl 2>&1 | tee /tmp/nuclei-console.txt
    ;;
  high)
    nuclei -u "<target>" -s critical,high -jsonl -o /tmp/nuclei-output.jsonl 2>&1 | tee /tmp/nuclei-console.txt
    ;;
esac
```

For multiple targets from subfinder/nmap output:
```bash
nuclei -l /tmp/targets.txt -t "${NCSA_TEMPLATES}" -jsonl -o /tmp/nuclei-output.jsonl 2>&1
```

## Output Format

Parse the JSON lines output and present:

````markdown
## ผลการสแกน Nuclei (Nuclei Scan Results)

### ข้อมูลเป้าหมาย (Target Info)
- **เป้าหมาย (Target)**: `<target>`
- **โหมด (Mode)**: ncsa (NCSA Standard templates)
- **เทมเพลต (Templates)**: 6 NCSA + community
- **เวลา (Time)**: <timestamp>

### ผลการตรวจพบ (Findings)

#### CRITICAL

| Template | Matched URL | Severity | Tags |
|----------|-------------|----------|------|
| CVE-2024-XXXXX | https://target/path | critical | cve,rce |

**Details:**
- **Template**: CVE-2024-XXXXX
- **Name**: Remote Code Execution in Apache
- **Matched**: `https://target/vulnerable-path`
- **CWE**: CWE-94
- **CVSS**: 9.8
- **Reference**: https://nvd.nist.gov/vuln/detail/CVE-2024-XXXXX

#### HIGH

| Template | Matched URL | Severity | Tags |
|----------|-------------|----------|------|
| ssl-weak-cipher | https://target:443 | high | ssl,tls |

### NCSA Standard Mapping

| Finding | NCSA Item | Category |
|---------|-----------|----------|
| Missing security headers | Item 1.1 | HTTP Security |
| Weak SSL configuration | Item 2.1 | Transport Security |
| Default credentials | Item 3.1 | Authentication |

### สรุป (Summary)
- เทมเพลตที่ทดสอบ (Templates tested): X
- ผลการตรวจพบ (Findings): Y total
- CRITICAL: a, HIGH: b, MEDIUM: c, LOW: d, INFO: e

### คำแนะนำถัดไป (Next Steps)
1. Fix CRITICAL/HIGH findings immediately
2. Run `/nikto-scan <target>` for additional web vulnerabilities
3. Run `/compliance-report` to map findings to NCSA Standard
4. Generate remediation report with fix recommendations
````

## Error Handling

- If nuclei not found: "Nuclei is not installed. Install from: https://github.com/projectdiscovery/nuclei"
- If templates not found: "NCSA templates not found at scanner_configs/ncsa/. Falling back to community templates."
- If no findings: "No vulnerabilities found with current template set. Try `--mode full` for broader coverage."
