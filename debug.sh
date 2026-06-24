#!/bin/bash

OUT="/tmp/hetzner-abuse-debug-$(date +%F-%H%M%S).log"

exec > >(tee -a "$OUT") 2>&1

echo "================================================="
echo " Hetzner Abuse Investigation Report"
echo " Generated: $(date -u)"
echo " Host: $(hostname -f)"
echo "================================================="

echo -e "\n### SYSTEM"
uname -a
uptime

echo -e "\n### LAST LOGINS"
last -a | head -50

echo -e "\n### CURRENT USERS"
who

echo -e "\n### AUTH LOGS (accepted/failed SSH)"
grep -E "Accepted|Failed|Invalid|session opened" /var/log/auth.log* 2>/dev/null | tail -100

echo -e "\n### LISTENING PORTS"
ss -tulpn

echo -e "\n### ACTIVE CONNECTIONS"
ss -tpan | head -200

echo -e "\n### TOP PROCESSES"
ps aux --sort=-%cpu | head -40

echo -e "\n### PM2"
command -v pm2 >/dev/null && pm2 list

echo -e "\n### DOCKER"
command -v docker >/dev/null && docker ps -a

echo -e "\n### CRON JOBS"
crontab -l 2>/dev/null
for d in /etc/cron*; do
    echo "--- $d ---"
    ls -la "$d" 2>/dev/null
done

echo -e "\n### RECENT FILES (<7 days)"
find / -xdev -type f -mtime -7 2>/dev/null | head -300

echo -e "\n### NODE PROCESSES"
ps aux | grep -E "node|npm|next|pm2" | grep -v grep

echo -e "\n### INSTALLED NODE APPS"
find / -name package.json 2>/dev/null | grep -v node_modules | head -50

echo -e "\n### RECENT SYSTEM JOURNAL"
journalctl -n 300 --no-pager

echo -e "\n### FAILED SERVICES"
systemctl --failed

echo -e "\n### SUSPICIOUS BINARIES IN /tmp"
find /tmp /var/tmp -type f -executable 2>/dev/null

echo -e "\n### WORLD WRITABLE FILES"
find / -xdev -type f -perm -0002 2>/dev/null | head -200

echo -e "\n### CHECK FOR KNOWN MINERS"
ps aux | grep -Ei "xmrig|kinsing|crypto|miner|masscan|zmap|nmap" | grep -v grep

echo -e "\n### NPM DEPENDENCIES (depth=0)"
find / -name package.json -not -path "*/node_modules/*" 2>/dev/null | while read p; do
    DIR=$(dirname "$p")
    echo
    echo "===== $DIR ====="
    (cd "$DIR" && npm ls --depth=0 2>/dev/null | head -100)
done

echo -e "\n================================================="
echo "REPORT SAVED TO: $OUT"
echo "================================================="
