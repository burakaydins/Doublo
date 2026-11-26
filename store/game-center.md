# Game Center: App Store Connect'e girilecekler

App Store Connect → Uygulama → **Services → Game Center** bölümüne girilir (belge 9.4).
Kimlikler `Doublo/Resources/GameConfig.json` → `gameCenter` ile aynı olmalı; bir harf farkı skorun gitmemesine yol açar.
Hepsi tanımlanınca `gameCenter.enabled` `true` yapılır. Yetki dosyası (`Doublo.entitlements`) hazır.

Önce: **App Store Connect → Uygulama → Distribution → (sürüm) → Game Center** kutusunu işaretle, sonra aşağıdakileri ekle.

## Sıralamalar (Leaderboards): 21 adet

Hepsi aynı ayarla:
- Tür: **Classic**
- Score Format Type: **Integer**
- Score Submission Type: **Best Score** (oyun her hamlede skor gönderir, Game Center en iyisini tutar)
- Sort Order: **High to Low**
- Score Range: boş bırak
- Localization: English (U.S.) ve Turkish. Formatter Suffix: ` points` / ` puan` (yıldız tablosunda ` stars` / ` yıldız`)

| # | Leaderboard ID | Reference Name | English | Türkçe |
|---|---|---|---|---|
| 1 | `com.burakaydin.doublo.lb.fruit` | World Fruit | Fruit | Meyve |
| 2 | `com.burakaydin.doublo.lb.animal` | World Animal | Animals | Hayvanlar |
| 3 | `com.burakaydin.doublo.lb.sea` | World Sea | Sea | Deniz |
| 4 | `com.burakaydin.doublo.lb.space` | World Space | Space | Uzay |
| 5 | `com.burakaydin.doublo.lb.evolution` | World Evolution | Evolution | Evrim |
| 6 | `com.burakaydin.doublo.lb.stoneage` | World Stone Age | Stone Age | Taş Devri |
| 7 | `com.burakaydin.doublo.lb.transport` | World Transport | Transport | Ulaşım |
| 8 | `com.burakaydin.doublo.lb.sweets` | World Sweets | Sweets | Tatlılar |
| 9 | `com.burakaydin.doublo.lb.fastfood` | World Fast Food | Fast Food | Fast Food |
| 10 | `com.burakaydin.doublo.lb.plants` | World Plants | Plants | Bitkiler |
| 11 | `com.burakaydin.doublo.lb.birds` | World Birds | Birds | Kuşlar |
| 12 | `com.burakaydin.doublo.lb.weather` | World Weather | Weather | Hava |
| 13 | `com.burakaydin.doublo.lb.sports` | World Sports | Sports | Spor |
| 14 | `com.burakaydin.doublo.lb.treasure` | World Treasure | Treasure | Hazine |
| 15 | `com.burakaydin.doublo.lb.buildings` | World Buildings | Buildings | Binalar |
| 16 | `com.burakaydin.doublo.lb.music` | World Music | Music | Müzik |
| 17 | `com.burakaydin.doublo.lb.faces` | World Faces | Faces | Suratlar |
| 18 | `com.burakaydin.doublo.lb.winter` | World Winter | Winter | Kış |
| 19 | `com.burakaydin.doublo.lb.witches` | World Witches | Witches | Cadılar |
| 20 | `com.burakaydin.doublo.lb.tech` | World Technology | Technology | Teknoloji |
| 21 | `com.burakaydin.doublo.lb.stars` | Total Stars | Total Stars | Toplam Yıldız |

Toplam yıldız en fazla 60'tır (20 dünya × 3 yıldız). İstersen Score Range 0–60 girilebilir; yeni dünya eklenince güncellemek gerekir, o yüzden boş bırakmak daha kolay.

İsteğe bağlı: sıralama grubu (Leaderboard Set) gerekmez.

## Başarımlar (Achievements): 12 adet

Hepsi: **Hidden: No**, **Achievable More Than Once: No**.
Her başarım için **görsel zorunlu**: `store/game-center/achievements/` altındaki 1024 x 1024 PNG'ler (`cd art && python3 achievements.py` ile üretilir).
Puanlar öneridir. Apple kuralı: bir başarım en çok 100 puan, uygulamanın toplamı en çok 1000. Bu tabloda 700; sonraki başarımlar 140, taçlı dünyalar 160; genel toplam 1000.

