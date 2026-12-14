# Doublo — Oyun Tasarım Belgesi

> **Durum:** Tasarım kararları tamamlandı. Kodlamaya hazır.
> **Son güncelleme:** 23 Kasım 2026 (M0: isim, alt başlık, paket kimliği kararları)
> **Platform:** iOS (iPhone öncelikli, iPad uyumlu)

Bu belge oyunun tek doğruluk kaynağıdır. Kod yazarken (Claude Code dahil) bir konuda karar gerekiyorsa önce bu belgeye bakılır. Belgede olmayan bir karar gerekiyorsa uydurulmaz. "Açık konular" bölümüne eklenir ve sorulur.

---

## 1. Özet

**Doublo**, 2048 mantığında bir birleştirme bulmacası. Fark şu: sayılar yerine sevimli karakterler var. Aynı iki karakter çarpışınca bir sonraki karaktere dönüşür. Kiraz + kiraz → çilek, çilek + çilek → üzüm... ve en sonunda taçlı karpuz.

Oyunda **20 farklı dünya** var: Meyve, Hayvan, Deniz, Uzay... Her dünyanın kendi 11 karakteri, kendine özel tahtası ve animasyonları var. Dünyaların kilidi sırayla, yıldız toplanarak açılır.

**Tek cümleyle:** *"2048'in bağımlılık yapan basitliği, premium emoji kalitesinde karakterler ve keşfedilecek dünyalar."*

---

## 2. Karar özeti

