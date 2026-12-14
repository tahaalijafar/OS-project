#!/usr/bin/env bash
# Linux System Monitoring Dashboard

CPU_THRESHOLD=80
RAM_THRESHOLD=80
DISK_THRESHOLD=80

pause() {
    echo
    read -r -p "Press Enter to return to the menu..." _
}

get_cpu_usage() {
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    idle1=$((idle + iowait))
    total1=$((user + nice + system + idle + iowait + irq + softirq + steal))
    sleep 1
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    idle2=$((idle + iowait))
    total2=$((user + nice + system + idle + iowait + irq + softirq + steal))
    total_diff=$((total2 - total1))
    idle_diff=$((idle2 - idle1))
    if (( total_diff > 0 )); then
        echo $((100 * (total_diff - idle_diff) / total_diff))
    else
        echo 0
    fi
}

show_cpu() {
    cpu_usage=$(get_cpu_usage)
    echo "CPU Usage: ${cpu_usage}%"
    if (( cpu_usage >= CPU_THRESHOLD )); then
        echo "WARNING: CPU usage is high (threshold: ${CPU_THRESHOLD}%)."
    else
        echo "CPU usage is within the normal range."
    fi
}

show_memory() {
    read -r total used available < <(free -m | awk '/^Mem:/ {print $2, $3, $7}')
    if (( total > 0 )); then ram_usage=$((used * 100 / total)); else ram_usage=0; fi
    echo "Total RAM:     ${total} MB"
    echo "Used RAM:      ${used} MB"
    echo "Available RAM: ${available} MB"
    echo "RAM Usage:     ${ram_usage}%"
    if (( ram_usage >= RAM_THRESHOLD )); then
        echo "WARNING: RAM usage is high (threshold: ${RAM_THRESHOLD}%)."
    else
        echo "RAM usage is within the normal range."
    fi
}

show_disk() {
    echo "Disk Usage:"
    df -h --output=source,size,used,avail,pcent,target -x tmpfs -x devtmpfs | head -n 12
    root_usage=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
    if [[ "$root_usage" =~ ^[0-9]+$ ]] && (( root_usage >= DISK_THRESHOLD )); then
        echo "WARNING: Root disk usage is high (${root_usage}%; threshold: ${DISK_THRESHOLD}%)."
    else
        echo "Root disk usage is within the normal range (${root_usage}%)."
    fi
}

show_processes() {
    echo "Top running processes by CPU usage:"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 11
}

show_system_info() {
    echo "Hostname: $(hostname)"
    echo "Uptime:   $(uptime -p 2>/dev/null || uptime)"
    echo "Date:     $(date)"
}

show_dashboard() {
    echo "========== SYSTEM STATUS =========="
    show_system_info
    echo
    show_cpu
    echo
    show_memory
    echo
    show_disk
    echo
    show_processes
    echo "==================================="
}

save_report() {
    report_dir="$HOME/system-monitor-reports"
    mkdir -p "$report_dir"
    report_file="$report_dir/system_report_$(date +%Y%m%d_%H%M%S).txt"
    {
        echo "LINUX SYSTEM MONITORING REPORT"
        echo "Generated: $(date)"
        echo "========================================"
        show_system_info
        echo
        show_cpu
        echo
        show_memory
        echo
        show_disk
        echo
        show_processes
        echo "========================================"
    } > "$report_file"
    echo "Report saved successfully: $report_file"
}

while true; do
    clear
    echo "======================================"
    echo "     LINUX SYSTEM MONITORING DASHBOARD"
    echo "======================================"
    echo "1. Check CPU Usage"
    echo "2. Check Memory Usage"
    echo "3. Check Disk Usage"
    echo "4. Show Running Processes"
    echo "5. Show Hostname and Uptime"
    echo "6. View Complete Dashboard"
    echo "7. Save System Report"
    echo "8. Exit"
    echo "--------------------------------------"
    read -r -p "Enter your choice [1-8]: " choice
    case "$choice" in
        1) clear; show_cpu; pause ;;
        2) clear; show_memory; pause ;;
        3) clear; show_disk; pause ;;
        4) clear; show_processes; pause ;;
        5) clear; show_system_info; pause ;;
        6) clear; show_dashboard; pause ;;
        7) clear; save_report; pause ;;
        8) echo "Exiting dashboard. Goodbye!"; exit 0 ;;
        *) echo "Invalid choice. Please select 1 to 8."; pause ;;
    esac
done
