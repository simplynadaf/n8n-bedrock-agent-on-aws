"""Render the README cover + section banners from brand.html (Playwright, 2x). Run: python3 docs/render.py"""
from pathlib import Path
from urllib.parse import urlencode
from playwright.sync_api import sync_playwright
HERE = Path(__file__).resolve().parent
OUT = HERE.parent / "images"; (OUT / "banners").mkdir(parents=True, exist_ok=True)
BANNERS = [
    ("what",     "01", "What It Does",         "An AI agent on the n8n canvas, with Amazon Nova Pro as its brain",   "no OpenAI key",       "pink"),
    ("live",     "02", "See It Live",          "Real screenshots from the recorded build, nothing mocked",           "0.57 to 0.79 s",      "green"),
    ("arch",     "03", "How It Works",         "Three nodes in n8n, one IAM user, one Bedrock call per message",      "us-east-1",           "navy"),
    ("start",    "04", "Getting Started",      "Self-host n8n, create the IAM user, build the agent, tear down",      "about 20 min",        "orange"),
    ("iam",      "05", "Least Privilege IAM",  "Invoke from the start, three list actions to fill the model list",    "5 actions",           "pink"),
    ("debug",    "06", "Troubleshooting",      "The errors people hit, and the fix for each one",                     "No data? read this",  "orange"),
    ("faq",      "07", "FAQ",                  "Keys, regions, model access, and where this goes next",               "quick answers",       "navy"),
    ("series",   "08", "Video, Article and Series", "Watch the build, read the write up, follow the n8n on AWS series", "episode 3",       "green"),
]
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={"width": 1280, "height": 640}, device_scale_factor=2)
    pg.goto(f"file://{HERE}/brand.html?w=cover"); pg.wait_for_timeout(600)
    pg.locator("#cover").screenshot(path=str(OUT / "cover.png"))
    pg.set_viewport_size({"width": 1280, "height": 150})
    for slug, n, t, s, g, c in BANNERS:
        pg.goto(f"file://{HERE}/brand.html?" + urlencode({"w": "banner", "n": n, "t": t, "s": s, "g": g, "c": c})); pg.wait_for_timeout(300)
        pg.locator("#banner").screenshot(path=str(OUT / "banners" / f"{n}-{slug}.png"))
    b.close()
print("rendered", OUT)
