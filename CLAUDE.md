# CLAUDE.md

This file provides guidance to Claude Code when working with this plugin.

## What This Is

A Claude Code **plugin skill pack** (`offensive-recon`) for multi-phase offensive reconnaissance and security assessment. It provides 8 skills and 2 agents for coordinating security scanning tools (nmap, nikto, sqlmap, shodan, nuclei, subfinder, whatweb) against authorized targets.

This is a pure markdown/JSON skill definition repository — no build/lint/test commands.

## Architecture

### Plugin System

```
User prompt → /skill-name invocation
  → SKILL.md loaded → tool executed via Bash
  → Output parsed and formatted
  → Bilingual Thai+English results presented
  → Findings mapped to OWASP/NCSA categories
```

### Three Phases (Recon Pipeline)

1. **Passive Recon** — Shodan API lookup, subdomain enumeration (subfinder), tech fingerprinting (whatweb)
2. **Discovery** — Port/service scanning (nmap) on discovered targets
3. **Assessment** — Vulnerability scanning (nuclei, nikto), SQL injection testing (sqlmap) on web endpoints

### Key Files

| File | Role |
|------|------|
| `.claude-plugin/plugin.json` | Plugin manifest |
| `skills/*/SKILL.md` | 8 skill definitions |
| `agents/*.md` | 2 agent definitions |
| `hooks/hooks.json` | Session context hook |

### Skills

| Skill | Tool | Type |
|-------|------|------|
| `/nmap-scan` | Nmap 7.94 | Active — port/service scanning |
| `/nikto-scan` | Nikto | Active — web server vuln scanning |
| `/sqlmap-scan` | SQLMap 1.8.4 | Active — SQL injection detection |
| `/shodan-recon` | Shodan CLI 1.31.0 | Passive — API-based recon |
| `/nuclei-scan` | Nuclei 3.7.0 | Active — template-based vuln scanning |
| `/subfinder-recon` | Subfinder 2.12.0 | Passive — subdomain enumeration |
| `/whatweb-scan` | WhatWeb 0.5.5 | Passive — technology fingerprinting |
| `/recon-pipeline` | All tools | Orchestrated multi-phase pipeline |

### Agents

| Agent | Role |
|-------|------|
| `recon-orchestrator` | Coordinates tools across 3 phases, passes results between stages |
| `finding-analyst` | Deduplicates findings, maps to OWASP/NCSA, generates summary report |

## Safety Rules

1. **Always confirm target** before any active scanning
2. **Never scan without authorization** — require explicit user approval for each target
3. **Passive tools first** (shodan, subfinder) — no packets sent to target
4. **Rate limit active scans** — respect target infrastructure
5. **Legal warning** for SQLMap — SQL injection testing requires explicit authorization

## Integration

- Works alongside `devsecops-ai-team` (defensive scanning) and `shannon-pentest` (autonomous pentesting)
- Nuclei skill leverages existing NCSA templates from `scanner_configs/ncsa/`
- Findings can feed into devsecops compliance mapping via `/compliance-report`

## Naming Conventions

- Skills: `tool-scan` or `tool-recon` (recon = passive, scan = active)
- Output: Bilingual Thai+English with severity tables
- Findings: Mapped to CWE → OWASP Top 10 → NCSA Standard items
