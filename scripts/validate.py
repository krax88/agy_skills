import os
import re
import sys
import yaml

def validate_yaml_frontmatter(content, filepath):
    pattern = re.compile(r'^---\s*\n(.*?)\n---\s*\n', re.DOTALL)
    match = pattern.match(content)
    if not match:
        return None, "Missing YAML frontmatter block at the start of the file."
    
    yaml_text = match.group(1)
    try:
        data = yaml.safe_load(yaml_text)
        if not isinstance(data, dict):
            return None, "Frontmatter is not a valid YAML dictionary."
        return data, None
    except Exception as e:
        return None, f"Failed to parse YAML frontmatter: {e}"

def validate_concept(filepath):
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
    except OSError as e:
        return [f"Failed to read file due to I/O error: {e}"]
    
    data, err = validate_yaml_frontmatter(content, filepath)
    if err:
        return [err]
    
    errors = []
    
    # Required frontmatter attributes
    for req_field in ['type', 'title', 'description', 'resource']:
        if req_field not in data or not str(data[req_field]).strip():
            errors.append(f"Required frontmatter field '{req_field}' is missing or empty.")
        
    # Check for mandatory structural markdown sections
    mandatory_sections = [
        (r'^#\s+Summary\s*$', "Missing required section '# Summary' in body."),
        (r'^#\s+(Detailed Mechanics|Operational Flow|System Architecture|How It Works|Core Mechanics).*$', 
         "Missing required section '# Detailed Mechanics & System/Operational Flow' (or equivalent)."),
        (r'^#\s+(Specifications|Invariants|Rules|Governance|Key Characteristics).*$', 
         "Missing required section '# Specifications, Invariants & Governance' (or equivalent)."),
        (r'^#\s+References\s*$', "Missing required section '# References' in body."),
        (r'^#\s+Related\s+Concepts\s*$', "Missing required section '# Related Concepts' in body.")
    ]
    
    for pattern, msg in mandatory_sections:
        if not re.search(pattern, content, re.MULTILINE | re.IGNORECASE):
            errors.append(msg)
            
    # Information Depth Validation: Prevent shallow stubs
    body_content = re.sub(r'^---\s*\n.*?\n---\s*\n', '', content, flags=re.DOTALL).strip()
    words = body_content.split()
    if len(words) < 100:
        errors.append(f"Content is too brief ({len(words)} words). Minimum depth threshold is 100 words per concept file.")
        
    return errors

def validate_index_md(filepath, is_root):
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
    except OSError as e:
        return [f"Failed to read file due to I/O error: {e}"]

    errors = []
    has_frontmatter = content.startswith('---')
    if has_frontmatter:
        if not is_root:
            errors.append("Non-root index.md must NOT contain YAML frontmatter.")
        else:
            data, err = validate_yaml_frontmatter(content, filepath)
            if err:
                errors.append(err)
            elif 'okf_version' not in data:
                errors.append("Root index.md frontmatter must declare 'okf_version'.")
            elif str(data['okf_version']) not in ("0.1", "0.2"):
                errors.append(f"Root index.md declares unsupported version '{data.get('okf_version')}', expected '0.2' or '0.1'.")
    else:
        if is_root:
            errors.append("Root index.md must contain YAML frontmatter declaring 'okf_version: \"0.2\"'.")
            
    # Check if markdown links point to existing files
    curr = os.path.abspath(filepath)
    root_bundle = None
    while curr and curr != '/' and curr != os.path.dirname(curr):
        idx_p = os.path.join(curr, 'index.md')
        if os.path.exists(idx_p):
            try:
                with open(idx_p, 'r', encoding='utf-8') as f_idx:
                    if 'okf_version' in f_idx.read(500):
                        root_bundle = curr
                        break
            except Exception:
                pass
        curr = os.path.dirname(curr)
    if not root_bundle:
        root_bundle = os.getcwd()

    lines = content.split('\n')
    link_pattern = re.compile(r'\[.*?\]\((/concepts/[^\)]+\.md)\)')
    for idx, line in enumerate(lines):
        if line.strip().startswith('*') or line.strip().startswith('-'):
            if '[' in line and '](' not in line:
                errors.append(f"Line {idx+1}: List item contains incomplete link markdown.")
        
        matches = link_pattern.findall(line)
        for link_path in matches:
            abs_target = os.path.join(root_bundle, link_path.lstrip('/'))
            if not os.path.exists(abs_target):
                errors.append(f"Line {idx+1}: Broken link '{link_path}' points to non-existent file.")
                
    return errors

def validate_log_md(filepath):
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
    except OSError as e:
        return [f"Failed to read file due to I/O error: {e}"]

    errors = []
    if content.startswith('---'):
        errors.append("log.md must NOT contain YAML frontmatter.")
        
    lines = content.split('\n')
    date_heading_pattern = re.compile(r'^##\s+(\d{4}-\d{2}-\d{2})')
    for idx, line in enumerate(lines):
        if line.startswith('## '):
            match = date_heading_pattern.match(line)
            if not match:
                errors.append(f"Line {idx+1}: Log heading must be a valid ISO 8601 date (## YYYY-MM-DD), found '{line}'.")
                
    return errors

def main():
    if len(sys.argv) > 1:
        bundle_dir = sys.argv[1]
    else:
        cwd = os.getcwd()
        bundle_dir = None
        
        cwd_idx = os.path.join(cwd, 'index.md')
        if os.path.exists(cwd_idx):
            with open(cwd_idx, 'r', encoding='utf-8') as f:
                head = f.read(500)
                if 'okf_version' in head:
                    bundle_dir = cwd
        
        if not bundle_dir:
            try:
                for item in os.listdir(cwd):
                    item_path = os.path.join(cwd, item)
                    if os.path.isdir(item_path) and not item.startswith('.'):
                        idx_path = os.path.join(item_path, 'index.md')
                        if os.path.exists(idx_path):
                            with open(idx_path, 'r', encoding='utf-8') as f:
                                head = f.read(500)
                                if 'okf_version' in head:
                                    bundle_dir = item_path
                                    break
            except Exception:
                pass
                
        if not bundle_dir:
            bundle_dir = cwd

    bundle_dir = os.path.abspath(bundle_dir)
    print(f"Validating OKF bundle at: {bundle_dir}\n")

    if not os.path.exists(bundle_dir):
        print(f"Error: Bundle directory '{bundle_dir}' does not exist.")
        sys.exit(1)
        
    total_files = 0
    total_errors = 0
    
    for root, dirs, files in os.walk(bundle_dir):
        dirs[:] = [d for d in dirs if not d.startswith('.') and d not in ('data', 'workspace_mount', 'seaweedfs')]
        
        for file in files:
            if not file.endswith('.md'):
                continue
                
            filepath = os.path.join(root, file)
            rel_path = os.path.relpath(filepath, bundle_dir)
            total_files += 1
            
            is_root = (root == bundle_dir)
            file_errors = []
            
            if file == 'index.md':
                file_errors = validate_index_md(filepath, is_root)
            elif file == 'log.md':
                file_errors = validate_log_md(filepath)
            else:
                file_errors = validate_concept(filepath)
                
            if file_errors:
                print(f"FAIL: {rel_path}")
                for err in file_errors:
                    print(f"  - {err}")
                total_errors += len(file_errors)
            else:
                print(f"OK:   {rel_path}")
                
    print("\n" + "="*40)
    print(f"Validation summary: Checked {total_files} files. Found {total_errors} errors.")
    print("="*40)
    
    if total_errors > 0:
        sys.exit(1)
    else:
        sys.exit(0)

if __name__ == '__main__':
    main()
