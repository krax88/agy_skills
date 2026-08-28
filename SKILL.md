---
name: okf
description: Global skill for authoring, maintaining, ingesting, and validating enterprise and technical knowledge bundles in Open Knowledge Format (OKF) v0.2. Covers both deep technical architecture/systems and organizational business operations, governance, financial/commercial structures, and decision frameworks.
---

# Open Knowledge Format (OKF) Global Skill (v0.2)

This skill governs how the agent authors, updates, maintains, and validates knowledge bundles in the **Open Knowledge Format (OKF) v0.2** (based on the Google Cloud Open Knowledge Catalog Specification).

It applies a unified **Dual Business and Tech-First Approach**, ensuring that extracted knowledge documents contain dense, actionable operational depth rather than superficial summaries.

---

## 1. OKF v0.2 Specification & Core Concepts

The Open Knowledge Format (OKF) is an open, human- and agent-friendly format for representing *knowledge*: the metadata, context, architectures, business rules, operational workflows, and curated insights surrounding data, software systems, and enterprise business domains.

### 1.1 Core Terminology
*   **Knowledge Bundle**: A self-contained, hierarchical collection of knowledge documents (typically a Git repository).
*   **Concept**: A single, comprehensive unit of knowledge represented as one markdown file (`<concept>.md`).
*   **Concept ID**: The path of the concept file relative to the bundle root, with the `.md` suffix removed (e.g., `concepts/finance/discount_matrix` or `concepts/architecture/ingestion_pipeline`).
*   **Frontmatter**: A YAML metadata block delimited by `---` at the top of a markdown file.
*   **Body**: Structured, highly informative markdown content following the frontmatter block.
*   **Actor**: Identifies who/what created or verified a concept (e.g., `reference_agent/goose-1.44.0`, `human:<id>`, `process:<id>`).

---

## 2. Directory Structure & Subdirectory Creation Rules

### 2.1 Bundle Directory Tree
```text
path/to/bundle/
├── index.md                      # Required at root. Declares okf_version: "0.2".
├── log.md                        # Optional. Chronological update log.
├── data/                         # Subdirectory for raw sources (PDFs, HTML, TXT, CSV).
└── concepts/                     # Primary directory for concept documents.
    ├── index.md                  # Concept root directory index.
    └── <topic_subdirectory>/     # Domain subdirectories (e.g. architecture/, governance/, operations/, metrics/, pipelines/).
        ├── index.md              # Group directory index (NO frontmatter).
        ├── <concept1>.md         # Dedicated concept file (e.g., payment_gateway.md).
        └── <concept2>.md         # Dedicated concept file (e.g., revenue_recognition.md).
```

### 2.2 Mandatory Subdirectory Rules
1. **Organize Concepts into Domain Subdirectories**: Concepts created under `concepts/` MUST be organized into logical, descriptive domain subdirectories:
   - **Business Domains**: `concepts/governance/`, `concepts/operations/`, `concepts/commercial/`, `concepts/finance/`, `concepts/strategy/`, `concepts/policies/`.
   - **Technical Domains**: `concepts/architecture/`, `concepts/infrastructure/`, `concepts/data_models/`, `concepts/pipelines/`, `concepts/security/`.
   - **Hybrid Domains**: `concepts/metrics/`, `concepts/frameworks/`, `concepts/playbooks/`, `concepts/standards/`.
2. **Directory Index Requirement**: Every subdirectory created under `concepts/` MUST contain an `index.md` file (without YAML frontmatter) listing and describing all concepts in that subdirectory to support progressive disclosure.
3. **No Flat Concept Dumps**: Agents MUST NOT dump concept files flat into `concepts/` without organizing them into domain subdirectories.
4. **Reserved Filenames**: `index.md` and `log.md` are reserved at all levels and MUST NOT be used as concept filenames.

---

## 3. Concept Document Specification (v0.2 Schema)

Every concept document consists of a YAML frontmatter block and a deep markdown body.

