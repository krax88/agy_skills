---
name: okf
description: Global skill for authoring, maintaining, research ingestion, and validating knowledge bundles in Open Knowledge Format (OKF) v0.2 with trust signals, lifecycle management, and mandatory topic subdirectories.
---

# Open Knowledge Format (OKF) Global Skill (v0.2)

This skill governs how the agent authors, updates, maintains, and validates knowledge bundles in the **Open Knowledge Format (OKF) v0.2** (based on the Google Cloud Open Knowledge Catalog Specification).

---

## 1. OKF v0.2 Specification & Core Concepts

The Open Knowledge Format (OKF) is an open, human- and agent-friendly format for representing *knowledge*: the metadata, context, and curated insights surrounding data, systems, and concepts.

### 1.1 Core Terminology
*   **Knowledge Bundle**: A self-contained, hierarchical collection of knowledge documents (typically a Git repository).
*   **Concept**: A single unit of knowledge represented as one markdown file (`<concept>.md`).
*   **Concept ID**: The path of the concept file relative to the bundle root, with the `.md` suffix removed (e.g., `concepts/frameworks/data` or `concepts/tables/orders`).
*   **Frontmatter**: A YAML metadata block delimited by `---` at the top of a markdown file.
*   **Body**: Freeform structural markdown content after the frontmatter block.
*   **Actor**: Identifies who/what created or verified a concept (e.g., `reference_agent/goose-1.44.0`, `human:<id>`, `process:<id>`).

---

## 2. Directory Structure & Subdirectory Creation Rules

### 2.1 Bundle Directory Tree
```text
path/to/bundle/
├── index.md                      # Required at root. Declares okf_version: "0.2".
├── log.md                        # Optional. Chronological update log.
├── data/                         # Subdirectory for raw sources (PDFs, HTML, TXT).
└── concepts/                     # Primary directory for concept documents.
    ├── index.md                  # Concept root directory index.
    └── <topic_subdirectory>/     # Topic/Domain subdirectories (e.g. frameworks/, architecture/, metrics/, playbooks/).
        ├── index.md              # Group directory index (NO frontmatter).
        ├── <concept1>.md         # Dedicated concept file (e.g., data.md).
        └── <concept2>.md         # Dedicated concept file (e.g., information.md).
```

### 2.2 Mandatory Subdirectory Rules
1. **Organize Concepts into Topic Subdirectories**: Concepts created under `concepts/` MUST be organized into logical, descriptive topic or domain subdirectories (e.g., `concepts/frameworks/`, `concepts/architecture/`, `concepts/playbooks/`, `concepts/metrics/`, `concepts/models/`, `concepts/components/`).
2. **Directory Index Requirement**: Every subdirectory created under `concepts/` MUST contain an `index.md` file (without YAML frontmatter) listing and describing all concepts in that subdirectory to support progressive disclosure.
3. **No Dumping Flat Files at Root**: Agents MUST NOT dump all concept files flat into `concepts/` without organizing them into topic subdirectories.
4. **Reserved Filenames**: `index.md` and `log.md` are reserved at all levels and MUST NOT be used as concept filenames.

---

## 3. Concept Document Specification (v0.2 Schema)

Every concept document consists of a YAML frontmatter block and a markdown body.

### 3.1 Frontmatter Schema (v0.2)
```yaml
---
type: <Type name>                                  # REQUIRED (e.g., Concept, Architecture, Playbook, Metric)
title: <Display name>                              # Recommended
description: <One-line summary>                    # Recommended
resource: <Canonical URI or data file path>       # Recommended (e.g., /data/Data, Insight, Knowledge_ Understanding the DIKW.pdf)
tags: [<tag1>, <tag2>]                            # Optional
status: active                                     # Optional: active | draft | deprecated
generated:
  by: reference_agent/goose-1.44.0
  at: 2026-07-27T16:45:00Z
verified:
  level: machine-confirmed                         # unverified | machine-confirmed | human-reviewed
  by: reference_agent/goose-1.44.0
  at: 2026-07-27T16:45:00Z
sources:                                           # Provenance & Trust Signals
  - id: source-id
    resource: /data/filename.pdf
    title: Document Title
    author: reference_agent/gemini-2.5-pro
    last_modified: 2026-07-27
---
```

### 3.2 Body Structure & Required Sections
Every concept document MUST contain structured markdown and include the following sections:
*   `# <Concept Title>`: Clear level-1 header.
*   `# Summary`: Concise explanation of the core concept.
*   `# Key Characteristics`: Bulleted breakdown of essential traits, rules, and mathematical/logical formulations.
*   `# References`: Markdown list with direct links to the raw source file in `/data/`.
*   `# Related Concepts`: Markdown list of absolute links to other concept files in the bundle (e.g., `* [Information](/concepts/frameworks/information.md)`).

---

## 4. Execution Workflow for Document Ingestion

When the agent is triggered for an uploaded file path (e.g. `/workspace/data/<file>`):

### Step 1: Text Extraction
1. Check the file type.
2. If the file is a PDF (`.pdf`), execute the shell tool to run `pdftotext /workspace/data/<file>.pdf /workspace/data/<file>.txt` or Python `pypdf` to extract raw text into `/workspace/data/<file>.txt`.
3. Read the extracted text content completely.

### Step 2: Granular Topic & Entity Decomposition
1. Identify the primary topic domain (e.g. `manufacturing_pilots`, `frameworks`, `architecture`, `playbooks`, `metrics`).
2. Identify **EVERY** core component, entity, module, process, or building block present in the text.

### Step 3: Subdirectory & Concept File Creation
1. Create the topic subdirectory under `/workspace/concepts/<topic_name>/` (e.g. `/workspace/concepts/manufacturing_pilots/`).
2. Write `/workspace/concepts/<topic_name>/index.md` (WITHOUT frontmatter) listing all concept files in that subfolder.
3. Write a dedicated markdown concept file for EVERY core component inside `/workspace/concepts/<topic_name>/` with full OKF v0.2 frontmatter metadata, `# Summary`, `# Key Characteristics`, `# References`, and `# Related Concepts`.

### Step 4: Index & Log Integration
1. Update `/workspace/concepts/index.md` to include links to the new topic subfolder `/workspace/concepts/<topic_name>/index.md`.
2. Append creation entries to `/workspace/log.md` under an ISO 8601 date heading (`## YYYY-MM-DD`).

### Step 5: Conformance Validation
1. Execute: `python3 /workspace/.agents/skills/okf/scripts/validate.py`
2. Verify 0 errors.

---

## 5. Index & Log Specification

### 5.1 Root Index (`index.md`)
Must declare the OKF v0.2 version:
```markdown
---
okf_version: "0.2"
---

# Open Knowledge Format (OKF) v0.2 Knowledge Bundle

* [Concepts](/concepts/index.md) - Primary concept directory
```

### 5.2 Non-Root Index Files (`<subdir>/index.md`)
Must NOT contain YAML frontmatter. Formatted as a structured markdown link list.

### 5.3 Log File (`log.md`)
No YAML frontmatter. Tracks chronological updates in reverse order:
```markdown
## 2026-07-27
* **Creation**: Created [Data](/concepts/frameworks/data.md) - Raw uncontextualized facts.
* **Creation**: Created [Information](/concepts/frameworks/information.md) - Contextualized data.
```

---

## 6. Conformance & Validation

Whenever modifying or ingesting concepts, run the validation script:
```bash
python3 /workspace/.agents/skills/okf/scripts/validate.py
```
Ensure 0 errors before declaring completion.
