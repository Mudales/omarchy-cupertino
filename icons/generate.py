"""Draws the Cupertino icon set: macOS-style tiles for Omarchy's own apps and for
things without a logo. Apps with a logo of their own are left out on purpose, so
they show their original icon. The glyphs come from Omarchy's papercraft set."""
import re,os,glob,zlib
OWN=set("""folio plain omaview omawrite omacalc omacut omasnap hype signed monologue cliamp disktree cups printer
application-x-executable omarchy omarchy-agent omarchy-browser omarchy-terminal foot omarchy-game-vibes imv mpv btop
LimineSnapperSync flowtunes fantasi cards checkmate rawmakase""".split())
SRC="/usr/share/omarchy/icons/papercraft"; DST=os.path.join(os.path.dirname(os.path.abspath(__file__)),"set")
os.makedirs(DST,exist_ok=True)
P=dict(blue=("#7cc0ff","#2f6bf0"),sky=("#9be3ff","#2a9be0"),indigo=("#a3a6ff","#5a55e0"),purple=("#d3a5ff","#8a4be6"),
 pink=("#ffb0d0","#ee5a94"),red=("#ff9d94","#ea4848"),orange=("#ffc98a","#f4812e"),yellow=("#ffe28c","#f2ac25"),
 green=("#9cecac","#2eb560"),teal=("#8eeadd","#1fa3a0"),graphite=("#6b7690","#2a3247"),black=("#4b546b","#151a28"))
M={}
def s(c,n):
    for x in n.split(): M[x]=c
s("blue","folio vscode signal-desktop 1password bitwarden zoom microsoft-word microsoft-outlook microsoft-onedrive libreoffice-writer tailscale docker dropbox omaview org.gnome.DiskUtility chromium")
s("sky","x omasnap telegram microsoft-edge libreoffice-startcenter google-messages localsend helix kdenlive moonlight")
s("indigo","omarchy-discord microsoft-teams omarchy-agent perplexity lmstudio-bin zed omarchy")
s("purple","obsidian omawrite gvim omacut twitch herdr-app herdr com.obsproject.Studio hermes-desktop")
s("pink","cliamp flowtunes fantasi omarchy-game-vibes google-photos")
s("red","youtube netflix microsoft-powerpoint libreoffice-impress org.gnome.Papers wechat-x basecamp")
s("orange","brave-desktop brave-origin firefox sublime-text omarchy-agent-claude claude-desktop zen-browser omacalc cups hype")
s("yellow","plain google-maps libreoffice-draw disktree imv signed")
s("green","whatsapp omarchy-spotify spotify-client wechat google-contacts microsoft-excel libreoffice-calc nvim btop com.nvidia.geforcenow xbox-cloud-gaming minecraft-launcher google-chrome")
s("teal","omarchy-browser chatgpt slack mpv windows")
s("graphite","omarchy-terminal foot Alacritty kitty com.mitchellh.ghostty application-x-executable printer steam")
s("black","omarchy-agent-codex co.anysphere.cursor t3code")
ks=["blue","indigo","teal","purple","orange","sky","pink","green"]
def qt(x):
    # Qt reads #rrggbbaa as #aarrggbb, so alpha goes in its own attribute.
    def tag(m):
        g=m.group(0)
        for a in ("fill","stroke"):
            h=re.search(r'\b'+a+r'="(#[0-9a-f]{6})([0-9a-f]{2})"',g)
            if not h: continue
            al=int(h.group(2),16)/255
            o=re.search(r'\s'+a+r'-opacity="([^"]+)"',g)
            if o: al*=float(o.group(1)); g=g.replace(o.group(0),"")
            g=re.sub(r'\b'+a+r'="#[0-9a-f]{8}"',f'{a}="{h.group(1)}" {a}-opacity="{al:.2f}"',g)
        return g
    return re.sub(r"<[a-zA-Z][^>]*>",tag,x)
def body(t):
    t=re.sub(r"<\?xml.*?\?>|<!--.*?-->|<title>.*?</title>|<desc>.*?</desc>","",t,flags=re.S)
    vb=re.search(r'viewBox="([^"]+)"',t).group(1)
    t=re.search(r"<svg[^>]*>(.*)</svg>",t,re.S).group(1)
    t=re.sub(r'fill="\{\{ icon_shadow \}\}"','fill="#0a103029"',t)
    t=re.sub(r'stroke="\{\{ icon_shadow \}\}"','stroke="#0a103029"',t)
    for k,v in dict(icon_main="#ffffff",icon_main_end="#e4ecff",icon_shadow="#26304d",icon_mark="#fff3d6",icon_paper="DEEP",
      icon_body="#ffffff22",icon_edge="#ffffff55",icon_ink="#33405f",icon_red="#ff8b8b",icon_orange="#ffb48a").items():
        t=re.sub(r"\{\{\s*"+k+r"\s*\}\}",v,t)
    return vb,t
