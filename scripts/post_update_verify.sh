#!/bin/bash

VERIFY_FILE="/tmp/patch_reports/post_verify_${HOSTNAME}_$(date +%Y-%m-%d).txt"

mkdir -p /tmp/patch_reports

echo "====================================" >> "$VERIFY_FILE"
echo "POST-UPDATE VERIFICATION" >> "$VERIFY_FILE"
echo "Host     : $(hostname)" >> "$VERIFY_FILE"
echo "Date     : $(date)" >> "$VERIFY_FILE"
echo "====================================" >> "$VERIFY_FILE"

echo "" >> "$VERIFY_FILE"
echo "--- Current Kernel ---" >> "$VERIFY_FILE"
uname -r >> "$VERIFY_FILE"

echo "" >> "$VERIFY_FILE"
echo "--- Disk Usage After Update ---" >> "$VERIFY_FILE"
df -h / >> "$VERIFY_FILE"

echo "" >> "$VERIFY_FILE"
echo "--- Memory After Update ---" >> "$VERIFY_FILE"
free -h >> "$VERIFY_FILE"

echo "" >> "$VERIFY_FILE"
echo "--- Service Status Check ---" >> "$VERIFY_FILE"

SERVICES=("sshd" "crond" "firewalld")
ALL_OK=true

for SERVICE in "${SERVICES[@]}"; do
    STATUS=$(systemctl is-active "$SERVICE" 2>/dev/null)
    if [ "$STATUS" = "active" ]; then
        echo "  $SERVICE : RUNNING" >> "$VERIFY_FILE"
    else
        echo "  $SERVICE : NOT RUNNING (status=$STATUS)" >> "$VERIFY_FILE"
        ALL_OK=false
    fi
done

echo "" >> "$VERIFY_FILE"
if [ "$ALL_OK" = true ]; then
    echo "RESULT: PASSED - All services are running." >> "$VERIFY_FILE"
    echo "Post-update verification PASSED. Report: $VERIFY_FILE"
    exit 0
else
    echo "RESULT: FAILED - One or more services are not running." >> "$VERIFY_FILE"
    echo "Post-update verification FAILED. Check: $VERIFY_FILE"
    exit 1
fi
