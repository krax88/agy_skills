# Open Knowledge Format (OKF) Skill (v0.2 - Dual Business & Tech Standard)

Updated OKF v0.2 skill with **Dual Business and Tech-First Approach**, expanded taxonomy, strict depth/anti-stubbing rules, and automated conformance validator.

## Changes & Enhancements over Base OKF:
* **Dual Business & Technical Taxonomy**: Added types for `Policy`, `Governance`, `BusinessProcess`, `Workflow`, `DecisionFramework`, `Strategy`, `BusinessModel`, `DomainEntity`, `Architecture`, `SystemComponent`, `DataModel`, `Schema`, `Pipeline`, `TechnicalPlaybook`, `Metric`, `Framework`.
* **Mandatory Section Structure**: Strict structural headers (`# Summary`, `# Detailed Mechanics & System/Operational Flow`, `# Specifications, Invariants & Governance`, `# Practical Example & Walkthrough`, `# Exceptions, Failure Modes & Edge Cases`, `# Related Concepts`, `# References`).
* **Information Preservation & Depth Directives**: Mandates ASCII architecture/workflow diagrams, exact numbers/formulas/SLAs/RACI matrices, and enforces a minimum 100-word depth per concept.
* **Enhanced Validator**: `scripts/validate.py` with multi-section verification and broken link detection.

## Contents
* `SKILL.md`: Main updated skill instruction definition.
* `scripts/validate.py`: OKF v0.2 Conformance and depth validation script.

## Installation
```bash
# In workspace
mkdir -p .agents/skills/okf
git clone -b okf-v0.2-updated https://github.com/krax88/agy_skills.git .agents/skills/okf

# Globally
mkdir -p ~/.gemini/skills/okf
git clone -b okf-v0.2-updated https://github.com/krax88/agy_skills.git ~/.gemini/skills/okf
```
