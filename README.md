# Linux Hardening Check

Gives a quick report on accounts, SSH, firewall and file permissions.

## Requirements

Linux. sudo for the full report.

## Setup

```bash
chmod +x hardening_check.sh
```

## Usage

```bash
sudo ./hardening_check.sh
```

## How it works

Runs read-only checks and marks each PASS, WARN or SKIP.

## Limitations

A starting point, not a replacement for tools like Lynis or a CIS benchmark audit.

## Responsible use

Run this only on systems and files you own or have permission to check.
