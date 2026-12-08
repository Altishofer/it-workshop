"""Checks the course content: run with  python3 tests/test_course.py"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "course" / "docs"
SECTIONS = ["## Videos", "## Goals", "## Exercise", "## Planned failure", "## CV words"]
errors = []

pages = sorted((DOCS / "sessions").glob("*.md"))
numbers = [p.name[:2] for p in pages]
if numbers != [f"{n:02d}" for n in range(1, 11)]:
    errors.append(f"expected session pages 01..10, found {numbers}")

for page in pages:
    text = page.read_text()
    headings = [line.strip() for line in text.splitlines() if line.startswith("## ")]
    if headings != SECTIONS:
        errors.append(f"{page.name}: sections {headings}, expected {SECTIONS}")
    card = re.search(r"\(\.\./cards/([^)]+)\)", text)
    if not card or not (DOCS / "cards" / card.group(1)).exists():
        errors.append(f"{page.name}: no link to an existing CV words card")
    if not (ROOT / "course" / "facilitator" / f"{page.name[:2]}.md").exists():
        errors.append(f"{page.name}: facilitator notes missing")

for card in sorted((DOCS / "cards").glob("*.md")):
    if "| Word |" not in card.read_text():
        errors.append(f"{card.name}: no words table")

videos = (DOCS / "videos.md").read_text()
rows = [line for line in videos.splitlines() if line.startswith("| ") and "youtube.com" in line]
if not rows or any(not line.rstrip().endswith(("unverified |", "approved |")) for line in rows):
    errors.append("videos.md: every video needs the status unverified or approved")

for concept in ["login", "architecture-styles", "security", "kubernetes"]:
    if not (DOCS / "concepts" / f"{concept}.md").exists():
        errors.append(f"concept card {concept}.md missing")
for page in ["index", "pre-course", "videos", "glossary", "map"]:
    if not (DOCS / f"{page}.md").exists():
        errors.append(f"{page}.md missing")

if errors:
    print("\n".join(f"FAIL: {e}" for e in errors))
    sys.exit(1)
print(f"course: {len(pages)} session pages with all five sections, cards and facilitator notes")
