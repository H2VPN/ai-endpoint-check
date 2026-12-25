#!/usr/bin/env bash
# ai-endpoint-check.sh — Diagnostic CLI for DNS sinkholes (0.0.0.0/127.0.0.1),
# IPv6 leaks, TLS handshake, HTTP status, and TTFB to major AI APIs & web apps.
# MIT License — https://github.com/H2VPN/ai-endpoint-check

set -euo pipefail

ENDPOINTS=(
  "gemini.google.com|Google Gemini Web"
  "aistudio.google.com|Google AI Studio"
  "generativelanguage.googleapis.com|Gemini API"
  "claude.ai|Anthropic Claude Web"
  "api.anthropic.com|Anthropic Claude API"
  "chatgpt.com|ChatGPT Web"
  "api.openai.com|OpenAI API"
  "api2.cursor.sh|Cursor IDE API"
  "grok.com|Grok (xAI)"
  "www.perplexity.ai|Perplexity"
)

resolve_ip() {
  local host="$1"
  if command -v dig >/dev/null 2>&1; then
    dig +short A "$host" | grep -E '^[0-9]+\.' | head -n 1 || true
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c "import socket,sys; print(socket.gethostbyname(sys.argv[1]))" "$host" 2>/dev/null || true
  else
    nslookup "$host" 2>/dev/null | awk '/^Address: /{print $2}' | grep -E '^[0-9]+\.' | head -n 1 || true
  fi
}

echo "=== AI Endpoint & DNS Diagnostic ==="
printf "Public IPv4: %s\n" "$(curl -4 -fsS --max-time 5 https://api.ipify.org 2>/dev/null || echo 'unavailable')"
printf "Public IPv6: %s\n" "$(curl -6 -fsS --max-time 4 https://api64.ipify.org 2>/dev/null || echo 'none/disabled')"
echo ""
printf "%-34s %-16s %-8s %-10s %s\n" "HOST" "DNS_A" "HTTP" "TTFB_MS" "VERDICT"
printf "%-34s %-16s %-8s %-10s %s\n" "----" "-----" "----" "-------" "-------"

for item in "${ENDPOINTS[@]}"; do
  host="${item%%|*}"
  ip="$(resolve_ip "$host")"
  if [[ -z "$ip" ]]; then
    printf "%-34s %-16s %-8s %-10s %s\n" "$host" "NXDOMAIN" "-" "-" "DNS_FAIL"
    continue
  fi
  if [[ "$ip" == "0.0.0.0" || "$ip" == "127.0.0.1" || "$ip" == "::" ]]; then
    printf "%-34s %-16s %-8s %-10s %s\n" "$host" "$ip" "-" "-" "DNS_SINKHOLE"
    continue
  fi
  res="$(curl -4 -sS -o /dev/null --max-time 7 -w "%{http_code} %{time_starttransfer}" "https://${host}/" 2>/dev/null || echo "000 0")"
  code="${res%% *}"
  ttfb_s="${res#* }"
  ttfb_ms="$(awk -v s="$ttfb_s" 'BEGIN{printf "%d", s*1000}')"
  verdict="OK"
  if [[ "$code" == "000" ]]; then
    verdict="TIMEOUT_OR_TLS_ERR"
  elif [[ "$code" == "451" ]]; then
    verdict="GEO_BLOCKED_451"
  elif [[ "$code" == "403" ]]; then
    verdict="WAF_OR_GEO_403"
  fi
  printf "%-34s %-16s %-8s %-10s %s\n" "$host" "$ip" "$code" "${ttfb_ms}ms" "$verdict"
done
echo ""
echo "Guides & troubleshooting: https://github.com/H2VPN/h2vpn-docs"
