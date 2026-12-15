"""Render the base salary app mark and Arabic splash screen as crisp PNG/ICO assets."""
from pathlib import Path
import base64
import subprocess
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets' / 'images' / 'base_salary'
OUT.mkdir(parents=True, exist_ok=True)
EDGE = Path(r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe')
font_path = ROOT / 'assets/fonts/Cairo-Bold.ttf'
font_data = base64.b64encode(font_path.read_bytes()).decode('ascii')

# Flat blue and gold mark inspired by the existing app: a streamlined railcar
# climbing above salary steps. All Arabic labels are shaped by Chromium/Cairo.
mark = '''<g id="mark">
 <g fill="#47759d" stroke="#244d70" stroke-width="9" stroke-linejoin="round">
  <path d="M205 615h62v-66h-62z"/><path d="M331 615v-115q0-12 12-12h63q12 0 12 12v115z"/>
  <path d="M462 615V420q0-13 13-13h64q13 0 13 13v195z"/><path d="M594 615V340q0-14 14-14h64q14 0 14 14v275z"/>
 </g>
 <g fill="#c4a35f"><path d="M215 604v-39h42v39z"/><path d="M348 604V500h53v104z"/><path d="M480 604V419h53v185z"/><path d="M612 604V339h53v265z"/></g>
 <path d="M178 623H727" stroke="#234f73" stroke-width="12" stroke-linecap="square"/>
 <!-- two rising rails -->
 <path d="m189 530 564-282M189 563l564-282" fill="none" stroke="#244f73" stroke-width="13"/>
 <path d="m190 546 563-282" fill="none" stroke="#c4a35f" stroke-width="7"/>
 <!-- rear carriage -->
 <path d="M216 486V441q0-14 12-23l125-83v118L216 516z" fill="#47759d" stroke="#244f73" stroke-width="10" stroke-linejoin="round"/>
 <path d="m238 436 35-24v33l-35 22zm56-37 37-25v34l-37 25z" fill="#f8fbfd" stroke="#f8fbfd" stroke-width="4"/>
 <path d="M354 451V335q0-17 15-27l207-132q30-19 65-13l82 16q30 6 43 33l25 51q9 19-10 29L369 469q-15 8-15-18z" fill="#47759d" stroke="#244f73" stroke-width="11" stroke-linejoin="round"/>
 <!-- streamlined nose -->
 <path d="m640 167 71 14q24 5 35 28l22 45-94 47-68-31-4-67z" fill="#244f73" stroke="#244f73" stroke-width="6"/>
 <path d="m666 179 42 9q15 4 23 19l8 15-57 26-28-17z" fill="#f8fbfd" stroke="#f8fbfd" stroke-width="4"/>
 <path d="m717 252 40-18 10 21-41 21z" fill="#f1d48f" stroke="#f1d48f" stroke-width="3"/>
 <!-- windows -->
 <path d="m385 317 54-35v41l-54 35zm79-51 54-35v41l-54 35zm78-51 48-31v41l-48 31z" fill="#f8fbfd" stroke="#f8fbfd" stroke-width="4"/>
 <!-- signature gold waist stripe -->
 <path d="m367 430 358-180 12 21-370 186z" fill="#c4a35f" stroke="#c4a35f" stroke-width="3"/>
 <!-- upward arrow accent -->
 <path d="m782 200 48-56m-3 2 1 35m2-35-35 7" fill="none" stroke="#c4a35f" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/>
 <path d="m746 296 60-65m-5 0 38 1m-38-1 2 39" fill="none" stroke="#244f73" stroke-width="11" stroke-linecap="round" stroke-linejoin="round"/>
</g>'''

font = f"<style>@font-face{{font-family:Cairo;src:url(data:font/ttf;base64,{font_data});font-weight:700}}</style>"
logo_svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">{font}<rect width="1024" height="1024" fill="#fff"/>{mark}<g text-anchor="middle" direction="rtl" unicode-bidi="plaintext" font-family="Cairo" font-weight="700" fill="#244f73"><text x="512" y="755" font-size="64" word-spacing="-.4em">تطبيق المرتب المجرد</text><text x="512" y="834" font-size="59" word-spacing="-.4em">سكك حديد مصر</text></g></svg>'''
icon_svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="145 130 730 535"><rect x="145" y="130" width="730" height="535" fill="#fff"/>{mark}</svg>'''
splash_svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="900" viewBox="0 0 1600 900">{font}<rect width="1600" height="900" fill="#fff"/><svg x="350" y="8" width="900" height="780" viewBox="80 100 850 730" preserveAspectRatio="xMidYMid meet">{mark}</svg><g text-anchor="middle" direction="rtl" unicode-bidi="plaintext" font-family="Cairo" font-weight="700" fill="#244f73"><text x="800" y="700" font-size="68" word-spacing="-.4em">تطبيق المرتب المجرد</text><text x="800" y="780" font-size="60" word-spacing="-.4em">سكك حديد مصر</text></g></svg>'''

for name, content in [('base_salary_logo.svg', logo_svg), ('base_salary_icon.svg', icon_svg), ('base_salary_splash.svg', splash_svg)]:
    (OUT / name).write_text(content, encoding='utf-8')

def render(svg_name, png_name, width, height):
    target = OUT / png_name
    subprocess.run([str(EDGE), '--headless', '--disable-gpu', '--no-sandbox', '--allow-file-access-from-files',
                    '--hide-scrollbars', f'--window-size={width},{height}', f'--screenshot={target}',
                    (OUT / svg_name).as_uri()], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

render('base_salary_icon.svg', 'base_salary_icon.png', 1024, 1024)
render('base_salary_logo.svg', 'base_salary_logo.png', 1024, 1024)
render('base_salary_splash.svg', 'base_salary_splash.png', 1600, 900)
Image.open(OUT / 'base_salary_icon.png').convert('RGBA').save(
    OUT / 'base_salary_icon.ico', sizes=[(16,16),(32,32),(48,48),(64,64),(128,128),(256,256)])
print('Rendered base salary logo, app icon and splash.')
