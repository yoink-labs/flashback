"""Frame build/shots/{iphone,ipad}/*.png into the App Store images in this folder.
Needs macOS (SF Rounded), Pillow, and Chrome or Playwright's headless Chromium (or set CHROME)."""
import subprocess,os,glob,concurrent.futures as cf
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.dirname(os.path.dirname(HERE))
R=os.path.join(ROOT,"build/shots"); OUT=os.environ.get("OUT",HERE); TMP=os.path.join(ROOT,"build/compose"); os.makedirs(TMP,exist_ok=True)
HS=os.environ.get("CHROME") or (sorted(glob.glob(os.path.expanduser("~/Library/Caches/ms-playwright/chromium_headless_shell-*/*/chrome-headless-shell"))) or ["/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"])[-1]
S=[("01-reveal","storeReveal","Whose camera<br>roll is it?","#FF4F64","#fff"),
("02-bunch","storeLobby","Get dealt your<br>own photos","#FFE066","#0E0D12"),
("03-results","storeResults","Guess fast,<br>score big","#2EE5C5","#0E0D12"),
("04-zoom","storeZoom","Zoomed in.<br>Good luck.","#7C8CFF","#0E0D12"),
("05-podium","storePodium","Win the<br>bragging rights","#FFB547","#0E0D12"),
("06-home","home","Pick a name<br>and play","#FF7AD9","#0E0D12")]
def html(dev,shot,cap,bg,fg):
    ph=dev=="iphone"; W,H=(1320,2868) if ph else (2752,2064)
    if not ph: cap=cap.replace("<br>"," ")
    sw=1060 if ph else 2230; b=26 if ph else 34; rad=150 if ph else 62
    fs=150 if ph else 150; top=170 if ph else 92; gap=100 if ph else 74
    return W,H,f'''<!doctype html><meta charset=utf8><style>@font-face{{font-family:R;src:url(file:///System/Library/Fonts/SFNSRounded.ttf);font-weight:100 900}}
*{{margin:0;box-sizing:border-box}}body{{width:{W}px;height:{H}px;background:{bg};overflow:hidden;font-family:R;text-align:center}}
h1{{padding-top:{top}px;color:{fg};font-size:{fs}px;font-weight:900;line-height:1.02;letter-spacing:-.02em;margin-bottom:{gap}px}}
.d{{width:{sw+2*b}px;margin:0 auto;padding:{b}px;background:#050507;border-radius:{rad+b}px;box-shadow:0 50px 110px rgba(0,0,0,.38),0 0 0 4px #2b2a31}}
img{{display:block;width:{sw}px;border-radius:{rad}px}}</style><h1>{cap}</h1><div class=d><img src="file://{R.replace(' ','%20')}/{dev}/{shot}.png"></div>'''
def go(a):
    dev,(n,shot,cap,bg,fg)=a; W,H,h=html(dev,shot,cap,bg,fg); os.makedirs(f"{OUT}/{dev}",exist_ok=True)
    p=f"{TMP}/{dev}-{n}.html"; o=f"{OUT}/{dev}/{n}.png"; open(p,"w").write(h)
    subprocess.run([HS,"--headless","--hide-scrollbars","--allow-file-access-from-files","--force-device-scale-factor=1",f"--window-size={W},{H}",f"--screenshot={o}","file://"+p.replace(" ","%20")],stderr=subprocess.DEVNULL,timeout=60)
    from PIL import Image
    i=Image.open(o).convert("RGB"); assert i.size==(W,H),i.size; i.save(o); return o
with cf.ThreadPoolExecutor(4) as p: print(len(list(p.map(go,[(d,s) for d in("iphone","ipad") for s in S]))))