n=0
for f in sorted(glob.glob(SRC+"/*.svg.tpl")):
    name=os.path.basename(f)[:-8]; raw=open(f).read()
    if name.endswith("-logo"): open(f"{DST}/{name}.svg.tpl","w").write(raw); continue
    if name not in OWN and not name.startswith(("omarchy-agent-","omarchy-models-")): continue
    c=M.get(name) or ks[zlib.crc32(name.encode())%len(ks)]
    a,b=P[c]; vb,t=body(raw)
    t=t.replace("DEEP",b)
    t=re.sub(r"\{\{\s*(\w+)\s*\}\}","#ffffff",t)
    out=f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="512" height="512" viewBox="0 0 512 512">
<defs>
<linearGradient id="gBase" x1="0" y1="0" x2="0" y2="1"><stop stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>
<linearGradient id="gGloss" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fff" stop-opacity=".55"/><stop offset="1" stop-color="#fff" stop-opacity=".06"/></linearGradient>
<linearGradient id="gRim" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fff" stop-opacity=".9"/><stop offset=".45" stop-color="#fff" stop-opacity=".15"/><stop offset="1" stop-color="#fff" stop-opacity=".45"/></linearGradient>
<radialGradient id="gGlow" cx=".5" cy="1.05" r=".7"><stop stop-color="#fff" stop-opacity=".38"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
</defs>
<rect x="34" y="44" width="444" height="444" rx="112" fill="#050a1c" opacity=".14"/>
<rect x="36" y="38" width="440" height="444" rx="110" fill="#050a1c" opacity=".16"/>
<rect x="36" y="32" width="440" height="440" rx="110" fill="url(#gBase)"/>
<rect x="36" y="32" width="440" height="440" rx="110" fill="url(#gGlow)"/>
<g transform="translate(90 86) scale({332/float(vb.split()[2])})">{t}</g>
<path d="M36 222V142A110 110 0 0 1 146 32H366A110 110 0 0 1 476 142V222Q256 282 36 222Z" fill="url(#gGloss)" opacity=".6"/>
<rect x="40" y="36" width="432" height="432" rx="106" fill="none" stroke="url(#gRim)" stroke-width="7"/>
</svg>'''
    open(f"{DST}/{name}.svg","w").write(qt(out)); n+=1
print(n)

def put(name,svg):
    open(f"{DST}/{name}.svg","w").write('<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">'+svg+"</svg>")

# Files: a whole folder, no tile.
put("folio",'''<defs>
<linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#57b4f5"/><stop offset="1" stop-color="#2f8fe0"/></linearGradient>
<linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#a5e0ff"/><stop offset=".5" stop-color="#6cc4fb"/><stop offset="1" stop-color="#43a6f2"/></linearGradient></defs>
<rect x="40" y="140" width="432" height="312" rx="40" fill="#04102a" opacity=".16"/>
<path d="M40 118Q40 78 80 78H182Q202 78 216 92L236 112Q246 120 260 120H432Q472 120 472 160V380H40Z" fill="url(#a)"/>
<rect x="72" y="146" width="368" height="150" rx="18" fill="#ffffff" opacity=".92"/>
<path d="M40 222Q40 182 80 182H432Q472 182 472 222V394Q472 434 432 434H80Q40 434 40 394Z" fill="url(#b)"/>
<path d="M44 224Q44 186 82 186H430Q468 186 468 224" fill="none" stroke="#ffffff" stroke-opacity=".75" stroke-width="7"/>''')

TERM='''<defs>
<linearGradient id="r" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#f4f6fa"/><stop offset="1" stop-color="#9aa3b5"/></linearGradient>
<linearGradient id="k" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#3a4050"/><stop offset=".5" stop-color="#1b1f2a"/><stop offset="1" stop-color="#0c0e15"/></linearGradient></defs>
<rect x="36" y="42" width="440" height="440" rx="106" fill="#04102a" opacity=".18"/>
<rect x="36" y="32" width="440" height="440" rx="106" fill="url(#r)"/>
<rect x="56" y="52" width="400" height="400" rx="88" fill="url(#k)"/>
<path d="M124 158L206 226L124 294" fill="none" stroke="#ffffff" stroke-width="36" stroke-linecap="round" stroke-linejoin="round"/>
<rect x="232" y="284" width="130" height="32" rx="16" fill="#8ff0a8"/>'''
put("omarchy-terminal",TERM); put("foot",TERM)

put("omarchy-game-vibes",'''<defs>
<linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#ff9ecb"/><stop offset=".5" stop-color="#b06bf5"/><stop offset="1" stop-color="#5a6cf5"/></linearGradient>
<linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#ffffff"/><stop offset="1" stop-color="#dfe4f7"/></linearGradient></defs>
<rect x="36" y="42" width="440" height="440" rx="106" fill="#04102a" opacity=".18"/>
<rect x="36" y="32" width="440" height="440" rx="106" fill="url(#g)"/>
<rect x="40" y="36" width="432" height="432" rx="102" fill="none" stroke="#ffffff" stroke-opacity=".45" stroke-width="6"/>
<path d="M176 168H336C392 168 414 238 418 296C421 344 376 362 346 326L326 302H186L166 326C136 362 91 344 94 296C98 238 120 168 176 168Z" fill="url(#w)"/>
<path d="M188 204V268M156 236H220" stroke="#7a5cf0" stroke-width="22" stroke-linecap="round"/>
<circle cx="318" cy="252" r="15" fill="#ee5a94"/><circle cx="350" cy="220" r="15" fill="#2f8fe0"/>''')
