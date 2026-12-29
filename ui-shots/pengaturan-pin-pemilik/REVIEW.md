Review frame: `pengaturan-pin-pemilik-light.png` (light, 1440×900; `Buat PIN Pemilik` dialog).

**Spacing**
- Modal 314×317px at x=563..877, y=292..609, ~24px padding; title to helper ~12px; two PIN fields ~52px tall with 8px gap; actions right at y562 with ~24px top margin.
- Content width ~266px; adequate for PIN entry but narrow relative to desktop dialogs.

**Typography**
- Title 22px w500/600; helper 12px muted; floating labels 11–12px; PIN dots large; buttons 14px w600 (`Batal` text, `Simpan PIN` filled 88×40px).
- 11–12px helper/label small; input label overlaps border as expected.

**Contrast**
- Text passes; white on green 10.0:1; focused border 2px `#014D2F` high contrast; unfocused field border 1.34:1 faint.
- Dots/label muted passes.

**Fix next**
Widen to 380–400px with 24px padding; helper 13px, labels 12–13px; keep 48–52px fields and 12px gap; set 16px between helper and first field and 20px before actions; make buttons 40px height. Clarify minimum 4 digits and error state inline (no visible validation state in frame).
