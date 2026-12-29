Review frame: `pos-tahan-bill-light.png` (light, 1440×900; `Tahan Bill` dialog).

**Spacing**
- Modal 280×220px at x=580..860, y=342..562, 20px radius, ~24px padding.
- Title, single 48px field (`Nama bill`), actions right (`Batal`, `Simpan` 38px) at y~498; ~24px between field and actions.
- 280px width is very narrow for desktop.

**Typography**
- Title 20–22px w500/600; field text 15px; floating label 11px; action labels 14px w600.
- Focused field has cursor + drop ping; fine. `Bill #1` default value is good.

**Contrast**
- Text passes; focused border 2px green strong; white on green 10.0:1; muted labels pass.
- Unfocused state not shown; border token 1.34:1 would be faint.

**Fix next**
Widen to 360–400px to match other POS dialogs; keep 24px padding, 16px between title/field, 20px before actions; make buttons 40px tall; add 13px helper (`Nama ini akan tampil di daftar Bill Terbuka`) if helpful, and ensure 12px label above input once filled.
