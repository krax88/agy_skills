#!/usr/bin/env bash
# =============================================================================
# deep_research.sh — End-to-end deep research pipeline
#
# Usage:
#   bash deep_research.sh <url_or_domain> <output_dir> [url_limit]
#
# Examples:
#   # Crawl an entire docs site, saving all content
#   bash deep_research.sh https://docs.anthropic.com data/research/2026-08-08/anthropic 50
#
#   # Crawl a site and grab all PDFs as originals
#   bash deep_research.sh https://nist.gov/artificial-intelligence data/research/2026-08-08/nist 30
#
# Dependencies: crwl (crawl4ai), spider (spider-rs), curl, jq
# =============================================================================

set -euo pipefail

# ── Arguments ─────────────────────────────────────────────────────────────────
TARGET_URL="${1:?Usage: deep_research.sh <url_or_domain> <output_dir> [url_limit]}"
OUTPUT_DIR="${2:?provide output_dir}"
URL_LIMIT="${3:-20}"

# ── Colour output ─────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
info()    { echo -e "${BLUE}ℹ${NC}  $*"; }
success() { echo -e "${GREEN}✓${NC}  $*"; }
warn()    { echo -e "${YELLOW}⚠${NC}  $*"; }
error()   { echo -e "${RED}✗${NC}  $*"; }

# ── Dependency check ──────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# crawl4ai CLI is 'crwl' on Python >=3.10, 'crawl' on Python 3.8
CRWL_BIN=""
if command -v crwl &>/dev/null; then
  CRWL_BIN="crwl"
elif command -v crawl &>/dev/null; then
  CRWL_BIN="crawl"
fi

MISSING=()
[[ -z "$CRWL_BIN" ]] && MISSING+=("crwl/crawl (crawl4ai)")
command -v spider &>/dev/null || MISSING+=("spider")
command -v curl   &>/dev/null || MISSING+=("curl")
command -v jq     &>/dev/null || MISSING+=("jq")

if [[ ${#MISSING[@]} -gt 0 ]]; then
  error "Missing required tools: ${MISSING[*]}"
  echo ""
  echo "Install instructions:"
  for tool in "${MISSING[@]}"; do
    case "$tool" in
      crwl/crawl*) echo "  crawl4ai: pip install -U crawl4ai && crawl4ai-setup" ;;
      spider)      echo "  spider:   source ~/.cargo/env && cargo install spider_cli" ;;
      curl)        echo "  curl:     sudo apt install -y curl" ;;
      jq)          echo "  jq:       curl -sL https://github.com/jqlang/jq/releases/download/jq-1.7.1/jq-linux-amd64 -o ~/.local/bin/jq && chmod +x ~/.local/bin/jq" ;;
    esac
  done
  exit 1
fi

# ── Setup output directories ──────────────────────────────────────────────────
mkdir -p "$OUTPUT_DIR/original" "$OUTPUT_DIR/markdown"
SOURCES_LOG="$OUTPUT_DIR/sources.log.json"
URLS_FILE="$OUTPUT_DIR/_urls.txt"
BINARY_URLS_FILE="$OUTPUT_DIR/_binary_urls.txt"

# Initialise sources log if it doesn't exist
[[ -f "$SOURCES_LOG" ]] || echo "[]" > "$SOURCES_LOG"

# Binary file extension pattern
BINARY_PATTERN='\.(pdf|docx|xlsx|pptx|zip|epub|csv|ods|odt)$'

# ── Counters ──────────────────────────────────────────────────────────────────
COUNT_SCRAPED=0
COUNT_DOWNLOADED=0
COUNT_FAILED=0

# ── Helper: slugify URL ───────────────────────────────────────────────────────
slugify() {
  echo "$1" | sed 's|https\?://||;s|[^a-zA-Z0-9._-]|_|g' | cut -c1-80
}

# ── Helper: append to sources.log.json ───────────────────────────────────────
log_source() {
  local url="$1" type="$2" local_path="$3"
  local ts size
  ts=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
  size=$(stat -c%s "$local_path" 2>/dev/null || echo 0)

  jq --arg url "$url" --arg type "$type" \
     --arg local "$local_path" --arg ts "$ts" \
     --argjson size "$size" \
     '. += [{"url":$url,"type":$type,"local_path":$local,"fetched_at":$ts,"size_bytes":$size}]' \
     "$SOURCES_LOG" > "${SOURCES_LOG}.tmp" \
     && mv "${SOURCES_LOG}.tmp" "$SOURCES_LOG"
}

# ── Phase 1: URL Discovery (Spider CLI) ───────────────────────────────────────
echo ""
info "Phase 1: Discovering URLs on $TARGET_URL (limit: $URL_LIMIT)"
echo "──────────────────────────────────────────────────────────────────────────"