| # | Achievement ID | Reference Name | Eşik | Puan | Görsel |
|---|---|---|---|---|---|
| 1 | `com.burakaydin.doublo.ach.firstMerge` | First Merge | 1 birleşme | 5 | `firstMerge.png` |
| 2 | `com.burakaydin.doublo.ach.firstStar` | First Star | 1 yıldız | 10 | `firstStar.png` |
| 3 | `com.burakaydin.doublo.ach.worlds5` | Worlds 5 | 5 dünya açık | 40 | `worlds5.png` |
| 4 | `com.burakaydin.doublo.ach.worlds10` | Worlds 10 | 10 dünya açık | 80 | `worlds10.png` |
| 5 | `com.burakaydin.doublo.ach.worlds20` | Worlds 20 | 20 dünya açık | 100 | `worlds20.png` |
| 6 | `com.burakaydin.doublo.ach.firstCrown` | First Crown | 1 taçlı karakter (seviye 11) | 40 | `firstCrown.png` |
| 7 | `com.burakaydin.doublo.ach.stars30` | Stars 30 | 30 yıldız | 80 | `stars30.png` |
| 8 | `com.burakaydin.doublo.ach.stars60` | Stars 60 | 60 yıldız | 100 | `stars60.png` |
| 9 | `com.burakaydin.doublo.ach.collection50` | Collection 50 | Albümde 50 karakter | 40 | `collection50.png` |
| 10 | `com.burakaydin.doublo.ach.collection110` | Collection 110 | Albümde 110 karakter | 80 | `collection110.png` |
| 11 | `com.burakaydin.doublo.ach.collection220` | Collection 220 | Albümde 220 karakter | 100 | `collection220.png` |
| 12 | `com.burakaydin.doublo.ach.login7` | Login Streak 7 | 7 gün art arda giriş | 25 | `login7.png` |

### Başarım metinleri

App Store Connect her dil için üç alan ister: Title, Pre-earned Description (kazanılmadan önce), Earned Description (kazanınca).

| # | English: Title / Pre-earned / Earned | Türkçe: Başlık / Kazanmadan önce / Kazanınca |
|---|---|---|
| 1 | First Merge / Merge two characters. / You made your first merge! | İlk Birleşme / İki karakteri birleştir. / İlk birleşmeni yaptın! |
| 2 | First Star / Earn a star in any world. / You earned your first star! | İlk Yıldız / Herhangi bir dünyada yıldız kazan. / İlk yıldızını kazandın! |
| 3 | Explorer / Unlock 5 worlds. / You unlocked 5 worlds! | Kâşif / 5 dünya aç. / 5 dünya açtın! |
| 4 | Traveler / Unlock 10 worlds. / You unlocked 10 worlds! | Gezgin / 10 dünya aç. / 10 dünya açtın! |
| 5 | World Master / Unlock all 20 worlds. / You unlocked all 20 worlds! | Dünya Ustası / 20 dünyanın hepsini aç. / 20 dünyanın hepsini açtın! |
| 6 | First Crown / Create a crowned character. / You created your first crowned character! | İlk Taç / Taçlı bir karakter oluştur. / İlk taçlı karakterini oluşturdun! |
| 7 | Star Collector / Earn 30 stars. / You earned 30 stars! | Yıldız Toplayıcı / 30 yıldız kazan. / 30 yıldız kazandın! |
| 8 | Star Champion / Earn 60 stars. / You earned 60 stars! | Yıldız Şampiyonu / 60 yıldız kazan. / 60 yıldız kazandın! |
| 9 | Collector / Discover 50 characters. / You discovered 50 characters! | Koleksiyoncu / 50 karakter keşfet. / 50 karakter keşfettin! |
| 10 | Half the Album / Discover 110 characters. / You filled half the album! | Albümün Yarısı / 110 karakter keşfet. / Albümün yarısını doldurdun! |
| 11 | Full Album / Discover all 220 characters. / You discovered every character! | Tam Albüm / 220 karakterin hepsini keşfet. / Bütün karakterleri keşfettin! |
| 12 | Loyal Friend / Play 7 days in a row. / You played 7 days in a row! | Sadık Dost / 7 gün art arda oyna. / 7 gün art arda oynadın! |

"20 dünya" ve "220 karakter" sayıları başarım metninde durabilir (mağaza açıklamasında dünya sayısı yazılmıyor, belge M9 notu). Yeni dünya eklenince bu başarımlar değişmez (belge 9.4).

### Sonraki başarımlar (sayaçlar oyunda)

Sayaçlar oyunda hazır; bunlar da App Store Connect'e girilir. 

