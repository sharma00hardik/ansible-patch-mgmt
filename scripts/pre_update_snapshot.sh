#!/bin/bash

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
SNAPSHOT_FILE="/tmp/patch_reports/pre_snapshot_${HOSTNAME}_${TIMESTAMP}.txt"

mkdir -p /tmp/patch_reports

echo "====================================" >> "$SNAPSHOT_FILE"
echo "PRE-UPDATE SNAPSHOT" >> "$SNAPSHOT_FILE"
echo "Host     : $(hostname)" >> "$SNAPSHOT_FILE"
echo "Date     : $(date)" >> "$SNAPSHOT_FILE"
echo "====================================" >> "$SNAPSHOT_FILE"

echo "" >> "$SNAPSHOT_FILE"
echo "--- Kernel Version ---" >> "$SNAPSHOT_FILE"
uname -r >> "$SNAPSHOT_FILE"

echo "" >> "$SNAPSHOT_FILE"
echo "--- OS Release ---" >> "$SNAPSHOT_FILE"
cat /etc/os-release | grep PRETTY_NAME >> "$SNAPSHOT_FILE"

echo "" >> "$SNAPSHOT_FILE"
echo "--- Uptime ---" >> "$SNAPSHOT_FILE"
uptime >> "$SNAPSHOT_FILE"

echo "" >> "$SNAPSHOT_FILE"
echo "--- Disk Usage ---" >> "$SNAPSHOT_FILE"
df -h / >> "$SNAPSHOT_FILE"

echo "" >> "$SNAPSHOT_FILE"
echo "--- Memory Usage ---" >> "$SNAPSHOT_FILE"
free -h >> "$SNAPSHOT_FILE"

echo "" >> "$SNAPSHOT_FILE"
echo "--- Installed Package Count ---" >> "$SNAPSHOT_FILE"
rpm -qa | wc -l >> "$SNAPSHOT_FILE"

echo "" >> "$SNAPSHOT_FILE"
echo "--- All Installed Packages ---" >> "$SNAPSHOT_FILE"
rpm -qa --queryformat "%{NAME}  %{VERSION}-%{RELEASE}\n" | sort >> "$SNAPSHOT_FILE"

echo "Pre-update snapshot saved: $SNAPSHOT_FILE"
