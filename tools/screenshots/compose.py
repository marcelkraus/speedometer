# Sets each screen under its caption on 1206 × 2622, the 6.3-inch display App Store Connect asks for, and lays the set out: compose.py <work dir> de|en <out dir>
import html
import os
import pathlib
import shutil
import subprocess
import sys

work, language, target = sys.argv[1:4]

# In App Store order, each caption as its two lines.
CAPTIONS = {
    'de': [
        ('1-speed', ('Wie schnell bin ich? –', 'und wo genau?')),
        ('2-units', ('km/h, mph, Knoten –', 'ein Wisch genügt')),
        ('3-rowing', ('Auch im Ruderboot –', 'in min./500m')),
        ('4-dark', ('Ohne Werbung –', 'ohne Tracking')),
    ],
    'en': [
        ('1-speed', ('How fast am I?—', 'and where exactly?')),
        ('2-units', ('km/h, mph, knots—', 'just one swipe away')),
        ('3-rowing', ('Rowing, too—', 'in min./500m')),
        ('4-dark', ('No ads—', 'no tracking')),
    ],
}
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
WIDTH, HEIGHT = 1206, 2622

final = os.path.join(work, 'final', language)
listing = os.path.join(target, 'iPhone', language.upper())
os.makedirs(final, exist_ok=True)
os.makedirs(listing, exist_ok=True)
for number, (name, lines) in enumerate(CAPTIONS[language], start=1):
    caption = '<br>'.join(html.escape(line) for line in lines)
    screen = pathlib.Path(work, 'raw', language, f'{name}.png').as_uri()
    page = os.path.join(final, f'{name}.html')
    with open(page, 'w') as out:
        # The gradient runs between the light and the dark variant of the Pear theme's color.
        out.write(f'''<!doctype html><meta charset="utf-8"><style>
html, body {{ margin: 0; width: {WIDTH}px; height: {HEIGHT}px; overflow: hidden }}
body {{ background: linear-gradient(170deg, #039192 0%, #026C6D 100%); font-family: -apple-system, system-ui, sans-serif; display: flex; flex-direction: column; align-items: center }}
h1 {{ color: #fff; font-size: 88px; font-weight: 700; line-height: 1.1; letter-spacing: -1px; text-align: center; margin: 137px 55px 0; white-space: nowrap }}
img {{ width: 914px; margin-top: 91px; border-radius: 77px; box-shadow: 0 37px 82px rgba(1, 40, 41, .5); border: 9px solid #1c1c1e }}
</style><body><h1>{caption}</h1><img src="{screen}"></body>''')
    image = os.path.join(final, f'{name}.png')
    subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1', f'--window-size={WIDTH},{HEIGHT}', f'--screenshot={image}', pathlib.Path(page).as_uri()], capture_output=True, check=True)
    shutil.copy(image, os.path.join(listing, f'{number}.png'))

print(listing)
