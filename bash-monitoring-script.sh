#!/bin/bash
# =============================================================================
# System Health Monitor
# Author: Hubaib
# Description: Monitors CPU, memory, disk, and critical services.
#              Sends alerts when thresholds are exceeded.
# Usage: ./bash-monitoring-script.sh
#        ./bash-monitoring-script.sh --email admin@example.com
# =============================================================================

# ── Configuration ─────────────────────────────────────────────────────────────
CPU_THRESHOLD=80       # Alert if CPU usage exceeds this %
MEM_THRESHOLD=85       # Alert if memory usage exceeds this %
DISK_THRESHOLD=90      # Alert if disk usage exceeds this %
LOG_FILE="/var/log/system-health.log"
ALERT_EMAIL="${2:-}"   # Optional: pass email with --email flag
SERVICES=("sshd" "httpd" "firewalld")   # Services to monitor

# ── Colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Helper Functions ──────────────────────────────────────────────────────────
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

print_header() {
    echo -e "${BOLD}${CYAN}"
    echo "╔══════════════════════════════════════════════╗"
    echo "║         🐧 Linux System Health Monitor        ║"
    echo "║         $(date '+%Y-%m-%d %H:%M:%S')          ║"
    echo "╚══════════════════════════════════════════════╝"
    echo -e "${RESET}"
}

status_ok()   { echo -e "  ${GREEN}[OK]${RESET}    $1"; }
status_warn() { echo -e "  ${YELLOW}[WARN]${RESET}  $1"; log "WARNING: $1"; }
status_crit() { echo -e "  ${RED}[CRIT]${RESET}  $1"; log "CRITICAL: $1"; }

# ── CPU Usage ─────────────────────────────────────────────────────────────────
check_cpu() {
    echo -e "\n${BOLD}── CPU Usage ──────────────────────────────────${RESET}"

    # Get CPU idle % and calculate usage
    CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | tr -d '%')
    CPU_USAGE=$(echo "100 - $CPU_IDLE" | bc 2>/dev/null || echo "N/A")

    # Load averages
    LOAD=$(uptime | awk -F'load average:' '{print $2}' | xargs)

    echo "  CPU Usage : ${BOLD}${CPU_USAGE}%${RESET}"
    echo "  Load Avg  : $LOAD"

    if (( $(echo "$CPU_USAGE > $CPU_THRESHOLD" | bc -l 2>/dev/null) )); then
        status_crit "CPU usage ${CPU_USAGE}% exceeds threshold of ${CPU_THRESHOLD}%"
    else
        status_ok "CPU usage is within normal range (${CPU_USAGE}%)"
    fi
}

# ── Memory Usage ──────────────────────────────────────────────────────────────
check_memory() {
    echo -e "\n${BOLD}── Memory Usage ────────────────────────────────${RESET}"

    TOTAL=$(free -m | awk '/^Mem:/ {print $2}')
    USED=$(free -m  | awk '/^Mem:/ {print $3}')
    FREE=$(free -m  | awk '/^Mem:/ {print $4}')
    MEM_USAGE=$(awk "BEGIN {printf \"%.1f\", ($USED/$TOTAL)*100}")

    echo "  Total     : ${TOTAL} MB"
    echo "  Used      : ${USED} MB  (${MEM_USAGE}%)"
    echo "  Free      : ${FREE} MB"

    if (( $(echo "$MEM_USAGE > $MEM_THRESHOLD" | bc -l) )); then
        status_crit "Memory usage ${MEM_USAGE}% exceeds threshold of ${MEM_THRESHOLD}%"
    else
        status_ok "Memory usage is within normal range (${MEM_USAGE}%)"
    fi
}

