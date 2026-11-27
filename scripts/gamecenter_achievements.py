#!/usr/bin/env python3
"""Game Center başarımlarını App Store Connect API ile tanımlar (store/game-center.md).

Her başarım için: oluşturur (varsa atlar), puan / gizli değil / bir kez kazanılır ayarlarını yapar,
İngilizce ve Türkçe metinleri ekler, her dile store/game-center/achievements/<ad>.png görselini yükler.
Tekrar çalıştırmak güvenlidir: var olanı yeniden oluşturmaz, eksik olanı tamamlar.

Kullanım (anahtar bilgileri ortam değişkenlerinden okunur, dosyaya yazılmaz):
    export ASC_KEY_ID=XXXXXXXXXX
    export ASC_ISSUER_ID=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
    export ASC_KEY_PATH=~/Downloads/AuthKey_XXXXXXXXXX.p8
    python3 scripts/gamecenter_achievements.py --dry-run   # sadece listeyi gösterir
    python3 scripts/gamecenter_achievements.py

Ek paket gerekmez: imza için macOS'taki `openssl` kullanılır.
"""
import base64
import json
import os
import re
import ssl
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path

APP_ID = "6839987007"
API = "https://api.appstoreconnect.apple.com/v1"
ROOT = Path(__file__).resolve().parent.parent
DOC = ROOT / "store" / "game-center.md"
IMAGES = ROOT / "store" / "game-center" / "achievements"
# python.org kurulumunda sertifika listesi gelmeyebilir; macOS'un kendi listesini kullan.
SSL = ssl.create_default_context(cafile="/etc/ssl/cert.pem" if Path("/etc/ssl/cert.pem").exists() else None)


# --- store/game-center.md tablolarını oku ---------------------------------------------------

def load_achievements():
    rows, texts = {}, {}
    for line in DOC.read_text(encoding="utf-8").splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) == 6 and cells[1].startswith("`com.burakaydin.doublo.ach."):
            num = int(cells[0])
            rows[num] = {
                "id": cells[1].strip("`"),
                "ref": cells[2],
                "points": int(cells[4]),
                "image": cells[5].strip("`"),
            }
        elif len(cells) == 3 and re.fullmatch(r"\d+", cells[0]) and cells[1].count(" / ") == 2:
            en = [p.strip() for p in cells[1].split(" / ")]
            tr = [p.strip() for p in cells[2].split(" / ")]
            texts[int(cells[0])] = {"en-US": en, "tr": tr}
    items = []
    for num in sorted(rows):
        if num not in texts:
            sys.exit(f"#{num} için metin yok ({DOC})")
        item = dict(rows[num], texts=texts[num])
        if not (IMAGES / item["image"]).exists():
            sys.exit(f"Görsel yok: {IMAGES / item['image']}")
        items.append(item)
    total = sum(i["points"] for i in items)
    if total > 1000:
        sys.exit(f"Toplam puan {total} > 1000")
    return items


# --- API -----------------------------------------------------------------------------------

