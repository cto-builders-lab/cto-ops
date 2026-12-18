---
name: bangla-text
description: Handle Bangla (Bengali) text correctly in apps, search, AI prompts and data pipelines. Covers Unicode normalization, conjuncts and the hasanta, zero-width joiners, Bangla and ASCII digits, dates and currency (BDT, Taka, lakh and crore grouping), sorting, search that matches both scripts, Banglish (Bangla typed in Latin letters), fonts and rendering, and SMS length. Use whenever an app, form, report, chatbot, voice bot or database stores, searches, shows or sends Bangla, or when Bangla text looks broken, fails to match, sorts wrong or splits mid-letter.
---

# bangla-text

## Store and compare

- Store UTF-8 everywhere. Postgres `UTF8` encoding, MySQL `utf8mb4`.
- **Normalize to NFC** before saving, comparing or hashing. The same word can arrive as different code point sequences (for example a vowel sign typed as one code point or as two). Without NFC, equal names do not match.
  - JS: `s.normalize('NFC')`. Python: `unicodedata.normalize('NFC', s)`. Dart: normalize on the server, or with a Unicode normalization library.
- Strip zero-width characters only where they carry no meaning. U+200C (ZWNJ) and U+200D (ZWJ) can change how a conjunct renders. Remove them for search keys, keep them in display text.
- Never cut strings by byte or by UTF-16 unit. Cut by grapheme cluster (`Intl.Segmenter` in JS, the `grapheme` or `regex` `\X` in Python) so a letter and its vowel sign or hasanta stay together.

## Digits, numbers, money, dates

- Bangla digits ০১২৩৪৫৬৭৮৯ are U+09E6 to U+09EF. Convert to ASCII before parsing phone numbers, amounts, OTPs and IDs. Accept both in every input.
- Show numbers the way the audience expects: lakh and crore grouping (১২,৩৪,৫৬৭) for Bangla UI, `Intl.NumberFormat('bn-BD')` does this.
- Currency: BDT, symbol ৳. Store money as integer paisa (minor units), never floats.
- Dates: `Intl.DateTimeFormat('bn-BD')`. The Bangla calendar (Bangabda) is separate: only show it when asked.
- Phone numbers: normalize to E.164 `+8801XXXXXXXXX`. Accept `01...`, `8801...`, `+8801...` and Bangla digits.

## Search

- Build a search key: NFC, strip ZWJ and ZWNJ, map Bangla digits to ASCII, lower-case the Latin part.
- Match both scripts when users type Banglish ("dhaka" for ঢাকা). Keep a transliteration column, or use a curated map for names of places, products and people. Plain phonetic rules give wrong matches for names.
- Postgres: `pg_trgm` on the search key works for Bangla. Default full-text configs do not stem Bangla.

## Sorting

- Default byte sort is wrong. Use ICU collation: Postgres `COLLATE "bn-BD-x-icu"`, JS `Intl.Collator('bn')`, Python `PyICU`.

## Fonts and rendering

- Ship a Bangla font that shapes conjuncts well (Noto Sans Bengali, Hind Siliguri, Noto Serif Bengali). Set it in the font stack, do not rely on the device.
- PDFs: embed the font. Some PDF libraries do not shape Bangla. Render through a browser engine (Chromium print) when in doubt and check conjuncts by eye.
- Line height needs room above and below for vowel signs: use at least 1.5.

## SMS and messaging

- Bangla forces UCS-2 encoding: 70 characters per SMS, 67 per part when split. English-only is 160. Keep OTP and alert texts short, or send English for cost.

## AI and voice

- State the language and script in prompts ("Reply in Bangla script" or "Reply in English"). Mixed input is common: detect script per message.
- Normalize model output to NFC before saving or comparing.
- For speech, give numbers, dates and money as words or with a clear locale so they are read correctly.

## Quick checks

```
Same name saved twice? -> compare NFC forms
Phone with Bangla digits rejected? -> digit map before validation
Search misses a name? -> search key and Banglish map
Broken conjuncts in PDF? -> font embedding and shaping
SMS bill doubled? -> UCS-2 length
```
