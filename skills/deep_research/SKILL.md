---
name: deep_research
description: >-
  Deep research skill using Crawl4AI (crwl / crawl) for high-quality Markdown
  scraping and deep site crawling, plus Spider CLI for fast URL mapping and
  discovery. No external API key required. Downloads original source files
  (PDF, DOCX, XLSX, PPTX, ZIP) via curl to a versioned local folder,
  preserving full fidelity. Generates a provenance sidecar (sources.log.json)
  for every session. Integrates with OKF sources: frontmatter.
---

# Deep Research Skill

Use this skill whenever you need to:
- Research a topic by crawling web sources and saving clean Markdown
- Discover and enumerate all URLs on a site or documentation domain
- Download original PDFs, reports, or documents without server-side conversion
- Build a reproducible, provenance-tracked research corpus

---

## 0. Prerequisites

### Rule: Direct Tool Execution for Research Plans
When formulating or executing a research plan under `deep_research`:
- Use `spider` and `crawl` / `crwl` directly to discover URLs and scrape pages on target domains.
- Do **NOT** default to external web search queries when constructing research plans or discovering domain content. Use the skill's native tools directly.

Before running any research commands, verify all required tools are installed.

```bash
# ── Check tools ───────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
which crwl || which crawl || echo "MISSING: crawl4ai CLI (crwl or crawl)"
which spider || echo "MISSING: spider"
which curl   || echo "MISSING: curl"
which jq     || echo "MISSING: jq"
```

If any tool is missing, install it:

```bash
# ── Crawl4AI — requires Python ≥ 3.10 for the 'crwl' binary name
#              on Python 3.8 systems the binary is called 'crawl'
pip install -U crawl4ai         # Python ≥ 3.10
crawl4ai-setup                  # downloads Playwright browser binaries (one-time, ~300 MB)
crawl4ai-doctor                 # verifies environment health

# Alias for systems where the binary is 'crawl' instead of 'crwl':
# Add this to your ~/.bashrc or ~/.zshrc:
alias crwl='crawl'

# ── Spider CLI — requires Rust (cargo ≥ 1.65 / edition 2021)
# Install modern Rust first if cargo is missing or old:
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source "$HOME/.cargo/env"
# Then install spider:
cargo install spider_cli

# ── jq — install without sudo via static binary:
mkdir -p ~/.local/bin
curl -sL https://github.com/jqlang/jq/releases/download/jq-1.7.1/jq-linux-amd64 \
  -o ~/.local/bin/jq && chmod +x ~/.local/bin/jq

# ── curl — almost always pre-installed
# sudo apt install -y curl
```

> **Python version note**: crawl4ai 0.4.x requires **Python 3.10 or newer**.
> On Python 3.8 machines the CLI binary is named `crawl` (not `crwl`).
> Set `alias crwl='crawl'` in your shell profile to normalise the name.
> Run `crawl4ai-doctor` after `crawl4ai-setup` to confirm browsers are ready.

---

## 1. Output Folder Convention

All research outputs are saved in a structured, dated directory under `data/research/`.

```
data/
└── research/
    └── YYYY-MM-DD/
        └── <topic_slug>/
            ├── _urls.txt           ← full URL list from spider discovery
            ├── sources.log.json    ← provenance sidecar (auto-generated)
            ├── markdown/           ← scraped pages as clean Markdown
            │   ├── arxiv_org_abs_2401_xxx.md
            │   └── mckinsey_com_ai_2026.md
            └── original/           ← original binary files (PDF, DOCX, etc.)
                ├── nist_ai_rmf.pdf
                └── gartner_report.xlsx
```

**Naming rule:** Slugs are derived from the URL by stripping the scheme,
replacing non-alphanumeric characters with `_`, and truncating to 80 characters.

**Always** create the dated folder before starting a session:
```bash
SLUG="my_topic"
OUTPUT_DIR="data/research/$(date +%Y-%m-%d)/$SLUG"
mkdir -p "$OUTPUT_DIR/original" "$OUTPUT_DIR/markdown"
```

