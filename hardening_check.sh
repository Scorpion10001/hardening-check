#!/usr/bin/env bash
# Quick read-only Linux security baseline check.
set -euo pipefail

pass=0 warn=0 skip=0
ok()   { echo "PASS  $1"; pass=$((pass+1)); }
bad()  { echo "WARN  $1"; warn=$((warn+1)); }
na()   { echo "SKIP  $1"; skip=$((skip+1)); }

extra=$(awk -F: '$3==0 && $1!="root" {print $1}' /etc/passwd)
if [[ -z $extra ]]; then ok "Only root has UID 0"; else bad "Extra UID 0 accounts: $extra"; fi

if [[ -r /etc/shadow ]]; then
  empty=$(awk -F: '$2=="" {print $1}' /etc/shadow)
  if [[ -z $empty ]]; then ok "No empty passwords"; else bad "Empty passwords: $empty"; fi
else na "Empty password check (run with sudo)"; fi

if command -v sshd >/dev/null && cfg=$(sshd -T 2>/dev/null); then
  if grep -qx "permitrootlogin no" <<< "$cfg"; then ok "SSH root login disabled"; else bad "SSH root login allowed"; fi
  if grep -qx "passwordauthentication no" <<< "$cfg"; then ok "SSH password login disabled"; else bad "SSH password login enabled"; fi
else na "SSH settings (sshd missing, or run with sudo)"; fi

if (( EUID != 0 )); then na "Firewall (run with sudo)"
elif command -v ufw >/dev/null && grep -q "Status: active" <<< "$(ufw status)"; then ok "ufw is active"
elif command -v firewall-cmd >/dev/null && firewall-cmd --state >/dev/null 2>&1; then ok "firewalld is running"
else bad "No active ufw or firewalld found (check nftables manually)"; fi

perm=$(stat -c %a /etc/passwd)
if (( (8#$perm & 8#022) == 0 )); then ok "/etc/passwd permissions ($perm)"; else bad "/etc/passwd is writable by others ($perm)"; fi

echo; echo "Passed: $pass  Warnings: $warn  Skipped: $skip"
