# adhd-mod

**Claude Code ve Codex CLI cevaplarını ADHD dostu yapar: önce sonuç, kısa madde, mümkünse şema.**

Bir kez kurarsın. Her yeni oturumda, her klasörde kendiliğinden açılır. Ayrıca çağırman gerekmez.

Aynı soru, iki oturum (gerçek test, kısaltılmış):

```
Önce (uzun)                          Sonra (adhd-mod)
─────────────────────────────        ──────────────────────────────
# nginx 502 Nedenleri                **502 = arkadaki uygulama cevap vermiyor**
502, nginx'in upstream sunucudan     - Uygulama durmuş olabilir
geçersiz veya hiç yanıt alamadığı    - Port / socket yanlış olabilir
anlamına gelir. Sorun genellikle     - Zaman aşımı ya da aşırı yük
... (32 satır, 7 başlık)             [İstemci] ──> [nginx] ──X──> [Uygulama]
                                     Logları birlikte inceleyelim mi?
```

---

## Ne yapar?

- **İlk satır sonuç.** Ne oldu, ne yapmalı, tek cümlede.
- **3-5 kısa madde.** Paragraf yok, cümle en fazla 15 kelime.
- **ASCII şema.** Akış, mimari ya da karşılaştırma varsa terminalde çizer.
- **Kalın** yalnız anahtar kelimelerde. Durum işaretleri: ✅ ❌ ⏳ ⚠️
- **Sonda tek soru.** Soru yağmuru yok.
- **"Detaylı anlat" dersen** bile en fazla ~20 satır yazar, sonra "devam edeyim mi?" diye sorar.

Kuralların tamamı: [`skill/adhd-mod/SKILL.md`](skill/adhd-mod/SKILL.md)

---

## Neden kancayla yükleniyor?

Normalde bir skill yalnız **çağrılınca** yüklenir. Bu yüzden "her zaman açık" olmaz.
adhd-mod üç katmanla bunu çözer:

```
Yeni oturum (hangi klasör olursa)
   │
   ├─> 1. Global kural dosyası   CLAUDE.md / AGENTS.md  → her oturumda okunur
   ├─> 2. SessionStart kancası   SKILL.md'nin TAMAMI    → açılış, devam, sıkıştırma
   └─> 3. UserPromptSubmit       tek satır hatırlatma   → her mesajda
            │
            ▼
   Uzun sohbette bile kural unutulmaz ✅
```

---

## Kurulum

macOS / Linux, `python3` gerekir.

```sh
git clone https://github.com/chakallstr/adhd-mod.git
cd adhd-mod
./install.sh claude     # yalnız Claude Code
./install.sh codex      # yalnız Codex CLI
./install.sh hepsi      # ikisi birden
```

Kurulum:
- Ayar dosyalarını önce **yedekler** (`*.yedek-adhd-TARİH`).
- İki kez çalıştırılırsa tekrar eklemez.
- Senin mevcut kurallarına ve kancalarına dokunmaz, yanına ekler.

### Nereye ne kurulur?

| | Claude Code | Codex CLI |
|---|---|---|
| Skill | `~/.claude/skills/adhd-mod/` | `~/.codex/skills/adhd-mod/` |
| Global kural | `~/.claude/CLAUDE.md` | `~/.codex/AGENTS.md` |
| Kancalar | `~/.claude/settings.json` | `~/.codex/hooks.json` |

### ⚠️ Codex için tek ek adım

Codex yeni kancaları **onaylanmadan çalıştırmaz** (güvenlik özelliği).
Kurduktan sonra bir kez:

1. `codex` aç
2. `/hooks` yaz
3. `adhd-mod.sh` geçen iki kancayı **trust** et

Onaylamazsan da `AGENTS.md` kuralı çalışır. Kanca, uzun sohbette kuralı tazeler.

---

## Çalıştığını nasıl görürüm?

Yeni bir oturum aç ve sor:

```sh
claude -p "nginx 502 hatası neden olur?"
codex exec "nginx 502 hatası neden olur?"
```

İlk satırda sonuç, altında kısa maddeler görmelisin.

Kendi testimiz (Aralık 2026):

```
Claude Code: 11 yeni oturum, 4 klasör, 3 turlu sohbet   → 11/11 ✅
Codex CLI:   kanca onaylı, araçsız bağlam testi         → skill tam yüklü ✅
Codex CLI:   kanca onaysız, yalnız AGENTS.md            → biçim doğru ✅
Kurulum kapalı (karşılaştırma)                          → 32 satır, ADHD yok
```

---

## Kendine göre ayarla

`skill/adhd-mod/SKILL.md` düz metindir. Satır sınırı, emoji, dil gibi kuralları değiştir.
Sonra `./install.sh` komutunu tekrar çalıştır.

## Kaldırma

```sh
./uninstall.sh claude   # ya da codex / hepsi
```

Yalnız adhd-mod'un eklediklerini siler. Diğer ayarların kalır.

---

## Kurallar nereden geliyor?

- [W3C – Keep Text Succinct](https://www.w3.org/WAI/WCAG2/supplemental/patterns/o3p05-succinct-text/): önce amaç, kısa parçalar, liste
- [British Dyslexia Association](https://www.bdadyslexia.org.uk/advice/educators/teaching-for-neurodiversity/creating-dyslexia-friendly-resources): sade dil, çift olumsuz yok
- [UF CITT – Neurodivergent-Friendly Formatting](https://citt.it.ufl.edu/resources/artificial-intelligence/ai-prompts/prompt-library/items/neurodivergent-friendly-formatting-guide.html)
- [St Andrews – Designing for users with ADHD](https://digitalcommunications.wp.st-andrews.ac.uk/2025/02/12/designing-for-users-with-adhd/)

Bu bir tıbbi araç değil. Yalnız yazı biçimini değiştirir.

---

## English (short)

**adhd-mod** makes Claude Code and Codex CLI answer in an ADHD-friendly way: result first, short bullets, ASCII diagrams, one question at the end.
It is loaded in **every session automatically** through a global rules file plus `SessionStart` and `UserPromptSubmit` hooks, so you never have to invoke the skill.
Install: `./install.sh claude | codex | hepsi` (Codex: trust the hooks once via `/hooks`). Uninstall: `./uninstall.sh`.
The rules are written in Turkish; the model still answers in your language.

## Lisans

[MIT](LICENSE) © 2026 YapayZekaLab
