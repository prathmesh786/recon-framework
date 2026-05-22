#!/bin/bash

# ==================================
#        Recon Automation Tool
# ==================================

# ---------- COLORS ----------
RED="\033[1;31m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
BLUE="\033[1;34m"
RESET="\033[0m"

# ---------- BANNER ----------
echo -e "${BLUE}"
echo "=========================================="
echo "        Recon Automation Tool"
echo "=========================================="
echo -e "${RESET}"

# ---------- ARGUMENT VALIDATION ----------
if [ -z "$1" ]; then
    echo -e "${RED}[!] Usage: $0 domain.com${RESET}"
    exit 1
fi

target=$1

# ---------- CLEAN TARGET ----------
clean_target=$(echo "$target" | sed 's|https\?://||' | cut -d "/" -f1)
domain=$(echo "$clean_target" | cut -d ":" -f1)

# ---------- PATHS ----------
base_path="$domain"
subdomain_path="$base_path/subdomains"
screenshot_path="$base_path/screenshots"
scan_path="$base_path/scans"
vuln_path="$base_path/vulnerabilities"
log_path="$base_path/logs"

mkdir -p "$subdomain_path"
mkdir -p "$screenshot_path"
mkdir -p "$scan_path"
mkdir -p "$vuln_path"
mkdir -p "$log_path"

# ---------- LOGGING ----------
logfile="$log_path/recon.log"
exec > >(tee -a "$logfile") 2>&1

echo -e "${GREEN}[+] Starting Recon on: $target${RESET}"

# ==========================================
# TARGET HANDLING
# ==========================================

if [[ "$domain" == "localhost" ]] || \
[[ "$domain" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then

    echo -e "${YELLOW}[+] Local target detected. Skipping subdomain enumeration.${RESET}"

    echo "http://localhost:3000" > "$subdomain_path/alive.txt"
    echo "http://localhost" >> "$subdomain_path/alive.txt"
    echo "http://localhost:81" >> "$subdomain_path/alive.txt"

else

    # ==========================================
    # SUBDOMAIN ENUMERATION
    # ==========================================

    echo -e "${YELLOW}[+] Running Subfinder...${RESET}"
    subfinder -d "$domain" -silent > "$subdomain_path/subfinder.txt"

    echo -e "${YELLOW}[+] Running Assetfinder...${RESET}"
    assetfinder --subs-only "$domain" > "$subdomain_path/assetfinder.txt"

    echo -e "${YELLOW}[+] Combining results...${RESET}"

    cat "$subdomain_path/"*.txt | \
    sort -u > "$subdomain_path/found.txt"

    echo -e "${GREEN}[+] Total subdomains found: $(wc -l < "$subdomain_path/found.txt")${RESET}"

    # ==========================================
    # PROBING LIVE HOSTS
    # ==========================================

    echo -e "${YELLOW}[+] Probing alive subdomains with HTTPX...${RESET}"

    ~/go/bin/httpx \
    -silent \
    -threads 100 \
    -title \
    -tech-detect \
    -status-code \
    -l "$subdomain_path/found.txt" | \
    tee "$subdomain_path/alive.txt"

fi

# ---------- CHECK ALIVE HOSTS ----------
if [ ! -s "$subdomain_path/alive.txt" ]; then
    echo -e "${RED}[!] No alive hosts found. Exiting.${RESET}"
    exit 1
fi

echo -e "${GREEN}[+] Alive hosts: $(wc -l < "$subdomain_path/alive.txt")${RESET}"

# ==========================================
# SCREENSHOTS
# ==========================================

echo -e "${YELLOW}[+] Taking screenshots with GoWitness...${RESET}"

gowitness scan file \
-f "$subdomain_path/alive.txt" \
--write-db \
--screenshot-path "$screenshot_path"

# ==========================================
# WHATWEB FINGERPRINTING
# ==========================================

echo -e "${YELLOW}[+] Running WhatWeb...${RESET}"

cat "$subdomain_path/alive.txt" | \
xargs -I {} -P 20 whatweb {} \
> "$scan_path/whatweb.txt"

# ==========================================
# NMAP SCAN
# ==========================================

echo -e "${YELLOW}[+] Running Nmap scans...${RESET}"

cat "$subdomain_path/alive.txt" | \
sed 's|https\?://||' | \
cut -d " " -f1 | \
cut -d ":" -f1 | \
sort -u > "$scan_path/hosts.txt"

nmap -iL "$scan_path/hosts.txt" \
-T4 \
-p- \
-oN "$scan_path/nmap.txt"

# ==========================================
# NUCLEI SCAN
# ==========================================

echo -e "${YELLOW}[+] Running Nuclei vulnerability scan...${RESET}"

nuclei \
-l "$subdomain_path/alive.txt" \
-severity low,medium,high,critical \
-o "$vuln_path/nuclei.txt"

# ==========================================
# NIKTO SCAN
# ==========================================

echo -e "${YELLOW}[+] Running Nikto scans...${RESET}"

cat "$subdomain_path/alive.txt" | \
cut -d " " -f1 | \
xargs -I {} -P 10 nikto -h {} \
> "$vuln_path/nikto.txt"

# ==========================================
# SUMMARY
# ==========================================

echo -e "${BLUE}"
echo "=========================================="
echo "             Recon Complete"
echo "=========================================="
echo -e "${RESET}"

echo -e "${GREEN}[+] Results saved in:${RESET} $base_path"
echo -e "${GREEN}[+] Subdomains:${RESET} $subdomain_path"
echo -e "${GREEN}[+] Screenshots:${RESET} $screenshot_path"
echo -e "${GREEN}[+] Scans:${RESET} $scan_path"
echo -e "${GREEN}[+] Vulnerabilities:${RESET} $vuln_path"
echo -e "${GREEN}[+] Logs:${RESET} $logfile"
