#!/bin/bash

# ==============================================================================
# Script Name: system_maintenance.sh
# Description: Checks disk usage and cleans up log files older than 7 days.
# Requirements: Logs actions to /home/$USER/script_log.txt, uses conditionals/loops,
#               and displays user-friendly progress messages.
# ==============================================================================

# Define log file path dynamically based on the current user
LOG_FILE="/home/$USER/script_log.txt"

# Ensure the log file directory exists (in case it's run in an atypical environment)
mkdir -p "$(dirname "$LOG_FILE")"

# Target log directory to clean up (Adjust this path if your logs are elsewhere)
LOG_DIR="/var/log"

# Function to log messages with timestamps to both the terminal and the log file
log_action() {
    local MESSAGE="$1"
    local TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
    
    # Print to console for user visibility
    echo -e "$MESSAGE"
    # Append to log file without ANSI colors
    echo "[$TIMESTAMP] $(echo -e "$MESSAGE" | sed 's/\x1b\[[0-9;]*m//g')" >> "$LOG_FILE"
}

# ------------------------------------------------------------------------------
# 1. User Confirmation (Bonus Challenge)
# ------------------------------------------------------------------------------
echo "=================================================="
echo "          SYSTEM MAINTENANCE SCRIPT               "
echo "=================================================="
read -p "Do you want to proceed with system maintenance? (y/n): " CONFIRM

if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
    echo "Maintenance canceled by user."
    exit 0
fi

log_action "\n[INFO] Starting system maintenance tasks..."

# ------------------------------------------------------------------------------
# 2. Check Disk Usage
# ------------------------------------------------------------------------------
log_action "[INFO] Task 1: Checking disk usage..."

# Get the usage percentage of the root filesystem (/)
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')

log_action "[STATUS] Current Root Disk Usage: ${DISK_USAGE}%"

# Conditional check: Warn user if disk usage is critically high (above 85%)
if [ "$DISK_USAGE" -gt 85 ]; then
    log_action "[WARNING] High disk usage detected! Proceeding with log cleanup is highly recommended."
else
    log_action "[INFO] Disk usage is within safe parameters."
fi

# ------------------------------------------------------------------------------
# 3. Clean Up Old Logs (Older than 7 days)
# ------------------------------------------------------------------------------
log_action "[INFO] Task 2: Cleaning up log files older than 7 days in $LOG_DIR..."

# Check if the directory exists and if the script has read/write permissions
if [ ! -d "$LOG_DIR" ]; then
    log_action "[ERROR] Target log directory $LOG_DIR does not exist."
elif [ ! -w "$LOG_DIR" ]; then
    log_action "[WARNING] Missing write permissions for $LOG_DIR. (Try running with sudo if logs don't delete)"
fi

# Find files ending in .log older than 7 days
# Note: Using a loop to process and log each file individually as required
OLD_LOGS=$(find "$LOG_DIR" -type f -name "*.log" -mtime +7 2>/dev/null)

if [ -z "$OLD_LOGS" ]; then
    log_action "[INFO] No log files older than 7 days were found."
else
    log_action "[INFO] Found old log files. Deleting..."
    
    # Loop through each file found
    for file in $OLD_LOGS; do
        # Attempt to delete the file and check if it succeeded
        if rm -f "$file" 2>/dev/null; then
            log_action "[DELETED] $file"
        else
            log_action "[FAILED] Could not delete $file (Permission Denied)"
        fi
    done
fi

log_action "[SUCCESS] System maintenance completed successfully.\n"