### 3.1 Frontmatter Schema (v0.2)
```yaml
---
type: <ConceptType>                                # REQUIRED (See section 3.2 for taxonomy)
title: <Display Name>                              # REQUIRED
description: <Clear, informative summary sentence>  # REQUIRED
resource: <Canonical URI or raw data file path>    # REQUIRED (e.g., /data/commercial_handbook_2026.pdf)
tags: [<domain>, <subtopic>, <function>]          # Recommended
status: active                                     # active | draft | deprecated
generated:
  by: reference_agent/goose-1.44.0
  at: 2026-08-27T10:00:00Z
verified:
  level: machine-confirmed                         # unverified | machine-confirmed | human-reviewed
  by: reference_agent/goose-1.44.0
  at: 2026-08-27T10:00:00Z
sources:                                           # Provenance & Trust Signals
  - id: source-id
    resource: /data/filename.pdf
    title: Document Title
    author: Group Operations / Technical Architecture
    last_modified: 2026-08-27
---
```

### 3.2 Concept Taxonomy (`type:`)
Select the most accurate type to guide extraction depth:

*   **Business Types**:
    *   `Policy` / `Governance`: Compliance standards, risk limits, organizational mandates, delegation of authority.
    *   `BusinessProcess` / `Workflow`: Operational SOPs, cross-functional business execution, approval flows.
    *   `DecisionFramework`: Approval matrices, deal-qualification criteria, scoring rubrics, escalation ladders.
    *   `Strategy` / `BusinessModel`: Operating models, go-to-market motions, commercial models, value propositions.
    *   `DomainEntity` / `Glossary`: Core enterprise entities (*Customer*, *Order*, *Contract*, *SKU Tier*), their lifecycle, and business rules.
*   **Technical Types**:
    *   `Architecture` / `SystemComponent`: Technical components, services, infrastructure topology, data platforms.
    *   `DataModel` / `Schema`: Relational schemas, event payloads, entities, data contracts, and fields.
    *   `Pipeline` / `Integration`: ETL/ELT pipelines, API integrations, streaming jobs, messaging topologies.
    *   `TechnicalPlaybook`: Incident response procedures, deployment pipelines, disaster recovery, runbooks.
*   **Cross-Functional / Hybrid Types**:
    *   `Metric` / `KPI`: Business and technical metrics, mathematical formulas, SLA/SLO thresholds, and tracking cadences.
    *   `Framework` / `Standard`: Industry or internal methodologies, security frameworks, design standards.

---

### 3.3 Information Preservation & Depth Directives (Business & Tech)
To prevent generating shallow stubs, the agent MUST adhere to these strict extraction rules:

1. **Preserve Concrete Specifications**:
   - **Business**: Extract exact financial figures (currencies, percentages, discounts), SLA/turnaround times, department roles, RACI matrices, approval tiers, and regulatory references (e.g., GDPR, SOX, ISO).
   - **Technical**: Extract exact formulas, system parameters, data schemas, API contracts, protocols, memory/compute constraints, and code or configuration blocks.
2. **Mandatory Structural Flows**:
   - Always include an ASCII flow diagram, sequence chart, or state machine representing the lifecycle, process steps, or system architecture.
3. **No Fluff or Superficial Summaries**:
   - Never output generic statements like *"This improves efficiency"* or *"This processes data smoothly"*. Explain **how** it operates, what components/actors are involved, what rules govern it, and what failure modes exist.
4. **Avoid Micro-Stubbing**:
   - If an entity or term in the source document has fewer than 2–3 paragraphs of meaningful substance, do NOT make it a standalone file. Group it under a broader composite concept.
   - Every concept file must contain rich, self-contained documentation (typically 250–800+ words).

---

### 3.4 Standard Body Structure & Required Sections
Every concept markdown file MUST include the following structured sections:

