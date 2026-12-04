#!/bin/sh
# adhd-mod kancası (Claude Code + Codex CLI)
#   --tam : SKILL.md'nin tamamını bağlama koyar (oturum açılışı / sıkıştırma sonrası)
#   (boş) : her mesajda tek satır hatırlatma
F="${ADHD_MOD_SKILL:-$(cd "$(dirname "$0")/.." && pwd)/skills/adhd-mod/SKILL.md}"
if [ "$1" = "--tam" ] && [ -f "$F" ]; then
  echo "ADHD MODU SKILL'İ OTOMATİK YÜKLENDİ — bu oturumdaki HER cevap için geçerli:"
  awk 'BEGIN{n=0} /^---$/ && n<2 {n++; next} n>=2' "$F"
else
  echo "ADHD MODU: ilk satır sonuç · 3-5 kısa madde · paragraf yok · mümkünse ASCII şema (kod bloğu) · sonda tek soru. Kurallar: $F"
fi