def b64url(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def der_to_raw(der):
    """openssl'in DER imzasını JWT'nin istediği 64 baytlık r||s biçimine çevirir."""
    assert der[0] == 0x30
    idx = 2 if der[1] < 0x80 else 2 + (der[1] & 0x7F)
    parts = []
    for _ in range(2):
        assert der[idx] == 0x02
        length = der[idx + 1]
        value = der[idx + 2: idx + 2 + length]
        parts.append(value.lstrip(b"\x00").rjust(32, b"\x00"))
        idx += 2 + length
    return parts[0] + parts[1]


def make_token():
    key_id = os.environ.get("ASC_KEY_ID")
    issuer = os.environ.get("ASC_ISSUER_ID")
    key_path = os.path.expanduser(os.environ.get("ASC_KEY_PATH", ""))
    if not (key_id and issuer and key_path and Path(key_path).exists()):
        sys.exit("ASC_KEY_ID, ASC_ISSUER_ID ve ASC_KEY_PATH (.p8 dosyası) ayarlanmalı.")
    now = int(time.time())
    header = b64url(json.dumps({"alg": "ES256", "kid": key_id, "typ": "JWT"}).encode())
    payload = b64url(json.dumps({"iss": issuer, "iat": now, "exp": now + 1100,
                                 "aud": "appstoreconnect-v1"}).encode())
    signing_input = f"{header}.{payload}".encode()
    with tempfile.NamedTemporaryFile() as tmp:
        tmp.write(signing_input)
        tmp.flush()
        der = subprocess.run(["openssl", "dgst", "-sha256", "-sign", key_path, tmp.name],
                             check=True, capture_output=True).stdout
    return f"{header}.{payload}.{b64url(der_to_raw(der))}"


class Client:
    def __init__(self):
        self.token, self.made = make_token(), time.time()

    def call(self, method, path, body=None):
        if time.time() - self.made > 900:
            self.token, self.made = make_token(), time.time()
        url = path if path.startswith("http") else API + path
        data = json.dumps(body).encode() if body is not None else None
        req = urllib.request.Request(url, data=data, method=method, headers={
            "Authorization": f"Bearer {self.token}", "Content-Type": "application/json"})
        for attempt in range(5):
            try:
                with urllib.request.urlopen(req, timeout=60, context=SSL) as resp:
                    raw = resp.read()
                    return json.loads(raw) if raw else {}
            except urllib.error.HTTPError as err:
                text = err.read().decode(errors="replace")
                if err.code == 429 or err.code >= 500:
                    time.sleep(3 * (attempt + 1))
                    continue
                sys.exit(f"{method} {path} -> {err.code}\n{text}")
        sys.exit(f"{method} {path}: tekrar denemeler başarısız")

    def all(self, path):
        out, url = [], path
        while url:
            page = self.call("GET", url)
            out += page.get("data", [])
            url = page.get("links", {}).get("next")
        return out


def upload_image(api, loc_id, path):
    data = path.read_bytes()
    created = api.call("POST", "/gameCenterAchievementImages", {"data": {
        "type": "gameCenterAchievementImages",
        "attributes": {"fileName": path.name, "fileSize": len(data)},
        "relationships": {"gameCenterAchievementLocalization": {
            "data": {"type": "gameCenterAchievementLocalizations", "id": loc_id}}}}})
    image = created["data"]
    for op in image["attributes"]["uploadOperations"]:
        chunk = data[op["offset"]: op["offset"] + op["length"]]
        headers = {h["name"]: h["value"] for h in op.get("requestHeaders", [])}
        req = urllib.request.Request(op["url"], data=chunk, method=op["method"], headers=headers)
        urllib.request.urlopen(req, timeout=120, context=SSL).read()
    api.call("PATCH", f"/gameCenterAchievementImages/{image['id']}", {"data": {
        "type": "gameCenterAchievementImages", "id": image["id"], "attributes": {"uploaded": True}}})


def main():
    items = load_achievements()
    print(f"{len(items)} başarım, toplam {sum(i['points'] for i in items)} puan")
    if "--dry-run" in sys.argv:
        for i in items:
            print(f"  {i['points']:>3}  {i['id']:<45} {i['texts']['en-US'][0]} / {i['texts']['tr'][0]}  [{i['image']}]")
        return

    api = Client()
    detail = api.call("GET", f"/apps/{APP_ID}/gameCenterDetail")["data"]["id"]
    existing = {a["attributes"]["vendorIdentifier"]: a
                for a in api.all(f"/gameCenterDetails/{detail}/gameCenterAchievements?limit=200")}

    for item in items:
        attrs = {"referenceName": item["ref"], "points": item["points"],
                 "showBeforeEarned": True, "repeatable": False}
        ach = existing.get(item["id"])
        if ach:
            api.call("PATCH", f"/gameCenterAchievements/{ach['id']}", {"data": {
                "type": "gameCenterAchievements", "id": ach["id"], "attributes": attrs}})
            ach_id, state = ach["id"], "güncellendi"
        else:
            ach_id = api.call("POST", "/gameCenterAchievements", {"data": {
                "type": "gameCenterAchievements",
                "attributes": dict(attrs, vendorIdentifier=item["id"]),
                "relationships": {"gameCenterDetail": {
                    "data": {"type": "gameCenterDetails", "id": detail}}}}})["data"]["id"]
            state = "oluşturuldu"

        locs = {l["attributes"]["locale"]: l
                for l in api.all(f"/gameCenterAchievements/{ach_id}/localizations?limit=50")}
        notes = []
        for locale, (title, before, after) in item["texts"].items():
            loc_attrs = {"name": title, "beforeEarnedDescription": before, "afterEarnedDescription": after}
            loc = locs.get(locale)
            if loc:
                api.call("PATCH", f"/gameCenterAchievementLocalizations/{loc['id']}", {"data": {
                    "type": "gameCenterAchievementLocalizations", "id": loc["id"], "attributes": loc_attrs}})
                loc_id = loc["id"]
            else:
                loc_id = api.call("POST", "/gameCenterAchievementLocalizations", {"data": {
                    "type": "gameCenterAchievementLocalizations",
                    "attributes": dict(loc_attrs, locale=locale),
                    "relationships": {"gameCenterAchievement": {
                        "data": {"type": "gameCenterAchievements", "id": ach_id}}}}})["data"]["id"]
            has_image = api.call("GET", f"/gameCenterAchievementLocalizations/{loc_id}/gameCenterAchievementImage").get("data")
            if not has_image:
                upload_image(api, loc_id, IMAGES / item["image"])
                notes.append(f"{locale}+görsel")
            else:
                notes.append(locale)
        print(f"  {item['id'].split('.')[-1]:<18} {state}: {', '.join(notes)}")
    print("Bitti.")


if __name__ == "__main__":
    main()
