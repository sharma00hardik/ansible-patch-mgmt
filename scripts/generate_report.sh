#!/bin/bash

REPORT_FILE="${1:-/tmp/patch_reports/compliance_${HOSTNAME}_$(date +%Y-%m-%d).txt}"

mkdir -p /tmp/patch_reports

echo "====================================" > "$REPORT_FILE"
echo "PATCH COMPLIANCE REPORT" >> "$REPORT_FILE"
echo "Host     : $(hostname)" >> "$REPORT_FILE"
echo "Date     : $(date)" >> "$REPORT_FILE"
echo "====================================" >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "--- OS Information ---" >> "$REPORT_FILE"
cat /etc/os-release | grep -E "^NAME|^VERSION=" >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "--- Running Kernel ---" >> "$REPORT_FILE"
uname -r >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "--- Available Kernel Updates ---" >> "$REPORT_FILE"
dnf check-update kernel 2>/dev/null | grep kernel || echo "No kernel updates available" >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "--- Pending Security Updates ---" >> "$REPORT_FILE"
dnf updateinfo list security 2>/dev/null | head -20 || echo "None or dnf updateinfo not available" >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "--- Recently Updated Packages (last 7 days) ---" >> "$REPORT_FILE"
rpm -qa --queryformat "%{INSTALLTIME:date}  %{NAME}  %{VERSION}-%{RELEASE}\n" | \
    grep "$(date +%Y)" | sort -r | head -30 >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "--- All Installed Packages ---" >> "$REPORT_FILE"
rpm -qa --queryformat "%-40{NAME}  %{VERSION}-%{RELEASE}\n" | sort >> "$REPORT_FILE"

echo "====================================" >> "$REPORT_FILE"
echo "END OF REPORT" >> "$REPORT_FILE"
echo "====================================" >> "$REPORT_FILE"

echo "Compliance report saved: $REPORT_FILE"
