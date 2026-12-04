#!/bin/sh
# adhd-mod kurulumu — kullanım: ./install.sh claude | codex | hepsi
# Her şeyi yedekler, iki kez çalıştırılsa da tekrar eklemez.
set -e
HEDEF="${1:-hepsi}"
KAYNAK="$(cd "$(dirname "$0")" && pwd)"
ZAMAN="$(date +%Y%m%d-%H%M%S)"
command -v python3 >/dev/null || { echo "❌ python3 gerekli"; exit 1; }

kur() { # $1 = ~/.claude veya ~/.codex   $2 = kural dosyası   $3 = global talimat dosyası   $4 = kanca json
  D="$1"
  mkdir -p "$D/skills/adhd-mod" "$D/hooks"
  cp "$KAYNAK/skill/adhd-mod/SKILL.md" "$D/skills/adhd-mod/SKILL.md"
  cp "$KAYNAK/hooks/adhd-mod.sh" "$D/hooks/adhd-mod.sh"; chmod +x "$D/hooks/adhd-mod.sh"

  # 1) Global talimat dosyası (her oturum yüklenir) — işaretli blok, eskisi varsa değiştirilir
  [ -f "$3" ] && cp "$3" "$3.yedek-adhd-$ZAMAN"
  python3 - "$3" "$2" <<'PY'
import sys,os,re
hedef,blok=sys.argv[1],open(sys.argv[2],encoding='utf-8').read().strip()
t=open(hedef,encoding='utf-8').read() if os.path.exists(hedef) else ''
desen=re.compile(r'<!-- adhd-mod:basla -->.*?<!-- adhd-mod:bitir -->',re.S)
t=desen.sub(blok,t) if desen.search(t) else (t.rstrip()+'\n\n'+blok if t.strip() else blok)
open(hedef,'w',encoding='utf-8').write(t.strip()+'\n')
PY

  # 2) Kancalar: oturum açılışı (tam skill) + her mesaj (kısa hatırlatma)
  [ -f "$4" ] && cp "$4" "$4.yedek-adhd-$ZAMAN"
  python3 - "$4" "$D/hooks/adhd-mod.sh" <<'PY'
import sys,os,json
yol,kanca=sys.argv[1],sys.argv[2]
d=json.load(open(yol)) if os.path.exists(yol) and os.path.getsize(yol) else {}
h=d.setdefault('hooks',{})
for olay,komut in (('SessionStart',kanca+' --tam'),('UserPromptSubmit',kanca)):
    liste=h.setdefault(olay,[])
    if not any(x.get('command')==komut for g in liste for x in g.get('hooks',[])):
        liste.append({'hooks':[{'type':'command','command':komut,'timeout':5}]})
json.dump(d,open(yol,'w'),indent=2,ensure_ascii=False)
PY
  echo "✅ $D kuruldu (yedekler: *.yedek-adhd-$ZAMAN)"
}

case "$HEDEF" in
  claude|hepsi) kur "$HOME/.claude" "$KAYNAK/claude/KURAL.md" "$HOME/.claude/CLAUDE.md" "$HOME/.claude/settings.json";;
esac
case "$HEDEF" in
  codex|hepsi)  kur "$HOME/.codex"  "$KAYNAK/codex/KURAL.md"  "$HOME/.codex/AGENTS.md"  "$HOME/.codex/hooks.json";;
esac
case "$HEDEF" in claude|codex|hepsi) ;; *) echo "Kullanım: ./install.sh claude | codex | hepsi"; exit 1;; esac
echo "Yeni bir oturum aç, ilk cevapta fark görünür."