```markdown
# <Concept Title>

# Summary
A comprehensive 2–3 paragraph explanation defining:
1. What this concept/system/process is.
2. The core business or technical problem it solves.
3. Its operational scope, stakeholders, and organizational or technical significance.

# Detailed Mechanics & System/Operational Flow
Step-by-step breakdown of inner workings:
- For **Business/Operations**: Stage-by-stage workflows, cross-department handoffs, trigger conditions, and lifecycle stages.
- For **Technical/Architecture**: Execution sequences, data transformations, subsystem interactions, and I/O contracts.
- Include a structured text/ASCII flowchart depicting the flow.

# Specifications, Invariants & Governance
- **Mandatory Invariants / Business Rules**: Non-negotiable technical constraints or corporate rules that must always hold true.
- **Parameters, Formulas & Thresholds**: Exact mathematical equations, SLA targets, pricing/discount limits, or configuration keys.
- **Roles & Ownership (RACI)**: Responsible, Accountable, Consulted, and Informed actors (teams, services, or roles).

# Practical Example & Walkthrough
A realistic, end-to-end scenario extracted or synthesized directly from the source:
- *Business Context*: Walk through a concrete deal scenario, customer case, approval decision, or metric calculation.
- *Technical Context*: Walk through a concrete transaction flow, configuration snippet, schema example, or failure scenario.

# Exceptions, Failure Modes & Edge Cases
- **Failure Modes & Operational Risks**: What breaks, latency/financial implications, and common anti-patterns.
- **Exceptions & Override Protocols**: How deviations are handled, escalation channels, and rollback or recovery procedures.

# Related Concepts
* [Related Concept Name](/concepts/<domain>/<concept_name>.md) - Relationship description (e.g., upstream dependency, governing policy, downstream consumer).

# References
* [/data/<filename>](/data/<filename>) - Section / page reference in the source document.
```

---

## 4. Execution Workflow for Document Ingestion

When the agent is triggered to ingest a document (e.g., `/workspace/data/<file>`):

### Step 1: Document Parsing & Text Extraction
1. Check file type.
2. If PDF (`.pdf`), extract text using `pdftotext /workspace/data/<file>.pdf /workspace/data/<file>.txt` or Python `pypdf`.
3. If tabular/CSV/JSON/HTML, inspect schema and read the text completely.

### Step 2: Granular Domain Synthesis & Scoping
1. Determine whether the primary subject is **Business-focused** (governance, SOPs, commercial, financial, strategic), **Tech-focused** (architecture, data pipelines, infrastructure, APIs), or **Hybrid** (KPIs, playbooks, frameworks).
2. Group the extracted information into logical, high-density concept domains.
3. Filter out micro-stubs: Ensure every identified concept has sufficient depth (mechanics, invariants, walkthrough, exceptions) to form a robust file.

### Step 3: Subdirectory & Concept File Authoring
1. Create domain subdirectory under `/workspace/concepts/<topic_name>/`.
2. Write `/workspace/concepts/<topic_name>/index.md` (WITHOUT YAML frontmatter) listing all concepts in that folder with one-line descriptions.
3. Write dedicated markdown concept files adhering strictly to the **Section 3.4 standard body structure**.

### Step 4: Index & Log Integration
1. Update `/workspace/concepts/index.md` to link to the new domain subfolder index.
2. Append entries to `/workspace/log.md` under an ISO 8601 date heading (`## YYYY-MM-DD`).

### Step 5: Conformance & Depth Validation
1. Execute: `python3 /workspace/.agents/skills/okf/scripts/validate.py`
2. Verify that 0 errors are returned and depth thresholds are satisfied.

---

## 5. Index & Log Specification

### 5.1 Root Index (`index.md`)
Must declare the OKF version:
```markdown
---
okf_version: "0.2"
---

# Open Knowledge Format (OKF) v0.2 Knowledge Bundle

* [Concepts](/concepts/index.md) - Primary concept directory
```

### 5.2 Non-Root Index Files (`<subdir>/index.md`)
Must NOT contain YAML frontmatter. Formatted as a structured markdown link list:
```markdown
# Commercial & Pricing Governance

* [Enterprise Discount Approval Matrix](/concepts/commercial/discount_matrix.md) - Governance rules and delegation of authority for enterprise contract discounts.
* [Revenue Recognition Policy](/concepts/commercial/revenue_recognition.md) - ASC 606 revenue scheduling rules for multi-year software contracts.
```

### 5.3 Log File (`log.md`)
No YAML frontmatter. Tracks chronological updates in reverse order:
```markdown
## 2026-08-27
* **Creation**: Created [Enterprise Discount Approval Matrix](/concepts/commercial/discount_matrix.md) - Delegation of authority and margin governance.
* **Creation**: Created [Event Ingestion Pipeline](/concepts/pipelines/event_ingestion.md) - Kafka-to-BigQuery streaming architecture.
```

---

## 6. Conformance & Validation

Whenever modifying or ingesting concepts, run the validation script:
```bash
python3 /workspace/.agents/skills/okf/scripts/validate.py
```
Ensure 0 errors and zero depth warnings before completing the task.