| # | Achievement ID | Reference Name | Eşik | Puan | Görsel |
|---|---|---|---|---|---|
| 13 | `com.burakaydin.doublo.ach.merges100` | Merges 100 | Toplam 100 birleşme | 10 | `merges100.png` |
| 14 | `com.burakaydin.doublo.ach.merges1000` | Merges 1000 | Toplam 1000 birleşme | 25 | `merges1000.png` |
| 15 | `com.burakaydin.doublo.ach.crowns5` | Crowns 5 | 5 taçlı karakter | 20 | `crowns5.png` |
| 16 | `com.burakaydin.doublo.ach.crowns20` | Crowns 20 | 20 taçlı karakter | 35 | `crowns20.png` |
| 17 | `com.burakaydin.doublo.ach.login30` | Login Streak 30 | 30 gün art arda giriş | 25 | `login30.png` |
| 18 | `com.burakaydin.doublo.ach.dailyTasks10` | Daily Tasks 10 | 10 günlük görev tamamlama | 15 | `dailyTasks10.png` |
| 19 | `com.burakaydin.doublo.ach.powerUps10` | Power-ups 10 | 10 güçlendirici kullanma | 10 | `powerUps10.png` |
| 20 | `com.burakaydin.doublo.ach.crownedWorlds1` | Crowned Worlds 1 | 1 dünyada taçlı karakter | 10 | `crownedWorlds1.png` |
| 21 | `com.burakaydin.doublo.ach.crownedWorlds5` | Crowned Worlds 5 | 5 dünyada taçlı karakter | 30 | `crownedWorlds5.png` |
| 22 | `com.burakaydin.doublo.ach.crownedWorlds10` | Crowned Worlds 10 | 10 dünyada taçlı karakter | 50 | `crownedWorlds10.png` |
| 23 | `com.burakaydin.doublo.ach.crownedWorlds20` | Crowned Worlds 20 | 20 dünyada taçlı karakter | 70 | `crownedWorlds20.png` |

| # | English: Title / Pre-earned / Earned | Türkçe: Başlık / Kazanmadan önce / Kazanınca |
|---|---|---|
| 13 | Busy Hands / Make 100 merges. / You made 100 merges! | Usta Eller / 100 birleşme yap. / 100 birleşme yaptın! |
| 14 | Merge Master / Make 1000 merges. / You made 1000 merges! | Birleşme Ustası / 1000 birleşme yap. / 1000 birleşme yaptın! |
| 15 | Crown Hunter / Create 5 crowned characters. / You created 5 crowned characters! | Taç Avcısı / 5 taçlı karakter oluştur. / 5 taçlı karakter oluşturdun! |
| 16 | Crown Collector / Create 20 crowned characters. / You created 20 crowned characters! | Taç Koleksiyoncusu / 20 taçlı karakter oluştur. / 20 taçlı karakter oluşturdun! |
| 17 | Best Friend / Play 30 days in a row. / You played 30 days in a row! | En Yakın Dost / 30 gün art arda oyna. / 30 gün art arda oynadın! |
| 18 | Task Master / Complete 10 daily tasks. / You completed 10 daily tasks! | Görev Ustası / 10 günlük görev tamamla. / 10 günlük görev tamamladın! |
| 19 | Power Player / Use 10 power-ups. / You used 10 power-ups! | Güç Oyuncusu / 10 güçlendirici kullan. / 10 güçlendirici kullandın! |
| 20 | Royal World / Create a crowned character in a world. / A world got its crown! | Taçlı Dünya / Bir dünyada taçlı karakter oluştur. / Bir dünya tacını aldı! |
| 21 | Five Crowns / Crown 5 worlds. / You crowned 5 worlds! | Beş Taç / 5 dünyayı taçlandır. / 5 dünyayı taçlandırdın! |
| 22 | Ten Crowns / Crown 10 worlds. / You crowned 10 worlds! | On Taç / 10 dünyayı taçlandır. / 10 dünyayı taçlandırdın! |
| 23 | Crown of Worlds / Crown all 20 worlds. / You crowned every world! | Dünyaların Tacı / 20 dünyanın hepsini taçlandır. / Bütün dünyaları taçlandırdın! |

## Açıldıktan sonra deneme
1. `GameConfig.json` → `gameCenter.enabled: true`.
2. Telefonda Ayarlar → Game Center → **Sandbox** hesabıyla giriş (geliştirme sürümü sandbox ortamını kullanır).
3. Bir hamle yap: Game Center panelinde Meyve sıralamasında skor ve "İlk Birleşme" başarımı görünmeli.
