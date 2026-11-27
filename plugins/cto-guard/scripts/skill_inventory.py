#!/usr/bin/env python3
"""List every SKILL.md under the given roots. Read-only.

Usage: inventory.py <root> [<root> ...]
Prints a table and a list of duplicate skill names.
"""
import collections
import datetime
import os
import re
import sys

SKIP = {"node_modules", ".git", "__pycache__", "dist", "build"}


def frontmatter(text):
    m = re.match(r"^---\n(.*?)\n---", text, re.S)
    return m.group(1) if m else ""


def field(fm, key):
    m = re.search(r"^" + re.escape(key) + r":\s*(.*)$", fm, re.M)
    return m.group(1).strip().strip('"').strip("'") if m else ""


def main(roots):
    rows = []
    for root in roots:
        root = os.path.abspath(os.path.expanduser(root))
        for d, dirs, files in os.walk(root):
            dirs[:] = [x for x in dirs if x not in SKIP]
            if "SKILL.md" not in files:
                continue
            p = os.path.join(d, "SKILL.md")
            try:
                text = open(p, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            fm = frontmatter(text)
            name = field(fm, "name") or os.path.basename(d)
            desc = field(fm, "description")
            scripts = os.path.isdir(os.path.join(d, "scripts"))
            hooks = "hooks:" in fm
            manual = field(fm, "disable-model-invocation").lower() == "true"
            mtime = datetime.date.fromtimestamp(os.path.getmtime(p)).isoformat()
            rows.append((name, p.replace(os.path.expanduser("~"), "~"), text.count("\n") + 1,
                         len(desc), scripts, hooks, manual, mtime))
    rows.sort(key=lambda r: (r[0], r[1]))
    print(f"{'name':28} {'lines':>5} {'desc':>4} {'scr':3} {'hk':2} {'man':3} {'changed':10} path")
    for r in rows:
        print(f"{r[0][:28]:28} {r[2]:5d} {r[3]:4d} {'y' if r[4] else '-':3} {'y' if r[5] else '-':2} "
              f"{'y' if r[6] else '-':3} {r[7]:10} {r[1]}")
    dup = collections.Counter(r[0] for r in rows)
    dups = [n for n, c in dup.items() if c > 1]
    print(f"\n{len(rows)} skills. Duplicate names: {', '.join(sorted(dups)) or 'none'}")
    long_ = [r[0] for r in rows if r[2] > 500]
    print(f"Over 500 lines: {', '.join(long_) or 'none'}")
    short = [r[0] for r in rows if r[3] < 80]
    print(f"Short descriptions (<80 chars): {', '.join(short) or 'none'}")


if __name__ == "__main__":
    main(sys.argv[1:] or ["."])
