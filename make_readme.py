#!/usr/bin/env python3
"""Turns README.md into one HTML page that looks like it does on GitHub.
Uses GitHub's own converter, so it needs the `gh` tool and a network connection."""
import base64, pathlib, subprocess, sys

root = pathlib.Path(__file__).parent
body = subprocess.run(["gh", "api", "markdown", "-f", "mode=markdown", "-F", f"text=@{root / 'README.md'}"],
                      check=True, capture_output=True, text=True).stdout
# The page travels alone, so the screenshot goes inside it.
picture = base64.b64encode((root / "docs/ngee-works.png").read_bytes()).decode()
body = body.replace('href="docs/ngee-works.png"', 'href="#"')
body = body.replace('src="docs/ngee-works.png"', f'src="data:image/png;base64,{picture}"')
style = """body{font:16px/1.5 -apple-system,sans-serif;max-width:850px;margin:40px auto;padding:0 20px;color:#1f2328}
h1,h2{border-bottom:1px solid #d1d9e0;padding-bottom:.3em}img{max-width:100%}
table{border-collapse:collapse}th,td{border:1px solid #d1d9e0;padding:6px 13px}
pre{background:#f6f8fa;padding:16px;line-height:1.25;overflow:auto}
code{font-family:Menlo,monospace;font-size:85%}a{color:#0969da}"""
pathlib.Path(sys.argv[1]).write_text(
    f'<!DOCTYPE html>\n<meta charset="utf-8">\n<title>ngee Works</title>\n<style>{style}</style>\n{body}')
