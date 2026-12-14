#!/usr/bin/env python3
"""Convert the user guide Markdown to a single HTML file.

Used so the Windows installer can open a readable guide instead of raw
Markdown. Run from the repo root:

    python3 tools/md_to_html.py docs/PANDUAN_PENGGUNA.md docs/PANDUAN_PENGGUNA.html
"""

import html
import re
import sys


def inline(text: str) -> str:
    text = html.escape(text)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(r"`(.+?)`", r"<code>\1</code>", text)
    text = re.sub(r"<(.+?)>", r"&lt;\1&gt;", text)
    text = re.sub(r"\[(.+?)\]\((.+?)\)", r'<a href="\2">\1</a>', text)
    return text


def convert(markdown: str) -> str:
    lines = markdown.splitlines()
    out: list[str] = []
    in_list = False

    def close_list() -> None:
        nonlocal in_list
        if in_list:
            out.append("</ul>")
            in_list = False

    for line in lines:
        stripped = line.strip()
        if not stripped:
            close_list()
            continue
        if stripped == "---":
            close_list()
            out.append("<hr>")
            continue
        heading = re.match(r"^(#{1,4})\s+(.*)$", stripped)
        if heading:
            close_list()
            level = len(heading.group(1))
            out.append(f"<h{level}>{inline(heading.group(2))}</h{level}>")
            continue
        bullet = re.match(r"^[-*]\s+(.*)$", stripped)
        if bullet:
            if not in_list:
                out.append("<ul>")
                in_list = True
            out.append(f"<li>{inline(bullet.group(1))}</li>")
            continue
        numbered = re.match(r"^\d+\.\s+(.*)$", stripped)
        if numbered:
            if not in_list:
                out.append("<ul>")
                in_list = True
            out.append(f"<li>{inline(numbered.group(1))}</li>")
            continue
        close_list()
        out.append(f"<p>{inline(stripped)}</p>")
    close_list()

    body = "\n".join(out)
    return f"""<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Panduan Pengguna BonInv</title>
<style>
  body {{ font-family: Segoe UI, Arial, sans-serif; max-width: 760px;
         margin: 32px auto; padding: 0 20px; line-height: 1.55; color: #1f2937; }}
  h1 {{ color: #0f766e; }}
  h2 {{ margin-top: 28px; border-bottom: 1px solid #e5e7eb; padding-bottom: 4px; }}
  code {{ background: #f3f4f6; padding: 1px 4px; border-radius: 3px; }}
  li {{ margin: 3px 0; }}
</style>
</head>
<body>
{body}
</body>
</html>
"""


def main() -> None:
    if len(sys.argv) != 3:
        print(__doc__)
        raise SystemExit(1)
    with open(sys.argv[1], encoding="utf-8") as src:
        markdown = src.read()
    with open(sys.argv[2], "w", encoding="utf-8") as dst:
        dst.write(convert(markdown))
    print(f"wrote {sys.argv[2]}")


if __name__ == "__main__":
    main()