---

## 2. Phase 1 — URL Discovery (Spider CLI)

Spider CLI is a high-performance Rust-based web crawler ideal for rapidly
enumerating every reachable URL on a domain or documentation site.

### Crawl all URLs on a site
```bash
# Crawl and extract all unique URLs, save to _urls.txt
spider --url https://docs.example.com crawl -o \
  | grep -oP 'https?://[^\s"]+' \
  | sort -u \
  > "$OUTPUT_DIR/_urls.txt"

echo "Discovered $(wc -l < "$OUTPUT_DIR/_urls.txt") URLs"
```

### Limit crawl depth or budget
```bash
# Depth-limited crawl (follows links at most 2 levels deep)
spider --url https://docs.example.com --depth 2 crawl -o \
  | grep -oP 'https?://[^\s"]+' | sort -u > "$OUTPUT_DIR/_urls.txt"

# Page-budget crawl (max 50 pages)
spider --url https://docs.example.com --budget "*,50" crawl -o \
  | grep -oP 'https?://[^\s"]+' | sort -u > "$OUTPUT_DIR/_urls.txt"
```

### Find all binary files (PDFs, DOCX, etc.) on a site
```bash
# Filter discovered URLs to find downloadable files
grep -iP '\.(pdf|docx|xlsx|pptx|zip|epub)$' "$OUTPUT_DIR/_urls.txt" \
  > "$OUTPUT_DIR/_binary_urls.txt"

echo "Binary files to download: $(wc -l < "$OUTPUT_DIR/_binary_urls.txt")"
```

### JS-heavy or SPA sites
```bash
# Use headless browser rendering for JavaScript-rendered content
spider --url https://app.example.com --headless crawl -o \
  | grep -oP 'https?://[^\s"]+' | sort -u > "$OUTPUT_DIR/_urls.txt"
```

---

## 3. Phase 2 — Scrape to Markdown (crwl)

Crawl4AI's `crwl` command produces clean, LLM-ready Markdown by stripping
navbars, footers, sidebars, and other boilerplate. It is the primary tool
for converting HTML pages into readable research material.

### Scrape a single page
```bash
# Basic scrape — outputs clean Markdown to stdout
crwl https://example.com/article

# Save to file
crwl https://example.com/article > "$OUTPUT_DIR/markdown/article.md"
```

### Scrape with explicit output path
```bash
crwl https://example.com/article -o "$OUTPUT_DIR/markdown/article.md"
```

### Deep crawl an entire site (BFS — breadth-first, most complete)
```bash
# Crawl up to 30 pages starting from the root, save all to a directory
crwl https://docs.example.com --deep-crawl bfs --max-pages 30 \
  -o "$OUTPUT_DIR/markdown/"
```

### Deep crawl (DFS — depth-first, good for documentation hierarchies)
```bash
crwl https://docs.example.com --deep-crawl dfs --max-pages 20 \
  -o "$OUTPUT_DIR/markdown/"
```

### Handle JavaScript-heavy pages
```bash
# Force headless browser rendering
crwl https://spa.example.com -b "headless=true,viewport_width=1280"
```

### LLM-guided extraction (extract specific information)
```bash
# Ask crwl to answer a specific question from the page content
crwl https://example.com/report \
  -q "What are the main findings and key statistics?" \
  > "$OUTPUT_DIR/markdown/report_key_findings.md"
```

### Batch scrape from URL list
```bash
# Scrape each URL in _urls.txt that is NOT a binary file
grep -viP '\.(pdf|docx|xlsx|pptx|zip|epub)$' "$OUTPUT_DIR/_urls.txt" \
| while IFS= read -r URL; do
    SLUG=$(echo "$URL" | sed 's|https\?://||;s|[^a-zA-Z0-9._-]|_|g' | cut -c1-80)
    DEST="$OUTPUT_DIR/markdown/${SLUG}.md"
    echo "Scraping: $URL"
    crwl "$URL" > "$DEST" 2>/dev/null || echo "  ⚠ Failed: $URL"
  done
```