spider --url "$TARGET_URL" crawl -o 2>/dev/null \
  | grep -oP 'https?://[^\s"<>]+' \
  | grep -v '#' \
  | sort -u \
  | head -n "$URL_LIMIT" \
  > "$URLS_FILE" \
  || {
    warn "Spider discovery failed or returned no results. Falling back to single URL."
    echo "$TARGET_URL" > "$URLS_FILE"
  }

TOTAL_URLS=$(wc -l < "$URLS_FILE")
success "Discovered $TOTAL_URLS URLs → $URLS_FILE"

# Separate binary URLs
grep -iP "$BINARY_PATTERN" "$URLS_FILE" > "$BINARY_URLS_FILE" 2>/dev/null || touch "$BINARY_URLS_FILE"
BINARY_COUNT=$(wc -l < "$BINARY_URLS_FILE")
HTML_COUNT=$((TOTAL_URLS - BINARY_COUNT))

info "  HTML/web pages to scrape:  $HTML_COUNT"
info "  Binary files to download:  $BINARY_COUNT"
echo ""

# ── Phase 2: Scrape HTML pages (crwl) ────────────────────────────────────────
info "Phase 2: Scraping HTML pages with crwl"
echo "──────────────────────────────────────────────────────────────────────────"

grep -viP "$BINARY_PATTERN" "$URLS_FILE" \
| while IFS= read -r URL; do
    SLUG=$(slugify "$URL")
    DEST="$OUTPUT_DIR/markdown/${SLUG}.md"

    # Skip if already scraped (idempotent re-runs)
    if [[ -f "$DEST" && -s "$DEST" ]]; then
      info "  [skip] Already scraped: $SLUG"
      continue
    fi

    echo -n "  📄 $URL ... "
    if $CRWL_BIN "$URL" > "$DEST" 2>/dev/null && [[ -s "$DEST" ]]; then
      SIZE=$(du -h "$DEST" | cut -f1)
      success "saved (${SIZE})"
      log_source "$URL" "markdown" "$DEST"
      ((COUNT_SCRAPED++))
    else
      warn "failed"
      rm -f "$DEST"
      ((COUNT_FAILED++))
    fi
  done || true  # don't exit on partial failures

echo ""

# ── Phase 3: Download binary files (curl) ────────────────────────────────────
info "Phase 3: Downloading original binary files via curl"
echo "──────────────────────────────────────────────────────────────────────────"

if [[ ! -s "$BINARY_URLS_FILE" ]]; then
  info "  No binary files discovered."
else
  while IFS= read -r URL; do
    SLUG=$(slugify "$URL")
    EXT=$(echo "$URL" | grep -oiP '\.[a-z]{2,5}$' | tr '[:upper:]' '[:lower:]' | head -1)
    DEST="$OUTPUT_DIR/original/${SLUG}${EXT}"

    # Skip if already downloaded (idempotent re-runs)
    if [[ -f "$DEST" && -s "$DEST" ]]; then
      info "  [skip] Already downloaded: $(basename "$DEST")"
      continue
    fi

    echo -n "  ⬇  $(basename "$DEST") ... "
    if curl -L \
         --silent --show-error \
         --max-time 120 \
         --retry 2 \
         --retry-delay 3 \
         -o "$DEST" \
         "$URL" 2>/dev/null; then

      # Verify the download is a genuine file, not an HTML error page
      FILE_TYPE=$(file --brief "$DEST" 2>/dev/null || echo "unknown")
      if echo "$FILE_TYPE" | grep -qiE "HTML|text/html"; then
        warn "download returned HTML (possible error page) — removing"
        rm -f "$DEST"
        ((COUNT_FAILED++))
      else
        SIZE=$(du -h "$DEST" | cut -f1)
        success "${SIZE} — ${FILE_TYPE}"
        log_source "$URL" "original" "$DEST"
        ((COUNT_DOWNLOADED++))
      fi
    else
      warn "curl failed"
      rm -f "$DEST"
      ((COUNT_FAILED++))
    fi

  done < "$BINARY_URLS_FILE" || true
fi

# ── Summary ───────────────────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════════════════════════"
success "Research session complete!"
echo ""
echo "  📂 Output directory:  $OUTPUT_DIR"
echo "  📄 Pages scraped:     $COUNT_SCRAPED"
echo "  ⬇  Files downloaded:  $COUNT_DOWNLOADED"
[[ $COUNT_FAILED -gt 0 ]] && warn "  Failures:             $COUNT_FAILED"
echo ""
echo "  Sources log:         $SOURCES_LOG"
echo "    → $(jq length "$SOURCES_LOG") entries recorded"
echo ""
echo "  To list all downloaded originals:"
echo "    ls -lh $OUTPUT_DIR/original/"
echo ""
echo "  To list scraped Markdown:"
echo "    ls -lh $OUTPUT_DIR/markdown/"
echo ""
echo "  To query the provenance log:"
echo "    jq '.[].url' $SOURCES_LOG"
echo "══════════════════════════════════════════════════════════════════════════"
