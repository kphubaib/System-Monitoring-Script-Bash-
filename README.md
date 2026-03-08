# 📊 System Monitoring Script

A production-style Bash script that monitors Linux system health
in real time — checking CPU, memory, disk, services, and network
with threshold-based alerts and full logging.

---

## 📌 Why This Matters

Manual monitoring doesn't scale. This script automates health
checks across all critical system resources — demonstrating
the automation mindset expected in sysadmin and DevOps roles.

---

## 🎯 What This Script Does

- ✅ Monitors CPU usage with configurable alert threshold
- ✅ Monitors RAM / memory usage in MB and percentage
- ✅ Checks disk usage across all mounted filesystems
- ✅ Verifies critical services are running (sshd, httpd, firewalld)
- ✅ Auto-restarts failed services and logs the event
- ✅ Displays Top 5 processes by CPU and memory
- ✅ Checks network interfaces and internet connectivity
- ✅ Color-coded terminal output (OK / WARN / CRIT)
- ✅ Timestamped log file for all warnings and critical alerts
- ✅ Optional email alert support

---

## 🛠️ Tools & Concepts Used

| Tool / Command | Purpose |
|---|---|
| `top` | CPU usage monitoring |
| `free` | Memory usage stats |
| `df` | Disk space per filesystem |
| `ps aux` | Top processes by CPU and memory |
| `systemctl` | Service status and auto-restart |
| `ip addr` | Network interface information |
| `ping` | Internet connectivity check |
| `tee` + log file | Terminal output + persistent logging |
| Bash functions | Modular, clean script structure |

---

## 💻 Environment

- **OS:** Rocky Linux 9 / RHEL 9
- **Shell:** Bash
- **Log File:** `/var/log/system-health.log`

---

## 🚀 How to Run
```bash
# Give execute permission
chmod +x bash-monitoring-script.sh

# Run the script
./bash-monitoring-script.sh

# Run with email alerts
./bash-monitoring-script.sh --email admin@example.com
```

---

## ⚙️ Configure Thresholds

Edit the top section of the script:
```bash
CPU_THRESHOLD=80    # Alert if CPU exceeds 80%
MEM_THRESHOLD=85    # Alert if memory exceeds 85%
DISK_THRESHOLD=90   # Alert if disk exceeds 90%

SERVICES=("sshd" "httpd" "firewalld")  # Services to monitor
```

---

## 📋 Sample Output
```
╔══════════════════════════════════════════════╗
║         🐧 Linux System Health Monitor        ║
║         2025-01-15 10:30:00                   ║
╚══════════════════════════════════════════════╝

── CPU Usage ──────────────────────────────────
  CPU Usage : 23%
  Load Avg  : 0.12, 0.10, 0.08
  [OK]    CPU usage is within normal range (23%)

── Memory Usage ────────────────────────────────
  Total     : 2048 MB
  Used      : 1024 MB  (50.0%)
  Free      : 512 MB
  [OK]    Memory usage is within normal range (50.0%)

── Disk Usage ──────────────────────────────────
  Mount: /  | Size: 50G | Used: 12G | Usage: 24%
  [OK]    Disk at / is healthy (24%)

── Service Status ──────────────────────────────
  [OK]    sshd is running
  [OK]    httpd is running
  [CRIT]  firewalld is NOT running!

── Summary ─────────────────────────────────────
  Hostname   : sysadmin-lab
  Uptime     : up 2 days, 4 hours
  Kernel     : 5.14.0-362.el9.x86_64
  Log file   : /var/log/system-health.log
```

---

## 📁 Log File Format
```
[2025-01-15 10:30:01] === Health check started ===
[2025-01-15 10:30:02] WARNING: Disk at /data is 78% full
[2025-01-15 10:30:03] CRITICAL: firewalld is NOT running!
[2025-01-15 10:30:03] Attempting to restart firewalld...
[2025-01-15 10:30:04] firewalld restarted successfully
[2025-01-15 10:30:05] === Health check completed ===
```

---

## ⏰ Run Automatically with Cron
```bash
# Open crontab
crontab -e

# Run every 30 minutes
*/30 * * * * /path/to/bash-monitoring-script.sh >> /var/log/system-health.log 2>&1

# Run every hour
0 * * * * /path/to/bash-monitoring-script.sh >> /var/log/system-health.log 2>&1
```

---

## 📋 Skills Demonstrated

- Bash scripting and automation
- System resource monitoring (CPU, memory, disk)
- Service health checking and auto-recovery
- Threshold-based alerting logic
- Network connectivity verification
- Log file management and audit trails
- DevOps monitoring mindset

---

## 👤 Author

**Hubaib** — Desktop Engineer | Linux Enthusiast
🔗 [GitHub Profile](https://github.com/kphubaib)
