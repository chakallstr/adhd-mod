#!/bin/sh
# adhd-mod kaldırma — kullanım: ./uninstall.sh claude | codex | hepsi
set -e
HEDEF="${1:-hepsi}"
kaldir() { # $1 dizin  $2 talimat dosyası  $3 kanca json
  rm -rf "$1/skills/adhd-mod"; rm -f "$1/hooks/adhd-mod.sh"
  python3 - "$2" "$3" <<'PY'
import sys,os,re,json
md,js=sys.argv[1],sys.argv[2]
if os.path.exists(md):
    t=re.sub(r'\n*<!-- adhd-mod:basla -->.*?<!-- adhd-mod:bitir -->\n*','\n',open(md,encoding='utf-8').read(),flags=re.S)
    open(md,'w',encoding='utf-8').write(t.strip()+'\n' if t.strip() else '')
if os.path.exists(js):
    d=json.load(open(js))
    for olay,liste in list(d.get('hooks',{}).items()):
        for g in liste: g['hooks']=[x for x in g.get('hooks',[]) if 'adhd-mod.sh' not in x.get('command','')]
        d['hooks'][olay]=[g for g in liste if g['hooks']]
        if not d['hooks'][olay]: del d['hooks'][olay]
    json.dump(d,open(js,'w'),indent=2,ensure_ascii=False)
PY
  echo "✅ $1 temizlendi"
}
case "$HEDEF" in claude|hepsi) kaldir "$HOME/.claude" "$HOME/.claude/CLAUDE.md" "$HOME/.claude/settings.json";; esac
case "$HEDEF" in codex|hepsi)  kaldir "$HOME/.codex"  "$HOME/.codex/AGENTS.md"  "$HOME/.codex/hooks.json";; esac
