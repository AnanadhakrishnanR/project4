#!/bin/bash
###############################################
#Author:iamanandhakrishnanr@gmail.com
#Date:12/4/2026
#Version:v1
###############################################
echo " "
#profile of code
#[TO MONITOR USAGE OF CPU,MEMORY AND DISK]
echo " "
###############################################

# ---------- Machine details ----------
echo "=============================================="
echo "           SYSTEM MONITORING REPORT"
echo "=============================================="
echo "Machine : $(hostname)"
echo "Date    : $(date)"

# ---------- Uptime and load ----------
echo ""
echo "----------- UPTIME AND LOAD -----------"
uptime

# ---------- Services ----------
# Shows running services. If systemd is not available, shows processes instead.
echo ""
echo "----------- RUNNING SERVICES -----------"
systemctl list-units --type=service --state=running --no-pager 2>/dev/null || ps aux

# ---------- CPU ----------
echo ""
echo "----------- CPU USAGE -----------"
echo "CPU cores: $(nproc)"
top -bn1 | grep "Cpu(s)"

# ---------- Memory ----------
echo ""
echo "----------- MEMORY USAGE -----------"
free -h

# ---------- Disk ----------
echo ""
echo "----------- DISK USAGE -----------"
df -h /

echo ""
echo "=============================================="
echo "           MONITORING COMPLETE"
echo "=============================================="
