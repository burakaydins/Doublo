#!/usr/bin/env python3
"""String Catalog kontrolü (belge Bölüm 11): her metin 11 dilde var mı, yer tutucular aynı mı.

Kullanım: python3 scripts/check_strings.py
"""
import json
import re
import sys
from pathlib import Path

LANGS = ["en", "tr", "zh-Hans", "zh-Hant", "ja", "ko", "de", "es", "it", "fr", "pt-BR"]
ROOT = Path(__file__).resolve().parent.parent
CATALOGS = [ROOT / "Doublo/Resources/Localizable.xcstrings", ROOT / "Doublo/Resources/InfoPlist.xcstrings"]
SPEC = re.compile(r"%(?:(\d+)\$)?(lld|ld|d|@|f|\.\d+f)")


def specifiers(text):
    """Yer tutucuları sıralarıyla döndürür: konumlu (%2$@) olanlar numarasıyla, diğerleri sırayla."""
    found = []
    for index, match in enumerate(SPEC.finditer(text), start=1):
        found.append((int(match.group(1) or index), match.group(2)))
    return sorted(found)


def values(entry):
    """Bir dilin bütün değerleri (çoğul biçimleri dahil)."""
    if "stringUnit" in entry:
        yield entry["stringUnit"].get("value", "")
    for group in entry.get("variations", {}).values():
        for variant in group.values():
            yield from values(variant)


def main():
    problems = []
    for catalog in CATALOGS:
        strings = json.loads(catalog.read_text())["strings"]
        for key, item in strings.items():
            locs = item.get("localizations", {})
            reference = None
            for lang in LANGS:
                if lang not in locs:
                    problems.append(f"{catalog.name}: '{key}' {lang} eksik")
                    continue
                for value in values(locs[lang]):
                    if not value.strip():
                        problems.append(f"{catalog.name}: '{key}' {lang} boş")
                    specs = specifiers(value)
                    if reference is None:
                        reference = specs
                    elif specs != reference and not (lang != "en" and set(specs) == set(reference)):
                        problems.append(f"{catalog.name}: '{key}' {lang} yer tutucu farklı: {value}")
    for line in problems:
        print(line)
    print(f"{len(problems)} sorun")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
