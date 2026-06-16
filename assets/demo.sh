#!/usr/bin/env bash
# ledger'in README gif'i için betikli demosu (assets/demo.tape ile VHS üzerinden render edilir).
# Çıktı, ledger'in gerçek oturum-başı durum-toplama brifingini yansıtır.
set -u

ACCENT=$'\033[38;2;79;182;163m'
GREEN=$'\033[38;2;126;200;140m'
DIM=$'\033[38;2;140;140;150m'
BOLD=$'\033[1;38;2;236;236;241m'
WHITE=$'\033[38;2;210;210;218m'
R=$'\033[0m'

p() { printf '%b\n' "$1"; sleep "${2:-0.16}"; }

sleep 0.3
p "${DIM}yeni oturum — ledger kendi kendine çalışır${R}" 0.5
echo
p "${ACCENT}▌${R} ${BOLD}ledger${R} ${DIM}·${R} ${WHITE}son durumu topluyor${R}" 0.4
echo
p "  ${DIM}son oturum${R}    ${WHITE}2s önce — GitHub'a bir eklenti yayımlandı, v1.0.0${R}"
p "  ${DIM}devam eden${R}    ${WHITE}beceri repolarında README demo gif'leri${R}"
p "  ${DIM}açık karar${R}    ${WHITE}terminal-gif aracı → VHS'te karar kılındı${R}"
echo
p "  ${GREEN}✓${R} ${BOLD}canlı dosyalar${R}   ${WHITE}PROJECT.md · DECISIONS.md · STATE.md${R}  ${DIM}güncel${R}"
p "  ${GREEN}✓${R} ${BOLD}panel${R}            ${WHITE}.claude/state.html${R}  ${DIM}yeniden üretildi${R}"
p "  ${GREEN}✓${R} ${BOLD}devir teslim${R}     ${WHITE}compact + oturum sonunda otomatik${R}"
echo
sleep 0.3
p "  ${ACCENT}►${R} ${BOLD}tam kaldığın yerden devam ediyor${R}" 0.6
echo
sleep 1.2
