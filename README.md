# Antigravity Skills Repository (`agy_skills`)

Welcome to the **Antigravity Skills** repository. This repository hosts global and specialized skills for **Google Antigravity (AGY)** agents.

Each skill is maintained in the `skills/` directory on `main`, as well as on its own dedicated standalone branch for focused checkouts and imports.

## Skills Catalog

| Skill Name | Description | Dedicated Branch |
| :--- | :--- | :--- |
| [`okf`](skills/okf/) | Global skill for authoring, maintaining, ingesting, and validating knowledge bundles in Open Knowledge Format (OKF) v0.2. | [`okf`](../../tree/okf) |
| [`consultancy_report_architect`](skills/consultancy_report_architect/) | Strategic advisory and executive reporting skill for C-suite client deliverables. | [`consultancy_report_architect`](../../tree/consultancy_report_architect) |
| [`deep_research`](skills/deep_research/) | Deep research skill using Crawl4AI and Spider CLI for site crawling and extraction. | [`deep_research`](../../tree/deep_research) |
| [`agy-customizations`](skills/agy-customizations/) | Complete reference for Antigravity rules, skills, plugins, hooks, and MCP servers. | [`agy-customizations`](../../tree/agy-customizations) |
| [`antigravity_guide`](skills/antigravity_guide/) | Comprehensive guide and cheat sheet for AGY CLI, IDE, and SDK. | [`antigravity_guide`](../../tree/antigravity_guide) |
| [`generative_ui`](skills/generative_ui/) | Skill for building modern web applications, interactive UI components, and mockups. | [`generative_ui`](../../tree/generative_ui) |
| [`migrate-workflows`](skills/migrate-workflows/) | Migration workflows to port legacy configurations and tasks into Antigravity. | [`migrate-workflows`](../../tree/migrate-workflows) |
| [`permissioned-github`](skills/permissioned-github/) | Safe, permission-governed GitHub workflow and PR operations. | [`permissioned-github`](../../tree/permissioned-github) |

## Installation & Usage

### 1. Global Installation
To install a skill globally on your machine across all workspaces, clone or copy the skill folder to `~/.gemini/skills/` or `~/.gemini/config/skills/`:
```bash
# Example: Install okf skill globally
mkdir -p ~/.gemini/skills/okf
git clone -b okf https://github.com/krax88/agy_skills.git ~/.gemini/skills/okf
```

### 2. Workspace Installation
To install a skill into a specific project workspace:
```bash
# Inside your project root:
mkdir -p .agents/skills/okf
git clone -b okf https://github.com/krax88/agy_skills.git .agents/skills/okf
```
