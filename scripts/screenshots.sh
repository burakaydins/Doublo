#!/bin/zsh
# Mağaza ekran görüntüleri (belge M9). Simülatörde uygulamayı örnek sahnelerle (ScreenshotMode) açar,
# her dil ve sahne için ham görüntü alır, sonra store/compose_screenshots.py ile başlıklı görsellere çevirir.
# Kullanım: scripts/screenshots.sh [dil ...]   (boşsa 11 dil)
set -euo pipefail
cd "$(dirname "$0")/.."
DEVICE="iPhone 17 Pro Max"   # 6,9" (1320 x 2868), App Store'un istediği büyük iPhone boyutu
BUNDLE="com.burakaydin.doublo"
if (( $# )); then LANGS=("$@"); else LANGS=(en-US tr de-DE es-ES fr-FR it pt-BR ja ko zh-Hans zh-Hant); fi
# sahne:dünya:dosya
SCENES=(game:fruit:01 map:fruit:02 game:space:03 album:fruit:04 tasks:fruit:05 gift:fruit:06)

xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE" -b >/dev/null
xcodebuild -project Doublo.xcodeproj -scheme Doublo -destination "platform=iOS Simulator,name=$DEVICE" \
  -derivedDataPath build-sim build -quiet
xcrun simctl install "$DEVICE" build-sim/Build/Products/Debug-iphonesimulator/Doublo.app
xcrun simctl status_bar "$DEVICE" override --time "9:41" --batteryState charged --batteryLevel 100 \
  --cellularBars 4 --wifiBars 3 --dataNetwork wifi

# Isınma: kurulumdan sonraki ilk açılış yavaş (doku önbelleği), görüntüye girmesin.
xcrun simctl launch "$DEVICE" "$BUNDLE" -screenshot game -screenshotWorld fruit >/dev/null
sleep 12

for lang in $LANGS; do
  # App Store dil kodu → iOS dil/bölge
  case $lang in
    en-US) apple=en; locale=en_US ;; de-DE) apple=de; locale=de_DE ;; es-ES) apple=es; locale=es_ES ;;
    fr-FR) apple=fr; locale=fr_FR ;; it) apple=it; locale=it_IT ;; pt-BR) apple=pt-BR; locale=pt_BR ;;
    ja) apple=ja; locale=ja_JP ;; ko) apple=ko; locale=ko_KR ;; zh-Hans) apple=zh-Hans; locale=zh_CN ;;
    zh-Hant) apple=zh-Hant; locale=zh_TW ;; tr) apple=tr; locale=tr_TR ;; *) echo "bilinmeyen dil $lang"; exit 1 ;;
  esac
  mkdir -p "store/screenshots/raw/$lang"
  for item in $SCENES; do
    scene=${item%%:*}; rest=${item#*:}; world=${rest%%:*}; file=${rest#*:}
    xcrun simctl terminate "$DEVICE" "$BUNDLE" 2>/dev/null || true
    xcrun simctl launch "$DEVICE" "$BUNDLE" -AppleLanguages "($apple)" -AppleLocale "$locale" \
      -screenshot "$scene" -screenshotWorld "$world" >/dev/null
    sleep 9
    shot="store/screenshots/raw/$lang/$file.png"
    xcrun simctl io "$DEVICE" screenshot "$shot" >/dev/null 2>&1
    # Ekran henüz çizilmediyse (ilk açılışlar yavaş) görüntü düz renk çıkar: bekleyip yeniden al.
    for retry in 1 2 3; do
      python3 -c "import sys;from PIL import Image,ImageStat;i=Image.open(sys.argv[1]).convert('L');w,h=i.size;sys.exit(0 if ImageStat.Stat(i.crop((0,h*15//100,w,h*85//100))).stddev[0]>5 else 1)" "$shot" && break
      echo "$lang $file boş, yeniden ($retry)"
      sleep 6
      xcrun simctl io "$DEVICE" screenshot "$shot" >/dev/null 2>&1
    done
    echo "$lang $file $scene"
  done
done
xcrun simctl terminate "$DEVICE" "$BUNDLE" 2>/dev/null || true
xcrun simctl status_bar "$DEVICE" clear
python3 store/compose_screenshots.py