| Konu | Karar |
|---|---|
| İsim | App Store adı: **Double It: Doublo**. Ana ekranda ve kodda: **Doublo** (App Store Connect'te kontrol edilip ayrılacak) |
| Alt başlık | *Merge Puzzle Worlds* (dünya sayısı mağaza metinlerinde geçmez, sonradan dünya eklenecek) |
| Platform | Sadece iOS |
| Kategori | Oyun → Bulmaca (Puzzle). **Kids kategorisi değil** |
| Yaş derecesi | 4+ |
| Hedef kitle | Herkes. Aile dostu, yetişkine de hitap eder |
| Temel mekanik | 2048 kuralları, 4x4 tahta, sayı yerine karakter |
| Dünya sayısı | İlk sürümde 20. Sonraki güncellemelerde yeni dünyalar eklenir |
| İlerleme | Dünyalar sırayla açılır, yıldız sistemiyle |
| Tahta | Her dünyanın kendine özel görünümlü tahtası. Kurallar her dünyada aynı |
| Animasyon | 3 katman: canlı tahta, birleşme efekti, karakter animasyonları |
| Görsel stil | Yumuşak 3D (emoji kalitesi), sade yüzlü |
| Para modeli | Ödüllü reklam + kontrollü geçiş reklamı + reklamsız paket satın alma |
| Ek modlar | Günlük görev, günlük giriş hediyesi, koleksiyon albümü, Game Center |
| Diller | 11 dil (bkz. Bölüm 11) |
| Teknoloji | Swift, SwiftUI, SpriteKit |
| Görseller ve animasyon | Claude üretir (SVG, katmanlı). Animasyonlar kodla yapılır |

---

## 3. Oynanış

### 3.1 Temel kurallar
- Tahta **4x4**.
- Oyuncu dört yönden birine **kaydırır**. Bütün karakterler o yöne kayar.
- Aynı seviyedeki iki karakter çarpışırsa **birleşir** ve bir üst seviyedeki karakter olur.
- Bir hamlede bir karakter **sadece bir kez** birleşebilir (klasik 2048 kuralı).
- Oyun **2 karakterle** başlar (yeni karakter kuralıyla, rastgele hücrelere). Sayı yapılandırmada durur.
- Her geçerli hamleden sonra boş bir hücreye yeni karakter gelir:
  - %90 ihtimalle **Seviye 1**
  - %10 ihtimalle **Seviye 2**
- Hiçbir şey hareket etmezse hamle sayılmaz ve yeni karakter gelmez.
- **Oyun sonu:** Tahta dolu ve hiçbir birleşme mümkün değil.

### 3.2 Seviyeler
Her dünyada **11 seviye** var. Seviye N, 2048'deki 2^N karosuna denk gelir.

| Seviye | 2048 karşılığı | Puan (birleşince) |
|---|---|---|
| 1 | 2 | — (doğar) |
| 2 | 4 | 4 |
| 3 | 8 | 8 |
| 4 | 16 | 16 |
| 5 | 32 | 32 |
| 6 | 64 | 64 |
| 7 | 128 | 128 ⭐ |
| 8 | 256 | 256 |
| 9 | 512 | 512 ⭐⭐ |
| 10 | 1024 | 1024 |
| 11 | 2048 | 2048 ⭐⭐⭐ (taçlı karakter) |

**Puan:** Birleşme sonucu oluşan seviyenin 2048 karşılığı kadar puan eklenir (klasik 2048 ile aynı).

Seviye 11'e ulaşan oyuncu **"Devam et"** diyerek oynamaya devam edebilir. 11 + 11 birleşmez, son seviye budur.

### 3.3 Yıldız sistemi ve ilerleme
- Her dünyada **3 yıldız** var:
  - ⭐ Seviye 6'ya ulaş
  - ⭐⭐ Seviye 8'e ulaş
  - ⭐⭐⭐ Seviye 10'a ulaş
- **Taç:** Son seviye (11, taçlı karakter) yıldız değil, ayrı bir hedeftir. Oluşturulan dünyanın harita durağına taç işareti gelir (albümden okunur, ayrı kayıt yok). Altın tahta yıldızlara bağlı kalır.
- Yıldızlar kalıcıdır. Bir kere kazanılan yıldız kaybolmaz. Yıldızı kazandıran hamle geri alınsa bile yıldız kalır.
- **1 yıldız, sıradaki dünyanın kilidini açar.**
- Dünya 1 (Meyve) baştan açıktır.
- Toplam: 20 dünya × 3 yıldız = **60 yıldız** (ilk sürüm). Toplam kodda sabit değil, mevcut dünya sayısından hesaplanır.
- **Bütün yıldızları toplayan** (ilk sürümde 60) oyuncu özel bir ödül kazanır: **Altın tahta** (bütün dünyalarda kullanılabilen kozmetik tahta). Doublo Pro da açar; açılana kadar tahta seçicide kilitli ve koşuluyla görünür (Aralık 2026, kullanıcı kararı).
- Eşikler (6/8/10, kullanıcı kararı; önce 7/9/11) test sonuçlarına göre ayarlanabilir olmalı. Kodda sabit değil, yapılandırmada durmalı.

### 3.4 Kaybetme hissi (çocuk ve aile dostu)
- Ekranda "KAYBETTİN" yazmaz. Karakterler **endişeli yüz** yapar, ekranda "Tahta doldu!" yazar.
- Seçenekler: **Tekrar oyna**, **İkinci şans** (ödüllü reklam, bkz. Bölüm 8).
- Oyun sonu ekranında skor, en iyi skor ve o oyunda kazanılan yıldızlar gösterilir.

### 3.5 Güçlendiriciler
| Güçlendirici | Ne yapar | Nasıl kazanılır |
|---|---|---|
| **Geri al** | Son hamleyi iptal eder | Ödüllü reklam, günlük görev, giriş hediyesi |
| **İkinci şans** | Oyun bittiğinde en küçük 3 karakteri siler, oyun devam eder | Ödüllü reklam (oyun başına 1 kez) |

- **Geri al** sadece son hamleyi geri alır. Geri aldıktan sonra yeni bir hamle yapılmadan tekrar geri alınamaz. Tahta, skor ve rastgelelik durumu hamleden önceki haline döner.
- **İkinci şans** önce en düşük seviyedeki karakterleri siler. Aynı seviyede silinecek sayıdan fazla karakter varsa hangilerinin silineceği oyunun tohumlu rastgeleliğiyle seçilir. Kullanıldıktan sonra geri al hakkı o ana kadarki hamle için geçersiz olur.

Güçlendiriciler ilk sürümde **satın alınamaz**, sadece oyun içinde kazanılır. (Satın alınabilir güçlendirici paketleri daha sonraki bir güncellemenin konusu.)

### 3.6 Kontroller ve his
- Kaydırma: 20 pt'den uzun hareket kaydırma sayılır.
- Hamle animasyonu: ~110 ms kayma, ardından birleşme "pop" animasyonu.
- Animasyon sırasında gelen kaydırma **kuyruğa alınır** (en fazla 1). Hızlı oyuncu beklemez.
- Her birleşmede **haptik geri bildirim** verilir (bkz. Bölüm 7).

---

## 4. Dünyalar

İlk sürümde 20 dünya var. Aşağıdaki zincirler **içerik taslağıdır**. Emojiler sadece hangi karakterin geleceğini gösterir, oyunda kendi çizimlerimiz kullanılacak. Çizim aşamasında bir karakter değiştirilebilir (örneğin tekrarlayan ya da hassas bir karakter), ama zincir mantığı korunur: **küçükten büyüğe, basitten görkemliye.**

Her dünyanın 11. karakteri **taç takar**.

| # | Dünya | Zincir (Seviye 1 → 11) | Tahta teması |
|---|---|---|---|
| 1 | Meyve | 🍒 🍓 🍇 🍋 🍊 🍎 🍐 🍑 🍍 🥥 🍉 | Ahşap meyve kasası |
| 2 | Hayvan | 🐜 🐝 🐭 🐰 🐱 🐶 🐑 🐷 🐴 🐻 🐘 | Çimen, çiçekler |
| 3 | Deniz | 🦐 🦀 🐚 🐠 🐟 🐡 🐙 🦭 🦈 🐬 🐋 | Dalgalı su, kabarcıklar |
| 4 | Uzay | ✨ 🪨 ☄️ 🌑 🌘 🌕 🌍 🪐 ☀️ 🌠 🌌 | Yıldızlı gece, mor bulutsu |
| 5 | Evrim | 🦠 🪱 🐟 🐸 🦎 🦖 🐀 🐒 🦍 🧍 🧑‍🚀 | Katmanlı toprak / zaman çizgisi |
| 6 | Taş Devri | 🪨 🦴 🔥 🍖 🪓 🛖 🦣 🦕 🦖 🌋 ☄️ | Taş zemin, mağara |
| 7 | Ulaşım | 🛴 🚲 🛵 🏍️ 🚗 🚙 🚌 🚚 🚂 ✈️ 🚀 | Asfalt yol, şerit çizgileri |
| 8 | Tatlı | 🍬 🍭 🍪 🍩 🧁 🍮 🍦 🍫 🥧 🍰 🎂 | Pembe şeker çizgileri |
| 9 | Fast Food | 🍟 🌭 🥪 🌮 🌯 🍔 🍕 🥗 🍝 🍱 🍣 | Kareli piknik örtüsü |
| 10 | Bitki | 🌰 🌱 🌿 🍀 🌷 🌹 🌻 🌾 🌲 🌳 🏞️ | Bahçe toprağı, yapraklar |
| 11 | Kuşlar | 🥚 🐣 🐤 🐥 🐦 🐧 🦜 🦆 🦢 🦩 🦅 | Gökyüzü, bulutlar |
| 12 | Hava | 💧 🌧️ ☁️ ⛅ 🌤️ ☀️ 🌈 🌩️ ⛈️ 🌪️ 🌀 | Gün batımı gökyüzü |
| 13 | Spor | 🏓 ⚾ 🎾 🏐 ⚽ 🏈 🏀 🥉 🥈 🥇 🏆 | Futbol sahası |
| 14 | Hazine | 🪨 🪙 💵 💴 💰 💳 💎 💍 📿 👑 🏰 | Ahşap sandık, altın kenar |
| 15 | Bina | 🧱 🛖 ⛺ 🏠 🏡 🏘️ 🏢 🏬 🏯 🏰 🏙️ | Tuğla duvar |
| 16 | Müzik | 🎵 🎶 🥁 🎷 🎺 🎸 🎻 🎹 🪗 🎤 🎼 | Piyano tuşları |
| 17 | Suratlar | 😐 🙂 😊 😃 😄 😁 😆 🤣 🥳 🤩 😎 | Güneş sarısı ışınlar |
| 18 | Kış | ❄️ ⛄ ☃️ 🧤 🧣 🎿 ⛸️ 🛷 🎄 🎁 🎅 | Karlı mavi |
| 19 | Cadılar | 🍬 🕯️ 🦇 🕷️ 🕸️ 🎃 👻 💀 🧙 🧛 🧟 | Mor gece, dolunay |
| 20 | Teknoloji | 🔋 💡 📟 📞 📱 ⌚ 💻 🖥️ 📡 🛰️ 🤖 | Devre kartı, yeşil ışık hatları |

**Çizim aşaması için notlar:**
- **Suratlar** dünyası zaten yüzlerden oluşuyor. Bu dünyanın karakterleri yüz ifadesiyle ayrışır. Görsel çizimde ayrıca dikkat gerekir.
- **Cadılar** dünyasında 💀 ve 🧟 4+ yaş için sevimli çizilmeli, korkutucu olmamalı.
- **Hazine** dünyasındaki 💵 💴 💳 gibi para ve kart çizimleri, gerçek para ya da gerçek kart markası taklidi içermemeli.
- **Evrim** ve **Taş Devri** dünyalarında 🦖 tekrar ediyor. Sorun değil ama biri farklı bir karakterle değiştirilebilir.
- **Kış** dünyasında 🎄 ve 🎅 kültürel olarak nötr bir "kış" teması içinde kalmalı.

### 4.1 Dünya veri modeli
Dünyalar kodda sabit yazılmaz, **veri dosyasından** (JSON) okunur. Böylece yeni dünya eklemek sadece veri ve görsel eklemekle olur.

```json
{
  "id": "fruit",
  "order": 1,
  "nameKey": "world.fruit.name",
  "characters": [
    { "id": "fruit_01", "nameKey": "char.fruit_01.name", "asset": "fruit_01", "placeholder": "🍒", "effectColor": "#FF3D5A" }
    // ... 11 karakter
  ],
  "board": {
    "background": "board_fruit",
    "cellStyle": "board_fruit_cell",
    "palette": { "bg": "#FFF7E8", "accent": "#C8915A" }
  },
  "ambient": "ambient_fruit",
  "mergeEffect": "juice",
  "music": "music_fruit",
  "sfxSet": "sfx_fruit"
}
```

- `placeholder`: **geçici** alan. Final çizim gelene kadar karakterin yerinde gösterilen emoji. M5'te bütün çizimler onaylanınca kaldırılır.
- `effectColor`: karakterin birleşme efekti ve kutlama konfetisi rengi (meyve dünyasında meyve suyu rengi).

---

## 5. Görsel stil

### 5.1 Genel stil: Yumuşak 3D, sade yüzlü
Onaylanan stil, **Meyve dünyası stil testi**nde görülebilir. Kalan 19 dünya bu kurallarla çizilir.

| Kural | Açıklama |
|---|---|
| **Hacim** | Emoji kalitesinde yumuşak 3D. Radyal gradyan: ışık sol üstten (~%36, %28), kenarlara doğru ton koyulaşır. |
| **Renk kaydırma** | Gölgeler griye değil, hafif mora ve maviye kayar. Renkler hiç çamurlaşmaz. |
| **Yansıyan ışık** | Alt kenarda bulanık, açık tonlu bir yansıma. Sağ kenarda yumuşak bir gölge. |
| **Parlama** | Sol üstte bulanık geniş bir beyaz ışık ve üstünde keskin küçük bir beyaz nokta. Bütün karakterlerde aynı açı (−35°). |
| **Kontur** | Siyah çizgi yok. Kenarda sadece 2 px, %35 opaklıkta, kendi renginin koyusu bir çizgi. |
| **Yüz** | Küçük nokta gözler (koyu mürdüm, `#2A1420`), her gözde tek beyaz ışık noktası, ince gülümseme. Yanak yok, kaş yok. |
| **Yaprak ve sap** | Dikey gradyanlı yapraklar, açık renkli damar çizgisi. |
| **Son karakter** | 11. seviye **taç** takar (altın sarısı, kırmızı ve mavi taşlı). |
| **Tuval** | Karakterler 256×256 kare tuvalde çizilir. Gövde tuvalin ~%70'ini kaplar, taç ve yaprak dışarı taşabilir. |

### 5.2 İfadeler
Her karakterin 4 yüz ifadesi var:

| İfade | Ne zaman |
|---|---|
| **Mutlu** (varsayılan) | Tahtada dururken |
| **Sevinçli** (^‿^ gözler, açık ağız) | Birleşme anında doğarken, dokunulunca |
| **Şaşkın** (O ağız) | Yeni karakter ilk kez açıldığında (koleksiyon albümü) |
| **Endişeli** (eğik ağız, ter damlası) | Tahta dolmak üzereyken (≤2 boş hücre) ve oyun sonunda |

### 5.3 Katmanlı yapı (animasyon için şart)
Her karakter **ayrı katmanlar** halinde dışa aktarılır, böylece SpriteKit'te parça parça canlandırılabilir:

```
fruit_06/
  body.png         gövde (gradyan, gölge, parlama dahil)
  eyes_open.png    açık gözler
  eyes_joy.png     sevinçli gözler (^‿^)
  mouth_happy.png
  mouth_joy.png
  mouth_wow.png
  mouth_worried.png
  extra_*.png      yaprak, kanat, kuyruk, taç gibi ayrı hareket edecek parçalar
  anchors.json     her parçanın merkez/pivot noktası
```

- Dışa aktarım: SVG → PNG @2x ve @3x (Xcode asset catalog), ya da vektör PDF.
- Göz kırpma: `eyes_open` katmanının dikey ölçeği kısa süre 0,08'e iner (kodla).

### 5.4 Görsel üretim süreci
- Görseller **Claude tarafından SVG olarak kodla** üretilir (`art/gen.py`). Stil kuralları kodda parametre olarak durur, böylece 220 karakterin hepsi tutarlı olur.
- Süreç dünya dünya ilerler: **çiz → yayınla → onayla → dışa aktar**.
- Her dünya için ayrı bir önizleme sayfası yapılır (stil testi sayfası gibi).

---

## 6. Animasyon (3 katman)

Animasyonların tamamı **kodla** (SpriteKit aksiyonları ve parçacık efektleri) yapılır. Harici animasyon aracı (Rive, Spine) kullanılmaz.

### 6.1 Katman 1: Canlı tahta (arka plan)
Her dünyanın tahtasında sürekli, sakin, dikkat dağıtmayan bir hareket olur:

| Dünya | Ortam animasyonu |
|---|---|
| Meyve | Ara sıra düşen yapraklar |
| Hayvan | Sallanan çimenler, uçan kelebek |
| Deniz | Hareket eden dalgalar, yükselen kabarcıklar |
| Uzay | Parlayan yıldızlar, ara sıra geçen kuyruklu yıldız |
| Evrim | Yavaşça kayan katmanlar |
| Taş Devri | Titreyen ateş ışığı |
| Ulaşım | Akan şerit çizgileri |
| Tatlı | Dönen şeker çizgileri |
| Fast Food | Buhar tütmesi |
| Bitki | Sallanan yapraklar |
| Kuşlar | Kayan bulutlar |
| Hava | Renk değiştiren gökyüzü |
| Spor | Sahada dolaşan ışık |
| Hazine | Altın parıltısı |
| Bina | Yanıp sönen pencere ışıkları |
| Müzik | Ritimle hafifçe nabız atan tuşlar |
| Suratlar | Dönen güneş ışınları |
| Kış | Yağan kar |
| Cadılar | Uçan yarasa, parlayan ay |
| Teknoloji | Devre hatlarında akan ışık |

Kural: ortam animasyonu **oyun alanının önüne asla geçmez** ve opaklığı düşük tutulur.

### 6.2 Katman 2: Birleşme efekti
| Dünya | Birleşme efekti |
|---|---|
| Meyve | Meyve suyu damlaları |
| Hayvan | Tüy ve kalpler |
| Deniz | Su sıçraması, kabarcık |
| Uzay | Yıldız tozu |
| Evrim | Dönüşüm parıltısı |
| Taş Devri | Kıvılcım ve toz |
| Ulaşım | Egzoz dumanı, hız çizgileri |
| Tatlı | Şeker serpintisi |
| Fast Food | Susam ve sos damlası |
| Bitki | Yaprak ve polen |
| Kuşlar | Tüyler |
| Hava | Yağmur damlası, şimşek |
| Spor | Konfeti |
| Hazine | Altın parıltısı |
| Bina | Tuğla tozu |
| Müzik | Notalar (her birleşme bir nota çalar) |
| Suratlar | Emoji kalpleri |
| Kış | Kar taneleri |
| Cadılar | Mor duman |
| Teknoloji | Elektrik kıvılcımı, piksel |

Seviye arttıkça efekt büyür. Seviye 11 oluştuğunda **büyük kutlama**: ekran hafifçe sallanır, konfeti, taç parıltısı ve özel ses.

### 6.3 Katman 3: Karakter animasyonları
**Ortak animasyonlar (tüm karakterler, kodla bir kez yazılır):**
- **Nefes alma:** dururken hafif esneme (ölçek 1.00 ↔ 1.03/0.97, ~2,6 sn döngü). Her karakter farklı fazda başlar.
- **Göz kırpma:** rastgele aralıklarla (3–6 sn).
- **Kayma:** hareket yönünde hafif uzama, durunca "squash" (ezilip geri gelme).
- **Duvara çarpma:** küçük zıplama.
- **Doğma (pop):** 0,2'den 1,18'e, sonra 1,0'a ölçeklenir. Yaylı (spring) eğri kullanılır.
- **Sevinme:** birleşmeden sonra ~0,7 sn sevinçli ifade.
- **Endişe:** tahta dolarken endişeli ifade, hafif titreme.

**Karaktere özel animasyonlar** (parçalı katmanlarla):
- Canlılar (hayvan, deniz, kuş, evrim, suratlar): kanat çırpma, kuyruk sallama, yüzgeç hareketi.
- Cisimler (ulaşım, teknoloji, bina, hazine): ışık yanıp sönme, parıltı, küçük titreme.
- Meyve ve bitkiler: yaprak sallanması.

Karaktere özel animasyonlar `CharacterAnimation` protokolüyle tanımlanır. Varsayılan uygulama ortak animasyonları kullanır, özel karakterler bunu genişletir.

---

## 7. Ses ve haptik

### 7.1 Haptik (Core Haptics)
| An | Haptik |
|---|---|
| Kaydırma | Çok hafif tık |
| Birleşme (seviye 2–6) | Kısa, tok tık. Seviye arttıkça şiddeti artar |
| Birleşme (seviye 7+) | Çift vuruş |
| Yıldız kazanma | Özel desen (yükselen üç vuruş) |
| Seviye 11 | Uzun kutlama deseni |
| Oyun sonu | Yumuşak, alçalan titreşim |

Ayarlardan kapatılabilir.

### 7.2 Ses
- Her dünyanın **kendi ses seti** olur. Birleşme sesi seviyeye göre perdesi yükselen bir nota gibidir. Arka arkaya birleşmeler "melodi" oluşturur.
- Her dünyanın sakin, döngüsel bir **müziği** olur.
- Müzik ve efekt sesi ayarlardan ayrı ayrı kapatılabilir. Dünyalar arası geçişte müzik yumuşakça değişir (`audio.music.fadeSec`).
- iPhone'un sessiz modu dikkate alınır (`AVAudioSession` kategorisi `.ambient`).
- M10 (kullanıcı kararı): sesler yeniden, daha zengin tasarlandı; hâlâ kodla sentezlenir (ses dosyası ve lisans yok). Yedi tını ailesi (kalimba, marimba, çan, damla, oyuk, çip, tahta) dünyalara `audio.worldTimbres` ile dağıtılır (ör. Deniz damla, Uzay çan, Cadılar oyuk, Teknoloji çip). Olay sesleri: kaydırma (hafif fıs), birleşme notaları, yıldız (yükselen üç nota), taç kutlaması, yeni dünya, oyun sonu (alçalan, üzmeyen), geri al, menü tıkı. Sesler küçük bir yankıdan geçer. Geliştirme sürümünde Ayarlar > Ses denemesi sayfasında hepsi dinlenir.
- M3 notu: birleşme notaları ve seviye 11 kutlama sesi kodla sentezlenir (ses dosyası yok). Müzik kaynağı seçilene kadar ayarlarda yalnız "Ses efektleri" ve "Titreşim" anahtarları görünür; müzik anahtarı müzikle birlikte eklenir.

---

## 8. Para kazanma

### 8.1 Model
Oyun **ücretsiz**. Gelir üç kaynaktan gelir:

**1. Ödüllü reklam (ana gelir).** Oyuncu kendi isteğiyle izler, karşılığında ödül alır:
- **Geri al** (+1)
- **İkinci şans** (oyun başına 1 kez)
- **Günlük hediyeyi ikiye katla**

**2. Geçiş reklamı (kontrollü).**
- Sadece **oyun bittikten sonra**, oyun sonu ekranına geçerken gösterilir.
- İki geçiş reklamı arasında **en az 3 dakika** olur.
- Uygulama ilk kurulduğunda **ilk 3 oyunda hiç gösterilmez.**
- Oyun ortasında, hamle sırasında **asla** gösterilmez.

**3. Reklamsız paket (uygulama içi satın alma).**
- Ürün: `com.burakaydin.doublo.removeads`, **tüketilmeyen (non-consumable)**, 4,99 $ (Türkiye: 199,99 TL).
- Geçiş reklamlarını tamamen kaldırır.
- Ödüllü reklamlar **isteğe bağlı olarak kalır** (oyuncu ödül isterse izler).
- **"Satın alımları geri yükle"** düğmesi ayarlarda zorunludur (Apple kuralı).

**4. Doublo Pro (M10, kullanıcı kararı).**
- Ürün: `com.burakaydin.doublo.pro`, tüketilmeyen, Türkiye 399,99 TL (diğer bölgeler 9,99 $ basamağı).
- Reklamsız (reklamsız paketi içerir), her gün bonus güçlendirici (`pro.dailyReward`: +1 geri al, +1 ikinci şans; haritada duyurulur), bütün kozmetik tahtalar, bütün dünyalar açık. Başarımlar ve günlük görev yıldızları gerçek ilerlemeyle sayılır.

**5. Tahta paketi (M10, kullanıcı kararı).**
- Ürün: `com.burakaydin.doublo.boards`, tüketilmeyen, Türkiye 99,99 TL (diğer bölgeler 2,49 $ basamağı).
- Dört kozmetik tahta (Gökkuşağı, Gece göğü, Şekerleme, Ahşap; `art/boards.py`), Ayarlar > Tahta'dan seçilir, bütün dünyalarda kullanılır. Altın tahta da aynı seçicide.

### 8.2 Sonraki güncellemelere kalanlar
- Güçlendirici paketleri.
- Kozmetik efektler.

### 8.3 Teknik
- **Reklam:** Google AdMob (Google Mobile Ads SDK).
  - Reklam içerik derecesi en sıkı ayarda: **"G" (genel izleyici)**.
  - Hassas kategoriler engellenir (kumar, flört, alkol vb.).
- **Rıza ve gizlilik:**
  - AB/İngiltere için **Google UMP** (User Messaging Platform) rıza formu.
  - Apple **App Tracking Transparency (ATT)** izin penceresi. İlk açılışta değil, oyuncu birkaç oyun oynadıktan sonra gösterilir. İzin verilmezse kişiselleştirilmemiş reklam gösterilir.
- **Satın alma:** StoreKit 2 (harici kütüphane yok).
- **Ebeveyn kilidi:** Satın alma ekranından önce isteğe bağlı basit bir ebeveyn kilidi (örneğin "12 × 3 = ?"). Ayarlardan açılıp kapatılır, varsayılan açık.
- Reklam ve satın alma servisleri **protokol arkasında** durur (`AdService`, `PurchaseService`), böylece testte sahte versiyonlarla değiştirilebilir.

---

## 9. Ek modlar (ilk sürüm)

### 9.1 Günlük görev
- Her gün **3 görev** (yerel saatle gece yarısı yenilenir).
- Örnekler: "Meyve dünyasında 5 kez üzüm oluştur", "Bir oyunda 3.000 puan yap", "Herhangi bir dünyada seviye 8'e ulaş".
- Görevler sadece **açılmış dünyalardan** seçilir.
- Ödül: güçlendirici (geri al, ikinci şans hakkı).
- 3 görevin hepsi bitince bonus ödül.

### 9.2 Günlük giriş hediyesi
- 7 günlük döngü. Her gün art arda giriş yapınca ödül büyür, **7. gün büyük ödül**.
- Bir gün kaçırılırsa seri 1. güne döner.
- Ödülü ödüllü reklamla **ikiye katlama** seçeneği.

### 9.3 Koleksiyon albümü
- 20 dünya × 11 karakter = **220 karakter**.
- Keşfedilmemiş karakterler **gölge silüet** olarak görünür.
- Yeni bir karakter ilk kez oluşturulunca: kısa bir "Yeni karakter!" kutlaması, karakterin adı ve şaşkın/sevinçli ifadesi.
- Albümde karaktere dokununca karakter büyür, ifadeleri ve animasyonu oynar.
- Her karakterin **adı** var (11 dilde). İsteğe bağlı olarak kısa ve esprili bir açıklaması olabilir (Açık konular'a bakın).

### 9.4 Game Center
- **Skor tabloları:** Her dünya için bir tablo (20) + toplam yıldız tablosu.
- **Başarımlar (örnek):**
  - İlk birleşme
  - İlk yıldız
  - 5 / 10 / 20 dünya açıldı
  - İlk taçlı karakter (seviye 11)
  - 30 / 60 yıldız
  - Koleksiyonda 50 / 110 / 220 karakter
  - 7 gün art arda giriş
  - Sonraki grup: 100 / 1000 birleşme, 5 / 20 taçlı karakter, 30 gün giriş, 10 günlük görev, 10 güçlendirici
  - Taçlı dünyalar: 1 / 5 / 10 / 20 dünyada taçlı karakter (kullanıcı kararı; 1, İlk Taç'tan ayrı tutulur)
- Başarım eşikleri sabit kilometre taşlarıdır (Game Center başarımları App Store Connect'te sabit tanımlanır). Yeni dünya eklendiğinde mevcut başarımlar değişmez, gerekirse yeni başarımlar (ör. 90 yıldız) eklenir.
- Game Center girişi **zorunlu değildir**. Giriş yapılmazsa oyun normal çalışır.

---

## 10. Kitle ve uyum

- **Kategori:** Bulmaca. **Kids kategorisine konmayacak.** Böylece reklam modeli Apple'ın Kids kurallarına takılmaz.
- **Yaş derecesi:** 4+. Bütün içerik aile dostu.
- Oyun içinde **sohbet, kullanıcı içeriği ya da çevrim içi çok oyunculu mod yok.**
- **Gizlilik:**
  - Kişisel veri toplanmaz (hesap, e-posta yok).
  - App Store "Gizlilik Etiketleri" AdMob'un topladığı veriye göre doldurulur.
  - Bir **gizlilik politikası** sayfası (URL) gerekli (Açık konular'a bakın).
- **Erişilebilirlik:**
  - Renk körü dostu: karakterler sadece renkle değil, **şekilleriyle** de ayırt edilir.
  - VoiceOver: menüler ve düğmeler etiketli.
  - Dinamik yazı boyutu menülerde desteklenir.
  - "Hareketi azalt" ayarı açıksa ortam animasyonları ve ekran sallanması kapatılır.

---

## 11. Diller

İlk sürümde **11 dil**:

| Dil | Kod |
|---|---|
| İngilizce | `en` |
| Türkçe | `tr` |
| Çince (Basitleştirilmiş) | `zh-Hans` |
| Çince (Geleneksel) | `zh-Hant` |
| Japonca | `ja` |
| Korece | `ko` |
| Almanca | `de` |
| İspanyolca | `es` |
| İtalyanca | `it` |
| Fransızca | `fr` |
| Portekizce (Brezilya) | `pt-BR` |

- **Çin anakarası App Store'unda yayın yok.** Oyun yayınlamak için devlet lisansı (ISBN) gerekiyor. Mağaza bölgelerinde Çin anakarası kapalı tutulacak.
- Çeviriler Xcode **String Catalog** (`Localizable.xcstrings`) ile yönetilir. Kodda düz metin olmaz.
- Oyundaki yazı bilerek az tutulur: ikonlar ve görsellerle anlatılır.
- **App Store sayfası** (isim, alt başlık, açıklama, anahtar kelimeler, ekran görüntüsü metinleri) 11 dilde hazırlanır.
- Sağdan sola diller (Arapça vb.) ilk sürümde yok.

---

## 12. Teknoloji ve mimari

### 12.1 Yığın
| Katman | Teknoloji |
|---|---|
| Dil | Swift 6 |
| Arayüz (menüler, albüm, mağaza, ayarlar) | SwiftUI |
| Oyun sahnesi (tahta, karakterler, efektler) | SpriteKit (`SpriteView` ile SwiftUI içine gömülü) |
| Haptik | Core Haptics |
| Ses | AVFoundation |
| Satın alma | StoreKit 2 |
| Reklam | Google Mobile Ads SDK (AdMob) + UMP |
| Game Center | GameKit |
| Kayıt | Codable + dosya (Application Support). İleride iCloud senkronizasyonu |
| Çeviri | String Catalog |
| Test | Swift Testing / XCTest |
| En düşük iOS | iOS 17 |

Harici bağımlılık **sadece Google Mobile Ads SDK** (Swift Package Manager ile). Başka kütüphane eklenmeden önce sorulur.

### 12.2 Modüller
```
Doublo/
├── App/                    # Giriş noktası, uygulama durumu, yönlendirme
├── GameCore/               # Saf Swift oyun mantığı. UIKit/SpriteKit bağımlılığı YOK
│   ├── Board.swift         # 4x4 tahta, hücreler
│   ├── Move.swift          # Kaydırma, birleşme algoritması
│   ├── Spawner.swift       # Yeni karakter üretimi (tohumlu rastgelelik, test edilebilir)
│   ├── Scoring.swift
│   ├── Stars.swift         # Yıldız eşikleri ve hesaplama
│   └── GameState.swift     # Geri al için geçmiş, oyun sonu kontrolü
├── Content/                # Dünya tanımları (JSON) ve yükleyici
├── Scene/                  # SpriteKit: GameScene, TileNode, efektler, ortam animasyonları
│   ├── Animations/         # Ortak ve karaktere özel animasyonlar
│   └── Effects/            # Birleşme parçacıkları (dünya başına)
├── UI/                     # SwiftUI ekranları
│   ├── Home/               # Ana ekran, dünya haritası
│   ├── Game/               # Oyun ekranı + HUD
│   ├── Album/              # Koleksiyon albümü
│   ├── Daily/              # Günlük görev ve giriş hediyesi
│   ├── Store/              # Reklamsız paket, geri yükle
│   └── Settings/
├── Services/
│   ├── AdService.swift         # protokol + AdMob uygulaması + sahte (test)
│   ├── PurchaseService.swift   # protokol + StoreKit 2 uygulaması + sahte
│   ├── GameCenterService.swift
│   ├── HapticsService.swift
│   ├── AudioService.swift
│   └── PersistenceService.swift
├── Resources/
│   ├── Worlds/             # world_01_fruit.json ...
│   ├── Art.xcassets        # Karakter katmanları, tahtalar
│   ├── Audio/
│   └── Localizable.xcstrings
└── Tests/
    ├── GameCoreTests/      # Birleşme kuralları, kenar durumları, yıldızlar
    └── ServicesTests/
art/
└── gen.py                  # Karakter üretici (SVG), stil parametreleri
```

### 12.3 Önemli teknik kurallar
- **GameCore saf ve test edilebilir olmalı.** Bütün oyun kuralları birim testlerle doğrulanır. Özellikle şu durumlar:
  - `[1,1,1,1]` sola kayınca `[2,2,_,_]` olur, `[3,_,_,_]` olmaz.
  - `[2,1,1,_]` sola kayınca `[2,2,_,_]` olur.
  - Seviye 11 + seviye 11 birleşmez.
  - Hareket olmayan kaydırmada yeni karakter gelmez.
- Rastgelelik **tohumlu (seeded)** olmalı. Testler ve ileride "günün tahtası" modu buna dayanır.
- Oyun durumu her hamleden sonra kaydedilir. Uygulama kapanıp açılınca oyun kaldığı yerden devam eder.
- 60 fps hedeflenir. Eski cihazlarda (iPhone 11 ve sonrası) akıcı olmalı.
- Yıldız eşikleri, reklam aralıkları ve ödül miktarları **tek bir yapılandırma dosyasında** durur.

---

## 13. Kalite kuralları (premium his)

1. **Takılma yok.** Animasyonlar her zaman akıcı, dokunuşlar anında tepki verir.
2. **Yaylı hareket.** Doğrusal animasyon yok. Her şey spring eğrileriyle hareket eder.
3. **Her birleşme tatmin edici.** Görsel efekt + ses + haptik her zaman birlikte çalışır.
4. **Reklam disiplini.** Bölüm 8'deki kurallar esnetilmez. Premium hissi en çok bozan şey reklam bombardımanıdır.
5. **Sade arayüz.** Bol boşluk, az yazı, büyük ve anlaşılır düğmeler. Tek ve yuvarlak hatlı bir yazı tipi.
6. **Tutarlılık.** 220 karakter aynı stil kurallarına uyar. Tahtalar farklı ama aynı ailedendir.
7. **Saygılı bildirimler.** Bildirim sadece günlük hediye hazır olduğunda gönderilir, günde en fazla 1. İzin ilk açılışta istenmez.

---

## 14. Yol haritası

| Aşama | İçerik | Bitti sayılması için |
|---|---|---|
| **M0 · Kurulum** | Xcode projesi, klasör yapısı, SwiftLint, Git | Proje derleniyor, boş ekran açılıyor |
| **M1 · Oyun çekirdeği** | GameCore + testler | Bütün kural testleri geçiyor |
| **M2 · Oynanabilir prototip** | SpriteKit tahta, kaydırma, basit görseller (emoji yer tutucu). Devam eden oyun ve en iyi skor kaydı. Sadece geliştirme sürümünde sınırsız "geri al" test düğmesi | Telefonda baştan sona bir oyun oynanabiliyor |
| **M3 · Meyve dünyası tam** | Final karakter görselleri, ifadeler, 3 katman animasyon, ses, haptik | Meyve dünyası "mağazaya hazır" kalitede |
| **M4 · İlerleme** | 20 dünya verisi, yıldızlar, kilitler, dünya haritası, kayıt | Dünyalar yıldızla açılıyor, ilerleme kaydediliyor |
| **M5 · Görseller** | Kalan 19 dünyanın karakterleri, tahtaları, efektleri | 220 karakterin hepsi onaylandı |
| **M6 · Ek modlar** | Günlük görev, giriş hediyesi, albüm, Game Center | Dört mod çalışıyor |
| **M7 · Para** | AdMob, UMP, ATT, StoreKit 2, ebeveyn kilidi | Test reklamları ve sandbox satın alma çalışıyor |
| **M8 · Diller** | 11 dil, String Catalog | Bütün ekranlar 11 dilde kontrol edildi |
| **M9 · Mağaza hazırlığı** | İkon, ekran görüntüleri, açıklamalar (11 dil), gizlilik etiketleri, gizlilik politikası | App Store Connect sayfası tamam |
| **M10 · Test ve yayın** | TestFlight, hata düzeltme, inceleme için gönderim | Apple onayı |

**M4 notları (kullanıcı onayıyla):**
- Dünya haritası: ana ekran; dünyalar aşağıdan yukarı kıvrımlı bir yol üzerinde durak olarak dizilir (ilk dünya en altta, kullanıcı kararı). Oyunun adı ve toplam yıldız üstteki sabit çubukta, Görevler / Hediye / Albüm / Ayarlar alttaki sabit menü çubuğunda durur (kullanıcı kararı); harita açılınca en son açılan dünyaya kayar. Zemin tek renktir: uygulama ikonunun gök mavisi (`homeAmbient.background`, kullanıcı kararı); üstünde haritanın kendi "ikiye katlanma" animasyonu çalışır: iki daire birleşip iki kat alanlı bir daireye dönüşür ve yükselip kaybolur (dünya ortamlarından ayrı, kullanıcı kararı; `homeAmbient`). "Hareketi Azalt"ta sadece zemin kalır. Görevler/Hediye/Albüm/Ayarlar sayfalarının zemini oyuncunun en son açtığı dünyadır; Ayarlar'da ilerleme özeti, Destek, Gizlilik politikası ve sürüm var; Ayarlar da diğer sayfalar gibi tam açılır. Durakta dünyanın taçlı karakteri, adı ve yıldızları görünür; kilitli dünyalar soluk ve kilit simgelidir. Üstte toplam yıldız (ör. 3/60).
- Dünya açılınca oyun ekranında üstten kısa bir "Yeni dünya açıldı!" duyurusu çıkar; haritada o dünya "Yeni!" rozetiyle zıplar (girilince kalkar).
- Altın tahta M4'te sadece kayda geçer ve duyurulur; tahta görseli M5'te gelir.
- Kalan 19 dünyanın karakterleri M5'e kadar emoji yer tutucudur. Henüz kendi efekti/ortamı olmayan dünyalarda birleşme efekti karakter renginde yuvarlak parçacıktır, ortam animasyonu yoktur.
- Koyu zeminli dünyalarda (Uzay, Cadılar) arayüz yazıları açık renge döner.

**M5 notları (kullanıcı onayıyla):**
- Dünyalar üçer üçer çizilip önizleme sayfasında onaylanır, sonra oyuna aktarılır.
- Deniz dünyasında 🐚 sarmal kabuk yerine tarak kabuğu (yelpaze) çizildi; daha kolay tanınıyor.
- Ayrı hareket eden parçaların türleri (art/kit.py): yaprak, taç, kulak, kuyruk, kanat, yüzgeç, kıskaç, ışık, dönen parça. Oyunda türüne göre canlanır (değerler GameConfig.json'da).
- Tahta görselleri art/boards.py ile çizilir (hücrelerin arkasındaki zemin). Altın tahta kazanılınca ayarlardan açılıp kapatılabilir.
- Taş Devri 9. seviye: T-rex kalır (kullanıcı kararı); Evrim'deki çizimle aynı, pas turuncusu renkte. Kılıç dişli kaplan çizimi dosyada yedek olarak durur.
- Lokomotifin yüzü önde değil kabin yanındadır (bilinen bir çizgi film karakterini andırmasın).
- Öndeki hareketli parçalar gövdenin üstünde ama yüzün altında çizilir; yüz her zaman en üsttedir.
- Hazine: 1. seviye altın damarlı cevher taşı (🪨 Taş Devri'nde de var), 9. seviye 📿 yerine inci kolye (dini eşya; kullanıcı onayladı). Para ve kartlarda gerçek para birimi ya da marka yok.
- Binalar: 2. seviye 🛖 yerine kütük ev, 10. seviye 🏰 gri taş kale (Hazine'deki altın çatılı masal şatosundan ayrı).
- Hava: ☀️ Uzay'daki güneşten ayrı, dalgalı ışınlı ve daha sıcak tonda.
- Suratlar: oyundaki yüz katmanı herkeste aynı olduğu için karakterler ayrıntılarla ayrışır (renk koyulaşır; perçem, utangaç yanak, kaş, çil, gözyaşı, parti şapkası, yıldızlar, güneş gözlüğü).
- Kış: 🎄 yerine süssüz karlı çam, 🎅 yerine taçlı kutup ayısı (kültürel olarak nötr; kullanıcı onayladı).
- Cadılar: 🍬 yerine mısır şekeri; kafatası ve zombi sevimli. Teknoloji: cihazlarda logo ya da marka yok.
- **M5 tamamlandı:** 20 dünyanın 220 karakteri, 20 tahta + altın tahta, her dünyanın birleşme efekti ve ortam animasyonu oyunda.

**M6 notları:**
- Günlük görev, giriş hediyesi, albüm ve geri al / ikinci şans envanteri oyunda. Ayarlar `GameConfig.json` (`inventory`, `daily`, `loginGift`, `gameCenter`).
- Oluşturma görevinde yüksek seviyeli karakter daha az kez istenir (`createDifficulty`).
- Skor ve seviye görevleri ancak o gün bir hamleyle eşik aşılınca biter; devam eden oyunda zaten var olan yüksek puan ya da büyük karakter saymaz.
- Game Center kodu hazır ama kapalı (`gameCenter.enabled=false`): ücretli Apple Developer üyeliği ve App Store Connect'te tanımlanan sıralama/başarımlar gerekiyor (Bölüm 15).
- Giriş hediyesini reklamla ikiye katlama M7'de (reklamlarla birlikte).

**M7 notları (kullanıcı onayıyla):**
- Google Mobile Ads SDK (SPM, 13.x) eklendi; Google UMP SDK'sı onunla birlikte geldi. Geliştirmede Google'ın test kimlikleri (`DoubloInfo.plist` ve `GameConfig.json` → `ads.testUnits`). Gerçek kimlikler M9'da `ads.releaseUnits` ve `GADApplicationIdentifier`'a girilecek; o zamana kadar yayın sürümü de test reklamı gösterir. Üçüncü taraf SKAdNetwork listesi de M9'da eklenecek.
- Geçiş reklamı kararı GameCore'da (`AdPacing`, testli): ilk 3 oyunda yok, iki reklam arasında en az 3 dakika, reklamsız pakette hiç yok. Bir oyunun bitişi bir kez sayılır (ikinci şanstan sonra tekrar bitmesi sayılmaz).
- Açılışta UMP rıza formu (gerekirse). ATT penceresi ilk oyun bittikten sonra bir kez sorulur (5.6 reddi sonrası, inceleyen görebilsin diye; Aralık 2026). Reklam içerik derecesi "G". AB/İngiltere'de ayarlarda "Gizlilik seçenekleri" düğmesi çıkar.
- Ödüllü reklam: hak bitince "Geri al +1" ve "İkinci şans (reklam izle)" düğmeleri; izlenince +1 hak eklenip hemen kullanılır. Giriş hediyesi alındıktan sonra günde bir kez reklamla ikiye katlanır. Reklam yoksa "Şu an reklam yok" duyurusu.
- Reklamsız paket: StoreKit 2, `Doublo.storekit` (yerel test, 199,99 TL, Türkiye vitrini). Yerel satın alma testi Xcode'dan çalıştırınca (Run) çalışır; App Store sandbox'ı ücretli üyelik ve App Store Connect ürünü gerektirir.
- Ebeveyn kilidi sadece satın almadan önce (çarpma sorusu, çarpan aralıkları `parentalGate`'te). Kilidi kapatmak da soruyu ister, böylece çocuk kendisi kapatamaz.


**M8 notları (kullanıcı onayıyla):**
- 322 metin ve izleme izni (ATT) metni 11 dilde. Çeviriyi Claude yaptı; yayından önce Japonca, Korece ve Çince için anadili kontrolü önerilir. Geleneksel Çince Tayvan kullanımına göre.
- Karakter adları her dilde doğal ve kısa; kelimesi kelimesine çevrilmedi (ör. Japoncada çocukların okuyabileceği hiragana ağırlıklı adlar).
- Sayıya göre çoğul gerektiren metinler "Geri al: 2" biçimine çevrildi; çoğul biçim tablosuna gerek kalmadı. Görev metninde sayı "%lld kez/×" biçiminde.
- `scripts/check_strings.py`: her metnin 11 dilde olduğunu ve yer tutucuların (`%lld`, `%1$@`) tuttuğunu kontrol eder. Yeni metin eklenince çalıştırılır.
- Uzun dillerde (Almanca, Fransızca, İspanyolca) dünya adı, puan kutusu, alt düğmeler ve albüm adları gerekirse küçülür ya da iki satıra iner.
- Yazı tipi: sistemin yuvarlak yazı tipi (Çince, Japonca, Korece'de iOS'un kendi yazı tipine geçer). Bölüm 15'teki yazı tipi konusu açık kalıyor.


**M9 notları (kullanıcı onayıyla):**
- İkon: "Tahtadan Çıkan" — 4x4 tahtanın ortasında taçlı sarı karakter, dört köşede farklı renkli karakterler. Hiçbir dünyaya bağlı değil, ışıltı yok. Figma'da çizildi ("Doublo — App Icon"), çıktı `store/icon/`.
- İlk sürüm sadece iPhone. Gizlilik bildirimi `Doublo/PrivacyInfo.xcprivacy`, App Store gizlilik etiketleri `store/privacy-labels.md`, Google'ın SKAdNetwork listesi `DoubloInfo.plist`'te.
- Mağaza metinleri 11 dilde: kaynak `store/metadata_source.py` (çalıştırınca `store/metadata/<dil>/` dosyalarını yazar ve uzunlukları kontrol eder). Oyun "herkes için bulmaca" diye anlatılır; dünya sayısı, Game Center ve başka uygulama adları ("2048") yazılmaz.
- Ekran görüntüleri: geliştirme sürümünde `-screenshot <sahne>` ile açılan örnek sahneler (`Doublo/App/ScreenshotMode.swift`, kayıt diske yazılmaz). `scripts/screenshots.sh` 11 dilde 6'şar görsel çeker ve başlıklı mağaza görseline çevirir (6,9", 1320 x 2868). Görseller Git'e girmez; betikle yeniden üretilir.
- Gizlilik politikası ve destek sayfası (Türkçe + İngilizce) yayında: https://burakaydins.github.io/doublo-site/ (kaynak `store/site/`). Sayfa değişirse `build.py` çıktısı `doublo-site` deposuna push edilir.

**M10 notları (kullanıcı onayıyla):**
- Sürüm 1.0 (derleme 1). `ITSAppUsesNonExemptEncryption = NO` (sadece Apple'ın HTTPS'i; ihracat belgesi gerekmez).
- Yayın sürümü denetlendi: ekran görüntüsü kipi ve FPS göstergesi `#if DEBUG` içinde, yayında gerçek reklam birimleri, StoreKit test dosyası sadece Xcode'dan çalıştırınca.
- Game Center yetkisi eklendi (`Doublo.entitlements`). App Store Connect'e girilecek 21 sıralama ve 12 başarım: `store/game-center.md`. `gameCenter.enabled` orada tanımlanınca açılır.
- Yaş anketi cevapları `store/age-rating.md` (4+), incelemeci notu ve satın alma ürünü bilgileri `store/review-notes.md`.
- iCloud eşitlemesi (CloudKit, kapsayıcı `iCloud.com.burakaydin.doublo`, ayarlar `GameConfig.json` → `cloudSync`): birleştirme GameCore `SyncSnapshot`'ta (testli), servis `Doublo/Services/CloudSyncService.swift`. Açılışta, uygulama öne gelince ve kayıttan `pushDelaySec` sonra eşitler; arka plana geçerken hemen yazar. Giriş hediyesi serisi de eşitlenir: hediyesi en son alınan cihazın kaydı geçerli (aynı gün iki cihazda iki kez alınmasın). Günlük görevler cihazda kalır.

---

## 15. Açık konular

Bunlar henüz karar verilmemiş ya da dış bir işlem gerektiren konular:

- [ ] **İsim kontrolü:** "Double It: Doublo" App Store Connect'te müsait mi? Müsaitse hemen ayrılmalı.
- [x] **Paket kimliği (bundle ID):** `com.burakaydin.doublo`. Şirket kurulursa App Store Connect kaydından önce değiştirilebilir.
- [x] **Müzik ve ses efektleri:** İkisi de kodla üretilir (kullanıcı kararı, M10): lisans ve ses dosyası yok. Müzik `MusicComposer` ile bestelenir: akor zemini (I–vi–IV–V), bas ve dünyanın tınısıyla pentatonik melodi, 8 barlık dikişsiz döngü; haritada kalimba, oyunda dünyanın tınısı ve temposu (`audio.music`). Ayarlar'da ayrı Müzik anahtarı; başka uygulama müzik çalıyorsa susar.
- [x] **Karakter isimleri:** Düz isimler (kullanıcı kararı, M6). Türkçe ve İngilizce hazır; diğer 9 dil M8'de.
- [ ] **Yazı tipi:** Yuvarlak hatlı, ticari kullanıma uygun bir yazı tipi seçilecek. 11 dilin (özellikle Çince, Japonca, Korece) karakterlerini desteklemeli ya da sistem yazı tipiyle birleştirilmeli.
- [x] **Uygulama ikonu:** "Tahtadan Çıkan" (I2): 4x4 tahtanın ortasında taçlı sarı karakter, dört köşede farklı renkli karakterler. Hiçbir dünyaya bağlı değil, ışıltı yok (kullanıcı kararı). Figma dosyası: "Doublo — App Icon"; çıktı `store/icon/`.
- [x] **Gizlilik politikası:** https://burakaydins.github.io/doublo-site/privacy.html (açık depo `burakaydins/doublo-site`, GitHub Pages; kaynak `store/site/`, `python3 store/site/build.py` ile üretilir).
- [x] **Destek adresi:** https://burakaydins.github.io/doublo-site/support.html, e-posta burakaydin160@gmail.com (kullanıcı kararı).
- [x] **M9 · iPad:** İlk sürüm sadece iPhone (kullanıcı kararı). iPad sonraki bir güncellemede.
- [x] **M9 · Gizlilik politikası ve destek sayfasının yeri:** Ayrı, herkese açık `burakaydins/doublo-site` deposu + GitHub Pages (kullanıcı kararı). Oyun deposu gizli kalır.
- [ ] **Apple Small Business Program** başvurusu (gelirden Apple payı %15 olsun diye).
- [x] **Ücretli Apple Developer üyeliği:** Var (kullanıcı, M9). Game Center (sıralama, başarımlar), TestFlight ve yayın için gerekli; App Store Connect'te kimlikler tanımlanıp `gameCenter.enabled` açılacak.
- [x] **M8 · Çeviri:** 9 dilin çevirisini Claude yapar (kullanıcı kararı). Yayından önce özellikle Japonca, Korece ve Çince için anadili konuşan birinin kontrolü önerilir.
- [x] **M8 · Geleneksel Çince:** Tayvan kullanımı (zh-TW) esas alınır (kullanıcı kararı).
- [x] **M7 · SDK eklenmesi:** Google Mobile Ads SDK (Swift Package Manager) ve onun getirdiği Google UMP SDK'sı eklendi (kullanıcı onayı).
- [x] **AdMob hesabı:** Açıldı (M10). Uygulama kimliği `DoubloInfo.plist`, reklam birimleri `GameConfig.json` → `ads.releaseUnits` ("Oyun sonu gecis", "Odullu guclendirici"). Geliştirme sürümü test birimlerini kullanır. Yayından sonra `app-ads.txt` gerekir (geliştirici sitesinin kök adresinde).
- [x] **M10 · Game Center ilk sürümde:** Evet (kullanıcı kararı). App Store Connect'te 21 sıralama (20 dünya + toplam yıldız) ve başarımlar tanımlanıp `gameCenter.enabled` açılacak.
- [x] **M10 · Cihazlar arası ilerleme:** CloudKit (iCloud özel veritabanı) ile (kullanıcı kararı; önceki Firebase + Apple/Google ile giriş kararının yerine). Ücretsiz, dış paket yok. Giriş ekranı ve "Giriş yap" düğmesi yok: telefondaki Apple hesabıyla arka planda kendiliğinden eşitlenir; iCloud kapalıysa ilerleme sadece cihazda kalır. Buluttan kayıt gelince bir kez "İlerlemen iCloud'dan geri yüklendi" duyurusu. Ayarlar'da "İlerleme" bölümü: iCloud durumu satırı ve açma/kapama düğmesi, iCloud kapalıysa nasıl açılacağı açıklaması. Uygulamada hesap açılmadığı için hesap silme gerekmez. Game Center ayrı, şimdiki gibi.
- [x] **M10 · Firebase projesi:** Gerek kalmadı (CloudKit seçildi).
- [x] **M10 · Senkronizasyon kuralları:** (kullanıcı kararı) (1) Envanterde son güncellenen kayıt alınır. (2) Devam eden oyunlar buluta gitmez, sadece kalıcı ilerleme. (3) Çıkış yapınca cihazdaki ilerleme kalır. (4) Hesap silinince cihazdaki ilerleme kalır; sadece buluttaki kayıt ve hesap silinir. Yıldız, en iyi skor, albüm, başarım sayaçları ve altın tahta en büyük/birleşim alınarak birleşir; reklam sıklığı cihazda kalır.
- [x] **M10 · Başarım görselleri:** Claude `art/` stilinde çizer (kullanıcı kararı). Kare zemin, ortada daire rozet, kademeli başarımlarda bronz/gümüş/altın halka, oyunun karakterleri sevinçli yüzle; yazı ve sayı yok. Betik `art/achievements.py`, çıktı `store/game-center/achievements/` (19 adet, 1024 x 1024).
- [x] **M10 · Yeni başarımların sayaçları:** 7 yeni başarım (`store/game-center.md` 13-19) `GameConfig.json`'da. Kalıcı sayaçlar GameCore `PlayerStats`'ta (birleşme, taçlı karakter, günlük görev, güçlendirici = geri al + ikinci şans); giriş serisi `LoginStreak.streak`, ödül döngüsünden bağımsız, gün atlanınca biter. "İlk Taç" artık oluşturulan seviye 11 karakteri sayıyor. Eski kayıtlarda sayaçlar 0'dan, seri `lastIndex + 1`'den başlar.
- [x] **M10 · Yıldız eşikleri ve taç:** Yıldızlar 6/8/10. seviyede; 11. seviye haritada taç işareti ve 1/5/10/20 taçlı dünya başarımları (kullanıcı kararı). Game Center puanları en çok 100/başarım ve toplam 1000 kuralına göre yeniden dağıtıldı (`store/game-center.md`).
- [x] **M10 · Açılış tanıtımı:** İlk açılışta bir kez, 4 sayfa (kaydır-birleştir, yıldız ve taç, dünyalar, günlük işler), gerçek karakterlerle; "Geç" her sayfada, Ayarlar > Nasıl oynanır'dan tekrar açılır (kullanıcı kararı). Metinlerde sayı yok, eşikler yapılandırmadan. `Doublo/UI/Onboarding/OnboardingView.swift`.
- [x] **M10 · Yaş aralığı sinyali (Kaliforniya AB 1043, 1 Ocak 2027):** iOS 26+'da reklam SDK'sı başlamadan önce Apple'ın Declared Age Range sinyali bir kez istenir (eşikler `ads.ageGates`: 13 ve 18). Çocuk ve gence izleme izni sorulmaz, AdMob'a yaş işareti (`ageRestrictedTreatment`) ve kişiselleştirilmemiş reklam gider. Paylaşılmazsa ya da sinyal yoksa önceki davranış sürer (uyum denetimi sonrası, kullanıcı onayı). Yetkisi `Doublo.entitlements`. Ebeveynin izni geri çekmesi (`RESCIND_CONSENT` sunucu bildirimi): Doublo'nun sunucusu yok ve oyuncu verisi yalnızca cihazda ve oyuncunun kendi iCloud'unda; izin geri çekilince Apple uygulamanın açılmasını engeller, silinecek sunucu verisi yoktur. Bu yüzden App Store Server Notifications adresi tanımlanmaz (uyum denetimi, 27 Kasım 2026). Xcode 26.3 (iOS 26.2 SDK ve üstü) ile derlenir.
- [x] **M10 · Uyum denetimi (26 Kasım 2026):** kodda kritik risk yok. Mağaza metinlerine destek/gizlilik/pazarlama adresleri eklendi, anahtar kelime tekrarları çıkarıldı, sabit boyutlu simgeler ölçeklenir yapıldı, ekran görüntüleri yeni tasarımla yeniden çekildi. Game Center ve CloudKit Production App Store Connect adımında.
- [x] **M10 · Profil:** Alt menü çubuğunda (Görevler, Hediye, Albüm, Profil, Ayarlar), düğmede oyuncunun avatarı (kullanıcı kararı). Avatar albümde açılmış bir karakterden seçilir; takma ad isteğe bağlı, en çok `profile.nicknameMaxLength` (16) karakter, yalnızca cihazda ve iCloud kaydında (eşitlemede en son değişen geçerli). Sayfada istatistikler (yıldız, taçlı dünya, albüm, birleşme, taçlı karakter, en uzun giriş serisi, günlük görev, kullanılan hak, açık dünya), açık dünyaların en iyi skorları ve 23 başarım (kazanılmayanlar soluk ve kilitli; görseller `Art.xcassets/Achievements`, 240 px). Ayarlar'daki ilerleme özeti Profil'e taşındı.
- [x] **M10 · Günlük görev ekranı:** Üstte günün ilerleme halkası ve gece yarısına geri sayım; her görev kartında görevin resmi (istenen karakter ya da yıldız), ilerleme, ödül ve "Oyna" (oluşturma görevinde o dünya, diğerlerinde en son açılan dünya; kilitliyse "Kilitli"); üçü birden bonusu noktalarla; eldeki haklar altta (kullanıcı onayı). Kurallar ve ödüller değişmedi.
- [x] **M10 · Hediye sayfası ve Ayarlar sadeleşmesi:** Hediye sayfasında üstte uygulama ikonu ve renkli Doublo, art arda giriş serisi, altı gün üçerli iki sırada ve 7. gün tam genişlikte büyük hediye. Ayarlar'da açıklama yazıları kaldırıldı; yalnızca iCloud kapalıyken nasıl açılacağı yazar. Üst çubuktaki toplam yıldız kapsül zeminde (kullanıcı kararı).
- [x] **M10 · Ayarlar yeniden:** Üstte uygulama ikonu, renkli Doublo ve sürüm; satır simgeleri kendi renginde kareler. Yeni: Dil (uygulama içinde 11 dil ve "Telefonun dili"; seçilen dil uygulama yeniden açılınca görünür, bu söylenir), Doublo'yu puanla ve Arkadaşına öner (`store.appStoreID` girilince görünür), İlerlemeyi sıfırla (ebeveyn kilidi + onay; bu cihazdan ve iCloud'dan siler, satın alımlar, reklam sıklığı ve Game Center başarımları kalır; başka cihaz eski ilerlemeyi sonradan geri yükleyebilir) (kullanıcı kararı).
- [x] **M10 · Yaş anketi, korku teması:** "None" (kullanıcı kararı). Cadılar dünyasındaki kafatası, hayalet, vampir ve zombi sevimli, korkutucu değil; derece 4+ kalır.
- [x] **Gönderim öncesi düzeltmeler (3 Aralık 2026, 5.6 reddi sonrası):** "Doublo'yu puanla" Apple'ın puanlama penceresini açar (adres gerekmez). "Arkadaşına öner" yalnızca `store.appStoreID` doluyken görünür; yayından önce App Store sayfası olmadığı (404) için 1.0'da boş, uygulama yayına girince kimlik (6839987007) geri yazılır. Okunamayan kayıt `save.json.bak` olarak yedeklenir. Google'ın test reklam birimleri GameConfig.json'dan çıktı, yalnızca geliştirme derlemesinde kodda. ATT penceresi ilk oyun bitince.
- [x] **İkinci 5.6 reddi (derleme 2, Aralık 2026), gizli kalan özellikler:** Apple özelliğin adını vermedi. Altın tahta seçicide baştan kilitli ve koşuluyla görünür; bütün yıldızlarla kazanılır, Doublo Pro da açar (Pro alınca kendiliğinden seçilmez). "Arkadaşına öner" koddan tamamen çıktı, yayından sonraki güncellemede geri gelebilir. `gameCenter.enabled` ve `store.appStoreID` ayarları kaldırıldı. İnceleme notları bütün özellikleri sayar (kullanıcı kararı).
- [ ] **M10 · Yayın bölgeleri:** Çin anakarası hariç bütün bölgeler (belge Bölüm 11). Fiyat: ücretsiz.
- [x] **M7 · Ödüllü reklam akışı:** Hak bitince "Geri al" ve "İkinci şans" düğmeleri reklam simgesine döner; izlenince +1 hak eklenir ve hemen kullanılır.
- [x] **M7 · Ebeveyn kilidi kapsamı:** Sadece satın almadan önce. "Satın alımları geri yükle" kilitsiz.
- [x] **Fiyatlar (reklamsız paket):** 4,99 $, Türkiye 199,99 TL. Diğer bölgeler App Store Connect'te 4,99 $ fiyat basamağına göre.

---

## 16. Sonraki güncellemeler (ilk sürümde yok)

- Zamanlı mod (2 dakikada en yüksek skor)
- Günün tahtası (herkes aynı başlangıçla, dünya sıralaması)
- Büyük tahta (5x5)
- Sezon etkinlikleri (yılbaşı, yaz, bayram dünyaları)
- Aile modu (aynı cihazda sırayla)
- Doublo Pro paketi, güçlendirici paketleri, kozmetikler
- iCloud ile cihazlar arası ilerleme senkronizasyonu
- Yeni diller (Arapça dahil, sağdan sola düzen desteğiyle)

---

## 17. Claude Code için çalışma talimatları

Bu bölüm, projeyi Claude Code ile geliştirirken uyulacak kurallardır.

1. **Önce bu belgeyi oku.** Her yeni görevde ilgili bölüme bak.
2. **Aşama aşama ilerle** (Bölüm 14). Bir aşama bitmeden diğerine geçme. Her aşamanın sonunda ne yapıldığını kısaca özetle.
3. **Oyun kurallarını değiştirme.** Bölüm 3'teki kurallar bir değişiklik gerektiriyorsa önce sor.
4. **GameCore için önce test yaz**, sonra kodu. Testler geçmeden aşama bitmiş sayılmaz.
5. **Bağımlılık ekleme.** Sadece Google Mobile Ads SDK var. Başka bir şey gerekiyorsa önce sor.
6. **Düz metin yazma.** Ekranda görünen her metin String Catalog'dan gelir.
7. **Sihirli sayı kullanma.** Eşikler, süreler ve ödüller yapılandırma dosyasında durur.
8. **Görseller:** Final görseller gelene kadar emoji yer tutucularla çalış. Görsel üretimi `art/gen.py` ile yapılır, stil kuralları Bölüm 5'tedir.
9. **Reklam ve satın almayı protokol arkasında tut.** Geliştirme sırasında Google'ın test reklam kimliklerini ve StoreKit yapılandırma dosyasını (sandbox) kullan. Gerçek reklam kimlikleri sadece yayın sürümünde.
10. **Belgede olmayan bir karar gerekiyorsa** uydurma. Bölüm 15'e ekle ve sor.