---

## 4. Phase 3 — Download Original Files (curl)

**Rule:** If a URL ends with `.pdf`, `.docx`, `.xlsx`, `.pptx`, `.zip`, or
`.epub` — **always use `curl` to download the original binary file**.
Never rely on a remote service to convert it; the original is the ground truth.

### Download a single file
```bash
URL="https://nvlpubs.nist.gov/nistpubs/ai/NIST.AI.100-1.pdf"
FILENAME=$(basename "$URL")
curl -L \
  -A "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36" \
  --silent --show-error \
  --max-time 120 \
  --retry 3 \
  -o "$OUTPUT_DIR/original/$FILENAME" \
  "$URL"

echo "Downloaded: $OUTPUT_DIR/original/$FILENAME ($(du -h "$OUTPUT_DIR/original/$FILENAME" | cut -f1))"
```

### Download all binary files discovered by spider
```bash
while IFS= read -r URL; do
  FILENAME=$(echo "$URL" | sed 's|https\?://||;s|[^a-zA-Z0-9._-]|_|g' | cut -c1-80)
  EXT=$(echo "$URL" | grep -oiP '\.[a-z]{2,5}$' | tr '[:upper:]' '[:lower:]')
  DEST="$OUTPUT_DIR/original/${FILENAME}${EXT}"

  echo "⬇  Downloading: $URL"
  curl -L -A "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36" --silent --show-error --max-time 120 --retry 2 \
    -o "$DEST" "$URL" \
    && echo "   ✓ Saved: $DEST ($(du -h "$DEST" | cut -f1))" \
    || echo "   ⚠ Failed: $URL"

done < "$OUTPUT_DIR/_binary_urls.txt"
```

### Verify downloads are genuine files (not error HTML pages)
```bash
# Check that downloaded PDFs are actually PDFs and not corrupt HTML/XML error payloads
for f in "$OUTPUT_DIR/original/"*.pdf; do
  TYPE=$(file --brief "$f")
  SIZE=$(stat -c%s "$f" 2>/dev/null || echo 0)
  if echo "$TYPE" | grep -q "PDF" && [ "$SIZE" -gt 10000 ]; then
    echo "✓  $f — $TYPE ($SIZE bytes)"
  else
    echo "⚠  Corrupt or AccessDenied payload ($SIZE bytes): $f — $TYPE"
    rm "$f"  # remove corrupt download
  fi
done
```

---

## 5. Optional: Markdown from Downloaded Files

After downloading a binary file, optionally generate an LLM-readable Markdown
version alongside it — **keeping the original untouched**.

### Using pandoc (DOCX → Markdown)
```bash
DOCX="$OUTPUT_DIR/original/report.docx"
pandoc "$DOCX" -t markdown -o "${DOCX%.docx}.md"
```

### Using pdftotext (PDF → plain text, then save as .md)
```bash
PDF="$OUTPUT_DIR/original/report.pdf"
pdftotext "$PDF" - > "${PDF%.pdf}.md"
```

### Using crwl for local HTML or text extraction
```bash
# crwl can also parse local HTML files
crwl "file:///$(realpath "$OUTPUT_DIR/original/page.html")" > "$OUTPUT_DIR/markdown/page.md"
```

---

## 6. End-to-End Batch Workflow

The helper script at `~/.gemini/config/skills/deep_research/scripts/deep_research.sh`
runs the full pipeline: URL discovery → type detection → scrape or download.

```bash
# Usage
bash ~/.gemini/config/skills/deep_research/scripts/deep_research.sh \
  "https://TARGET_URL_OR_DOMAIN" \
  "data/research/$(date +%Y-%m-%d)/my_topic" \
  30
#  └── URL or domain    └── output dir                                └── URL limit
```

The script will:
1. Map all URLs on the site using Spider CLI
2. For each URL:
   - Binary extension (`.pdf`, `.docx`, etc.) → `curl` download to `original/`
   - HTML page → `crwl` scrape to `markdown/`
3. Append every fetched item to `sources.log.json`
4. Print a summary of counts and locations

