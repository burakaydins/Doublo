#!/usr/bin/env python3
"""store/site/*.md → yayınlanacak HTML sayfaları (GitHub Pages: burakaydins/doublo-site).

Kullanım: python3 store/site/build.py <çıktı klasörü>
Markdown'ın sadece bu sayfalarda kullanılan kısmı çevrilir: başlık, kalın, liste, bağlantı, italik.
"""
import html
import re
import sys
from pathlib import Path

SITE = Path(__file__).resolve().parent
PAGES = {"privacy.md": "privacy.html", "support.md": "support.html"}

STYLE = """
:root { --bg: #fff8ef; --ink: #2a1420; --muted: #6b5a63; --accent: #3567f5; --card: #ffffff; }
@media (prefers-color-scheme: dark) { :root { --bg: #17131f; --ink: #f4eef2; --muted: #b8aab3; --accent: #8fb0ff; --card: #221c2c; } }
* { box-sizing: border-box; }
body { margin: 0; background: var(--bg); color: var(--ink); font: 17px/1.6 -apple-system, BlinkMacSystemFont, "SF Pro Rounded", "Segoe UI", sans-serif; }
main { max-width: 720px; margin: 0 auto; padding: 32px 20px 64px; }
header { display: flex; align-items: center; gap: 14px; margin-bottom: 8px; }
header img { width: 56px; height: 56px; border-radius: 13px; }
h1 { font-size: 26px; line-height: 1.25; margin: 0; }
h2 { font-size: 20px; margin: 36px 0 8px; padding-top: 20px; border-top: 1px solid color-mix(in srgb, var(--muted) 30%, transparent); }
p, li { color: var(--ink); }
em { color: var(--muted); }
a { color: var(--accent); }
ul { padding-left: 22px; }
nav { margin-top: 40px; font-size: 15px; color: var(--muted); }
"""


def inline(text):
    text = html.escape(text, quote=False)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(r"(?<![\w*])_(.+?)_(?!\w)", r"<em>\1</em>", text)
    text = re.sub(r"(https?://[^\s<]+)", r'<a href="\1">\1</a>', text)
    text = re.sub(r"([\w.+-]+@[\w-]+\.[\w.]+)", r'<a href="mailto:\1">\1</a>', text)
    return text


def convert(markdown):
    out, in_list, title, in_tr = [], False, "", False
    for line in markdown.splitlines():
        if line.startswith("- "):
            if not in_list:
                out.append("<ul>")
                in_list = True
            out.append(f"<li>{inline(line[2:])}</li>")
            continue
        if in_list:
            out.append("</ul>")
            in_list = False
        if line.startswith("# "):
            title = line[2:].strip()
            out.append(f'<header><img src="icon.png" alt="" width="56" height="56"><h1>{inline(title)}</h1></header>')
        elif line.startswith("## "):
            # Sayfa İngilizce (lang="en"); Türkçe bölüm kendi dil etiketini taşır (ekran okuyucu telaffuzu).
            if in_tr:
                out.append("</section>")
            in_tr = line[3:].strip() == "Türkçe"
            if in_tr:
                out.append('<section lang="tr">')
            out.append(f"<h2>{inline(line[3:])}</h2>")
        elif line.strip():
            out.append(f"<p>{inline(line)}</p>")
    if in_list:
        out.append("</ul>")
    if in_tr:
        out.append("</section>")
    return title, "\n".join(out)


def page(title, body):
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<link rel="icon" href="icon.png">
<style>{STYLE}</style>
</head>
<body><main>
{body}
<nav><a href="privacy.html">Privacy Policy / Gizlilik</a> · <a href="support.html">Support / Destek</a></nav>
</main></body>
</html>
"""


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else SITE / "out"
    out.mkdir(parents=True, exist_ok=True)
    for source, target in PAGES.items():
        title, body = convert((SITE / source).read_text(encoding="utf-8"))
        (out / target).write_text(page(title, body), encoding="utf-8")
    (out / "index.html").write_text(page("Double It: Doublo", convert(
        "# Double It: Doublo\n\nA cozy merge puzzle with cute characters. / Sevimli karakterlerle keyifli bir birleştirme bulmacası."
    )[1]), encoding="utf-8")
    print(f"{len(PAGES) + 1} sayfa → {out}")


if __name__ == "__main__":
    main()