# ── Disk Usage ────────────────────────────────────────────────────────────────
check_disk() {
    echo -e "\n${BOLD}── Disk Usage ──────────────────────────────────${RESET}"

    # Check all mounted filesystems
    while IFS= read -r line; do
        USAGE=$(echo "$line" | awk '{print $5}' | tr -d '%')
        MOUNT=$(echo "$line"  | awk '{print $6}')
        SIZE=$(echo "$line"   | awk '{print $2}')
        USED=$(echo "$line"   | awk '{print $3}')

        echo "  Mount: ${BOLD}$MOUNT${RESET} | Size: $SIZE | Used: $USED | Usage: ${USAGE}%"

        if (( USAGE > DISK_THRESHOLD )); then
            status_crit "Disk at $MOUNT is ${USAGE}% full — exceeds ${DISK_THRESHOLD}% threshold"
        elif (( USAGE > 75 )); then
            status_warn "Disk at $MOUNT is ${USAGE}% full — approaching threshold"
        else
            status_ok "Disk at $MOUNT is healthy (${USAGE}%)"
        fi
    done < <(df -h --output=source,size,used,avail,pcent,target | grep -v tmpfs | tail -n +2)
}

# ── Service Status ────────────────────────────────────────────────────────────
check_services() {
    echo -e "\n${BOLD}── Service Status ──────────────────────────────${RESET}"

    for SERVICE in "${SERVICES[@]}"; do
        if systemctl is-active --quiet "$SERVICE" 2>/dev/null; then
            status_ok "$SERVICE is running"
        else
            status_crit "$SERVICE is NOT running!"
            # Attempt to restart
            log "Attempting to restart $SERVICE..."
            systemctl restart "$SERVICE" 2>/dev/null && \
                log "$SERVICE restarted successfully" || \
                log "Failed to restart $SERVICE"
        fi
    done
}

# ── Top Processes ─────────────────────────────────────────────────────────────
check_top_processes() {
    echo -e "\n${BOLD}── Top 5 Processes by CPU ──────────────────────${RESET}"
    ps aux --sort=-%cpu | awk 'NR==1 || NR<=6 {printf "  %-10s %-6s %-6s %s\n", $1, $2, $3, $11}' | head -6

    echo -e "\n${BOLD}── Top 5 Processes by Memory ───────────────────${RESET}"
    ps aux --sort=-%mem | awk 'NR==1 || NR<=6 {printf "  %-10s %-6s %-6s %s\n", $1, $2, $4, $11}' | head -6
}

# ── Network ───────────────────────────────────────────────────────────────────
check_network() {
    echo -e "\n${BOLD}── Network Info ────────────────────────────────${RESET}"
    ip -4 addr show | grep inet | awk '{print "  Interface: " $NF "  |  IP: " $2}'

    # Check internet connectivity
    if ping -c 1 -W 2 8.8.8.8 &>/dev/null; then
        status_ok "Internet connectivity: reachable"
    else
        status_warn "Internet connectivity: unreachable"
    fi
}

# ── Summary ───────────────────────────────────────────────────────────────────
print_summary() {
    echo -e "\n${BOLD}${CYAN}── Summary ─────────────────────────────────────${RESET}"
    echo "  Hostname   : $(hostname)"
    echo "  Uptime     : $(uptime -p)"
    echo "  Kernel     : $(uname -r)"
    echo "  Log file   : $LOG_FILE"
    echo -e "  Timestamp  : $(date)\n"
}

# ── Email Alert (optional) ────────────────────────────────────────────────────
send_alert() {
    if [[ -n "$ALERT_EMAIL" ]] && command -v mail &>/dev/null; then
        ALERT_BODY=$(grep -E "WARNING|CRITICAL" "$LOG_FILE" | tail -20)
        if [[ -n "$ALERT_BODY" ]]; then
            echo "$ALERT_BODY" | mail -s "⚠️ System Alert: $(hostname)" "$ALERT_EMAIL"
            log "Alert email sent to $ALERT_EMAIL"
        fi
    fi
}

# ── Main ──────────────────────────────────────────────────────────────────────
main() {
    # Ensure log directory exists
    mkdir -p "$(dirname "$LOG_FILE")"

    print_header
    log "=== Health check started ==="

    check_cpu
    check_memory
    check_disk
    check_services
    check_top_processes
    check_network
    print_summary
    send_alert

    log "=== Health check completed ==="
}

main "$@"