---

## 7. Naming & Provenance Rules

### sources.log.json schema
Every downloaded or scraped file must have an entry in the session's
`sources.log.json`:

```json
[
  {
    "url": "https://nvlpubs.nist.gov/nistpubs/ai/NIST.AI.100-1.pdf",
    "type": "original",
    "local_path": "data/research/2026-08-08/ai_safety/original/NIST.AI.100-1.pdf",
    "fetched_at": "2026-08-08T10:30:00Z",
    "size_bytes": 1048576
  },
  {
    "url": "https://mckinsey.com/capabilities/quantumblack/our-insights/ai-report",
    "type": "markdown",
    "local_path": "data/research/2026-08-08/ai_safety/markdown/mckinsey_com_ai_report.md",
    "fetched_at": "2026-08-08T10:31:22Z",
    "size_bytes": 42310
  }
]
```

### Appending to the log
```bash
jq --arg url "$URL" --arg type "$TYPE" \
   --arg local "$LOCAL" --arg ts "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" \
   --argjson size "$(stat -c%s "$LOCAL" 2>/dev/null || echo 0)" \
   '. += [{"url":$url,"type":$type,"local_path":$local,"fetched_at":$ts,"size_bytes":$size}]' \
   sources.log.json > sources.log.json.tmp \
   && mv sources.log.json.tmp sources.log.json
```

---

## 8. OKF Integration

Reference downloaded and scraped files directly in OKF concept `sources:` frontmatter.

```yaml
---
type: Concept
title: AI Safety & Governance
sources:
  - id: nist-ai-rmf-2023
    resource: /data/research/2026-08-08/ai_safety/original/NIST.AI.100-1.pdf
    title: "NIST AI Risk Management Framework 1.0"
    author: National Institute of Standards and Technology
    last_modified: 2026-08-08
  - id: mckinsey-ai-2026
    resource: /data/research/2026-08-08/ai_safety/markdown/mckinsey_com_ai_report.md
    title: "McKinsey State of AI Report 2026"
    author: McKinsey & Company
    last_modified: 2026-08-08
---
```

Use the `sources.log.json` to quickly look up all fetched files from a session:
```bash
jq '.[] | {id: (.url | split("/") | last | split(".") | first), url, local_path}' \
   data/research/2026-08-08/ai_safety/sources.log.json
```

---

## 9. Tool Decision Matrix

| Task | Tool | Command pattern |
|---|---|---|
| Map all URLs on a site | Spider CLI | `spider --url <URL> crawl -o \| grep -oP 'https?://...'` |
| Scrape single HTML page → Markdown | crwl | `crwl <URL> > output.md` |
| Deep-crawl entire site → Markdown | crwl | `crwl <URL> --deep-crawl bfs --max-pages 30 -o dir/` |
| LLM-guided extraction | crwl | `crwl <URL> -q "question"` |
| Download original PDF/DOCX/ZIP | curl | `curl -L --max-time 120 -o <dest> <URL>` |
| JS-heavy page | crwl + headless | `crwl <URL> -b "headless=true"` |
| Convert DOCX to Markdown locally | pandoc | `pandoc file.docx -t markdown -o file.md` |
| Verify download is genuine | file | `file --brief downloaded.pdf` |

---

## 10. Quality Tips

- **Always run `file --brief`** on downloaded PDFs to confirm they are genuine
  binaries and not HTML error pages disguised with a `.pdf` extension.
- **Prefer `crwl` over raw HTML dumps** — it produces clean, boilerplate-free
  Markdown that LLMs process far more accurately.
- **Use `--deep-crawl bfs` for documentation sites** where all pages are
  discoverable from the root; use `--deep-crawl dfs` for blog-style sites
  where depth matters more than breadth.
- **Rate-limit courtesy**: Add `--delay 500` to spider for polite crawling of
  sites without dedicated crawler infrastructure.
- **Check `crawl4ai-doctor`** if crwl returns empty output — browser binaries
  can occasionally need refreshing after system updates.
