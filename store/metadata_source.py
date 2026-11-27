#!/usr/bin/env python3
"""App Store metinleri (belge Bölüm 11 ve 14/M9). Tek kaynak bu dosya.

`python3 store/metadata_source.py` → store/metadata/<dil>/*.txt dosyalarını yazar ve
Apple'ın uzunluk sınırlarını kontrol eder. Klasör adları App Store Connect dil kodlarıdır.

Kurallar: oyun "herkes için bulmaca" diye anlatılır (çocuk oyunu diye değil); dünya sayısı yazılmaz
(sonradan dünya eklenecek); Game Center kapalı olduğu için sıralama/başarımdan söz edilmez.
"""
from pathlib import Path

LIMITS = {"name": 30, "subtitle": 30, "promotional_text": 170, "keywords": 100, "description": 4000}
NAME = "Double It: Doublo"
# App Store Connect'te ad her dilde benzersiz olmalı; yeni eklenen dillerde "Double It: Doublo" reddedildi.
NAMES = {
    "de-DE": "Doublo: Verdopple es!",
    "fr-FR": "Doublo: Doublez-le !",
    "it": "Doublo: Raddoppialo!",
    "pt-BR": "Doublo: Dobre isso!",
    "es-ES": "Doublo: Duplícalo",
    "ko": "Doublo: 더블 합치기 퍼즐",
    "ja": "Doublo: キャラ合体パズル",
    "zh-Hans": "Doublo: 角色翻倍合成",
    "zh-Hant": "Doublo: 角色加倍合成",
}

M = {
"en-US": {
"subtitle": "Merge Puzzle Worlds",
"promotional_text": "Swipe, match and merge cute characters to grow them into crowned champions. Collect stars, unlock new worlds and fill your album!",
"keywords": "combine,crown,swipe,match,tiles,cute,characters,brain,casual,relaxing,offline,collect,album",
"description": """Swipe. Merge. Watch them grow!

Doublo is a cozy merge puzzle with a twist: instead of numbers, every tile is a cute character. Swipe the board, bring two identical characters together and they merge into the next one. Keep merging until you reach the crowned champion of the world!

HOW TO PLAY
• Swipe in any direction to slide every character on the board.
• Two identical characters touch? They merge into a bigger one.
• A new character appears after every move. Keep space free and plan ahead.
• Reach the crown at the top level to master the world.

WORLDS TO EXPLORE
Every world has its own characters, board, merge effects and lively background. Earn stars to unlock the next world, and discover what grows from what.

EVERY DAY SOMETHING NEW
• Three daily tasks with rewards, plus a bonus for finishing them all.
• A daily gift that grows each day you come back.

COLLECTION ALBUM
Every new character you create goes into your album. Can you find them all?

FRIENDLY BY DESIGN
• No "game over" gloom: the characters just look a little worried.
• Undo a move or get a second chance when the board fills up.
• Play offline, anytime.
• Optional one-time purchases: remove ads between games, unlock a pack of special boards, or get Doublo Pro (no ads, a daily bonus, every board and every world).

Simple to learn, satisfying to master. Start merging!"""},
"tr": {
"subtitle": "Birleştirme Bulmaca Dünyaları",
"promotional_text": "Kaydır, eşleştir ve sevimli karakterleri birleştirerek taçlı şampiyonlara dönüştür. Yıldız topla, yeni dünyaları aç, albümünü doldur!",
"keywords": "birleştir,taç,kaydır,eşleştir,karo,sevimli,karakter,zeka,rahatlatıcı,çevrimdışı,albüm",
"description": """Kaydır. Birleştir. Büyümelerini izle!

Doublo, sayılar yerine sevimli karakterlerle oynanan keyifli bir birleştirme bulmacası. Tahtayı kaydır, iki aynı karakteri buluştur, bir sonrakine dönüşsünler. Dünyanın taçlı şampiyonuna ulaşana kadar birleştirmeye devam et!

NASIL OYNANIR
• Herhangi bir yöne kaydırınca tahtadaki bütün karakterler kayar.
• İki aynı karakter buluşursa daha büyük bir karaktere dönüşür.
• Her hamleden sonra yeni bir karakter gelir. Yer açık tut, önceden düşün.
• En üst seviyedeki taça ulaş, dünyanın ustası ol.

KEŞFEDİLECEK DÜNYALAR
Her dünyanın kendine özel karakterleri, tahtası, birleşme efektleri ve canlı bir arka planı var. Yıldız kazan, sonraki dünyayı aç, neyin neye dönüştüğünü keşfet.

HER GÜN YENİ BİR ŞEY
• Ödüllü üç günlük görev, hepsini bitirene bonus.
• Her gün geri geldikçe büyüyen günlük hediye.

KOLEKSİYON ALBÜMÜ
Oluşturduğun her yeni karakter albümüne girer. Hepsini bulabilecek misin?

DOST CANLISI TASARIM
• "Kaybettin" yok: karakterler sadece biraz endişelenir.
• Bir hamleyi geri al ya da tahta dolunca ikinci şans kullan.
• İnternetsiz, istediğin zaman oyna.
• İsteğe bağlı tek seferlik satın almalar: oyun aralarındaki reklamları kaldır, özel tahta paketini aç ya da Doublo Pro'yu al (reklamsız, günlük bonus, bütün tahtalar ve dünyalar).

Öğrenmesi kolay, ustalaşması keyifli. Birleştirmeye başla!"""},
"de-DE": {
"subtitle": "Merge-Puzzle-Welten",
"promotional_text": "Wische, kombiniere und verschmelze süße Figuren, bis sie zu gekrönten Champions werden. Sammle Sterne, entdecke neue Welten und fülle dein Album!",
"keywords": "verbinden,krone,wischen,kombinieren,kacheln,süß,figuren,denkspiel,entspannend,offline,album",
"description": """Wischen. Verschmelzen. Wachsen sehen!

Doublo ist ein gemütliches Merge-Puzzle mit einem Twist: Statt Zahlen ist jede Kachel eine süße Figur. Wische über das Brett, bring zwei gleiche Figuren zusammen und sie verschmelzen zur nächsten. Mach weiter, bis du den gekrönten Champion der Welt erreichst!

SO WIRD GESPIELT
• Wische in eine beliebige Richtung, um alle Figuren zu verschieben.
• Treffen sich zwei gleiche Figuren, werden sie zu einer größeren.
• Nach jedem Zug erscheint eine neue Figur. Halte Platz frei und plane voraus.
• Erreiche die Krone auf der höchsten Stufe und meistere die Welt.

WELTEN ZUM ENTDECKEN
Jede Welt hat eigene Figuren, ein eigenes Brett, eigene Effekte und einen lebendigen Hintergrund. Sammle Sterne, schalte die nächste Welt frei und finde heraus, was woraus wächst.

JEDEN TAG ETWAS NEUES
• Drei Tagesaufgaben mit Belohnungen und ein Bonus, wenn du alle schaffst.
• Ein Tagesgeschenk, das jeden Tag wächst, an dem du wiederkommst.

SAMMELALBUM
Jede neue Figur landet in deinem Album. Findest du sie alle?

FREUNDLICH GESTALTET
• Kein trübes „Game Over“: Die Figuren schauen nur ein bisschen besorgt.
• Mach einen Zug rückgängig oder nutze eine zweite Chance, wenn das Brett voll ist.
• Spiele offline, jederzeit.
• Optionale Einmalkäufe: Werbung zwischen den Spielen entfernen, ein Paket besonderer Bretter freischalten oder Doublo Pro holen (keine Werbung, täglicher Bonus, alle Bretter und Welten).

Leicht zu lernen, herrlich zu meistern. Los geht’s!"""},
"es-ES": {
"subtitle": "Mundos de puzles de fusión",
"promotional_text": "Desliza, empareja y fusiona personajes adorables hasta convertirlos en campeones coronados. ¡Gana estrellas, desbloquea mundos y completa tu álbum!",
"keywords": "fusionar,puzle,deslizar,emparejar,fichas,adorable,personajes,mente,relajante,sin conexión",
"description": """Desliza. Fusiona. ¡Míralos crecer!

Doublo es un acogedor puzle de fusión con un giro: en lugar de números, cada ficha es un personaje adorable. Desliza el tablero, junta dos personajes iguales y se fusionarán en el siguiente. ¡Sigue fusionando hasta llegar al campeón coronado del mundo!

CÓMO SE JUEGA
• Desliza en cualquier dirección para mover todos los personajes.
• ¿Se tocan dos personajes iguales? Se fusionan en uno más grande.
• Tras cada movimiento aparece un personaje nuevo. Deja espacio y piensa con antelación.
• Llega a la corona del nivel más alto y domina el mundo.

MUNDOS POR DESCUBRIR
Cada mundo tiene sus propios personajes, tablero, efectos y un fondo lleno de vida. Gana estrellas para desbloquear el siguiente mundo y descubre qué se convierte en qué.

ALGO NUEVO CADA DÍA
• Tres tareas diarias con premios y un bonus por completarlas todas.
• Un regalo diario que crece cada día que vuelves.

ÁLBUM DE COLECCIÓN
Cada personaje nuevo que creas va a tu álbum. ¿Podrás encontrarlos todos?

PENSADO PARA DISFRUTAR
• Nada de «game over» triste: los personajes solo se preocupan un poco.
• Deshaz un movimiento o usa una segunda oportunidad cuando el tablero se llena.
• Juega sin conexión, cuando quieras.
• Compras únicas opcionales: quita los anuncios entre partidas, desbloquea un pack de tableros especiales o consigue Doublo Pro (sin anuncios, bonus diario, todos los tableros y mundos).

Fácil de aprender, genial de dominar. ¡A fusionar!"""},
"fr-FR": {
"subtitle": "Mondes de puzzle à fusionner",
"promotional_text": "Glisse, associe et fusionne d'adorables personnages pour en faire des champions couronnés. Gagne des étoiles, débloque des mondes et remplis ton album !",
"keywords": "fusion,couronne,glisser,associer,tuiles,mignon,personnages,réflexion,relaxant,hors ligne",
"description": """Glisse. Fusionne. Regarde-les grandir !

Doublo est un puzzle de fusion tout doux avec une particularité : au lieu de chiffres, chaque tuile est un adorable personnage. Fais glisser le plateau, réunis deux personnages identiques et ils fusionnent en un nouveau. Continue jusqu'à atteindre le champion couronné du monde !

COMMENT JOUER
• Glisse dans n'importe quelle direction pour déplacer tous les personnages.
• Deux personnages identiques se touchent ? Ils fusionnent en un plus grand.
• Un nouveau personnage apparaît après chaque coup. Garde de la place et anticipe.
• Atteins la couronne au plus haut niveau pour maîtriser le monde.

DES MONDES À EXPLORER
Chaque monde a ses propres personnages, son plateau, ses effets et un décor plein de vie. Gagne des étoiles pour débloquer le monde suivant et découvre ce qui devient quoi.

DU NOUVEAU CHAQUE JOUR
• Trois tâches du jour avec des récompenses, et un bonus si tu les termines toutes.
• Un cadeau du jour qui grandit chaque jour où tu reviens.

ALBUM DE COLLECTION
Chaque nouveau personnage que tu crées rejoint ton album. Sauras-tu tous les trouver ?

PENSÉ POUR LE PLAISIR
• Pas de « game over » déprimant : les personnages ont juste l'air un peu inquiets.
• Annule un coup ou profite d'une seconde chance quand le plateau est plein.
• Joue hors ligne, quand tu veux.
• Achats uniques facultatifs : supprime les pubs entre les parties, débloque un pack de plateaux spéciaux ou prends Doublo Pro (sans pubs, bonus quotidien, tous les plateaux et mondes).

Simple à apprendre, réjouissant à maîtriser. À toi de fusionner !"""},
"it": {
"subtitle": "Mondi puzzle da unire",
"promotional_text": "Scorri, abbina e unisci personaggi adorabili fino a trasformarli in campioni incoronati. Raccogli stelle, sblocca nuovi mondi e completa l'album!",
"keywords": "unisci,corona,scorri,abbina,tessere,carino,personaggi,logica,rilassante,offline,album",
"description": """Scorri. Unisci. Guardali crescere!

Doublo è un puzzle di fusione rilassante con una novità: al posto dei numeri, ogni tessera è un personaggio adorabile. Scorri il tabellone, avvicina due personaggi uguali e si uniranno nel successivo. Continua finché non raggiungi il campione incoronato del mondo!

COME SI GIOCA
• Scorri in qualsiasi direzione per spostare tutti i personaggi.
• Due personaggi uguali si toccano? Diventano uno più grande.
• Dopo ogni mossa arriva un nuovo personaggio. Lascia spazio e pensa in anticipo.
• Raggiungi la corona al livello più alto e domina il mondo.

MONDI DA ESPLORARE
Ogni mondo ha i suoi personaggi, il suo tabellone, i suoi effetti e uno sfondo pieno di vita. Guadagna stelle per sbloccare il mondo successivo e scopri cosa diventa cosa.

OGNI GIORNO QUALCOSA DI NUOVO
• Tre sfide del giorno con premi e un bonus se le completi tutte.
• Un regalo del giorno che cresce ogni giorno in cui torni.

ALBUM DELLA COLLEZIONE
Ogni nuovo personaggio che crei finisce nel tuo album. Riuscirai a trovarli tutti?

PENSATO PER DIVERTIRSI
• Niente «game over» triste: i personaggi sono solo un po' preoccupati.
• Annulla una mossa o usa una seconda possibilità quando il tabellone è pieno.
• Gioca offline, quando vuoi.
• Acquisti unici facoltativi: rimuovi gli annunci tra le partite, sblocca un pacchetto di plance speciali o prendi Doublo Pro (senza pubblicità, bonus giornaliero, tutte le plance e i mondi).

Facile da imparare, bellissimo da padroneggiare. Inizia a unire!"""},
"pt-BR": {
"subtitle": "Mundos de quebra-cabeça",
"promotional_text": "Deslize, combine e junte personagens fofos até virarem campeões coroados. Ganhe estrelas, desbloqueie novos mundos e complete seu álbum!",
"keywords": "juntar,puzzle,deslizar,combinar,peças,fofo,personagens,raciocínio,relaxante,offline,álbum",
"description": """Deslize. Junte. Veja crescer!

Doublo é um quebra-cabeça de juntar peças aconchegante com um diferencial: em vez de números, cada peça é um personagem fofo. Deslize o tabuleiro, junte dois personagens iguais e eles viram o próximo. Continue juntando até chegar ao campeão coroado do mundo!

COMO JOGAR
• Deslize em qualquer direção para mover todos os personagens.
• Dois personagens iguais se encontraram? Eles viram um maior.
• Depois de cada jogada aparece um novo personagem. Deixe espaço e pense à frente.
• Chegue à coroa no nível mais alto e domine o mundo.

MUNDOS PARA EXPLORAR
Cada mundo tem seus próprios personagens, tabuleiro, efeitos e um fundo cheio de vida. Ganhe estrelas para desbloquear o próximo mundo e descubra o que vira o quê.

ALGO NOVO A CADA DIA
• Três tarefas diárias com prêmios e um bônus por completar todas.
• Um presente diário que cresce a cada dia que você volta.

ÁLBUM DE COLEÇÃO
Cada personagem novo que você cria vai para o seu álbum. Consegue encontrar todos?

FEITO PARA SE DIVERTIR
• Nada de "game over" triste: os personagens só ficam um pouco preocupados.
• Desfaça uma jogada ou use uma segunda chance quando o tabuleiro encher.
• Jogue offline, quando quiser.
• Compras únicas opcionais: remova os anúncios entre as partidas, desbloqueie um pacote de tabuleiros especiais ou pegue o Doublo Pro (sem anúncios, bônus diário, todos os tabuleiros e mundos).

Fácil de aprender, gostoso de dominar. Comece a juntar!"""},
"ja": {
"subtitle": "かわいいキャラの合体パズル",
"promotional_text": "スワイプして同じキャラを合体させよう。どんどん育てて王冠のチャンピオンへ!スターを集めて新しいワールドを開き、アルバムをうめよう。",
"keywords": "合体,パズル,スワイプ,マージ,タイル,かわいい,キャラ,脳トレ,癒し,オフライン,図鑑,コレクション",
"description": """スワイプ。合体。どんどん育つ!

Doublo(ダブロ)は、数字のかわりにかわいいキャラクターで遊ぶ、ほっとする合体パズルです。ボードをスワイプして同じキャラを2つくっつけると、次のキャラに合体!ワールドの王冠チャンピオンを目指して合体を続けよう。

遊び方
• 好きな方向にスワイプすると、ボードのキャラ全員が動きます。
• 同じキャラ同士がぶつかると、ひとつ大きなキャラに合体。
• 1手ごとに新しいキャラが登場。スペースを空けて先を読もう。
• いちばん上のレベルの王冠に届けば、そのワールドを制覇!

いろいろなワールド
ワールドごとにキャラ、ボード、合体エフェクト、動く背景がちがいます。スターを集めて次のワールドを開き、何が何に育つのか見つけよう。

毎日あたらしい楽しみ
• ごほうび付きのデイリーミッションが3つ。全部クリアでボーナス。
• 毎日来るほど大きくなるデイリーギフト。

コレクションアルバム
新しく作ったキャラはアルバムに登録されます。全部集められるかな?

やさしいデザイン
• 「ゲームオーバー」の暗さはなし。キャラが少し心配そうな顔をするだけ。
• 1手戻したり、ボードがいっぱいになったらセカンドチャンスも。
• オフラインでいつでも遊べます。
• 1回きりの購入(任意):ゲームの合間の広告をなくす、とくべつなボードのパック、または Doublo Pro(広告なし・まいにちボーナス・すべてのボードとワールド)。

かんたんに始められて、奥が深い。さあ、合体しよう!"""},
"ko": {
"subtitle": "귀여운 캐릭터 합치기 퍼즐",
"promotional_text": "밀고, 맞추고, 귀여운 캐릭터를 합쳐서 왕관 쓴 챔피언으로 키워 보세요. 별을 모아 새 월드를 열고 앨범을 채워요!",
"keywords": "합치기,퍼즐,머지,스와이프,타일,귀여운,캐릭터,두뇌,힐링,오프라인,도감,수집",
"description": """밀고. 합치고. 자라는 걸 지켜봐요!

Doublo는 숫자 대신 귀여운 캐릭터로 즐기는 편안한 합치기 퍼즐이에요. 게임판을 밀어서 똑같은 캐릭터 두 개를 만나게 하면 다음 캐릭터로 합쳐져요. 월드의 왕관 챔피언이 될 때까지 계속 합쳐 보세요!

플레이 방법
• 아무 방향으로 밀면 게임판의 모든 캐릭터가 움직여요.
• 똑같은 캐릭터가 만나면 더 큰 캐릭터로 합쳐져요.
• 한 번 움직일 때마다 새 캐릭터가 나와요. 자리를 비워 두고 미리 생각하세요.
• 가장 높은 레벨의 왕관에 닿으면 그 월드를 정복해요.

탐험할 월드
월드마다 캐릭터, 게임판, 합치기 효과, 움직이는 배경이 달라요. 별을 모아 다음 월드를 열고 무엇이 무엇으로 자라는지 알아보세요.

매일 새로운 즐거움
• 보상이 있는 일일 미션 3개, 모두 끝내면 보너스.
• 매일 올수록 커지는 일일 선물.

수집 앨범
새로 만든 캐릭터는 모두 앨범에 들어가요. 전부 찾을 수 있을까요?

편안한 디자인
• 우울한 "게임 오버"는 없어요. 캐릭터들이 조금 걱정스러운 표정을 지을 뿐이에요.
• 한 수 되돌리기, 게임판이 꽉 차면 두 번째 기회도 있어요.
• 오프라인으로 언제든 즐겨요.
• 선택 사항인 1회 구매: 게임 사이 광고 제거, 특별 보드 팩, 또는 Doublo Pro(광고 없음, 매일 보너스, 모든 보드와 월드).

배우기 쉽고, 할수록 재미있어요. 지금 합쳐 보세요!"""},
"zh-Hans": {
"subtitle": "萌系角色合成益智游戏",
"promotional_text": "滑动、配对、合成可爱的角色，把它们一步步养成戴王冠的冠军！收集星星，解锁新世界，填满你的图鉴。",
"keywords": "合成,益智,滑动,消除,方块,可爱,角色,休闲,解压,离线,图鉴,收集,动脑",
"description": """滑动。合成。看它们长大！

Doublo 是一款温馨的合成益智游戏：每个方块都不是数字，而是可爱的角色。滑动棋盘，让两个相同的角色碰在一起，它们就会合成下一个角色。一直合成下去，直到遇见这个世界戴王冠的冠军！

玩法
• 向任意方向滑动，棋盘上所有角色都会移动。
• 两个相同的角色相遇，就会合成一个更大的角色。
• 每走一步都会出现一个新角色。留出空间，提前规划。
• 达到最高等级的王冠，征服这个世界。

等你探索的世界
每个世界都有自己的角色、棋盘、合成特效和生动的背景。获得星星解锁下一个世界，看看什么会变成什么。

每天都有新鲜事
• 三个带奖励的每日任务，全部完成还有额外奖励。
• 每天回来，每日礼物就会越来越大。

收藏图鉴
你合成的每个新角色都会收入图鉴。你能全部集齐吗？

贴心的设计
• 没有沮丧的"游戏结束":角色们只是露出有点担心的表情。
• 可以撤销一步，棋盘满了还能使用第二次机会。
• 随时离线畅玩。
• 可选的一次性购买：移除对局之间的广告、解锁特别棋盘礼包，或获取 Doublo Pro（无广告、每日奖励、全部棋盘和世界）。

上手简单，越玩越有趣。快来合成吧！"""},
"zh-Hant": {
"subtitle": "萌系角色合成益智遊戲",
"promotional_text": "滑動、配對、合成可愛的角色，把它們一步步養成戴王冠的冠軍！收集星星，解鎖新世界，填滿你的圖鑑。",
"keywords": "合成,益智,滑動,消除,方塊,可愛,角色,休閒,紓壓,離線,圖鑑,收集,動腦",
"description": """滑動。合成。看它們長大！

Doublo 是一款溫馨的合成益智遊戲：每個方塊都不是數字，而是可愛的角色。滑動棋盤，讓兩個相同的角色碰在一起，它們就會合成下一個角色。一直合成下去，直到遇見這個世界戴王冠的冠軍！

玩法
• 往任意方向滑動，棋盤上所有角色都會移動。
• 兩個相同的角色相遇，就會合成一個更大的角色。
• 每走一步都會出現一個新角色。留出空間，提前規劃。
• 達到最高等級的王冠，征服這個世界。

等你探索的世界
每個世界都有自己的角色、棋盤、合成特效和生動的背景。獲得星星解鎖下一個世界，看看什麼會變成什麼。

每天都有新鮮事
• 三個有獎勵的每日任務，全部完成還有額外獎勵。
• 每天回來，每日禮物就會越來越大。

收藏圖鑑
你合成的每個新角色都會收進圖鑑。你能全部集滿嗎？

貼心的設計
• 沒有沮喪的「遊戲結束」：角色們只是露出有點擔心的表情。
• 可以復原一步，棋盤滿了還能使用第二次機會。
• 隨時離線暢玩。
• 可選的一次性購買：移除每局之間的廣告、解鎖特別棋盤禮包，或取得 Doublo Pro（無廣告、每日獎勵、全部棋盤和世界）。

上手簡單，越玩越有趣。快來合成吧！"""},
}


URLS = {
    "support_url": "https://burakaydins.github.io/doublo-site/support.html",
    "privacy_url": "https://burakaydins.github.io/doublo-site/privacy.html",
    "marketing_url": "https://burakaydins.github.io/doublo-site/",
}


def main():
    root = Path(__file__).resolve().parent / "metadata"
    problems = []
    for lang, fields in M.items():
        folder = root / lang
        folder.mkdir(parents=True, exist_ok=True)
        values = {"name": NAMES.get(lang, NAME), **fields}
        for key, limit in LIMITS.items():
            text = values[key].strip()
            if len(text) > limit:
                problems.append(f"{lang}/{key}: {len(text)} > {limit}")
            if key == "keywords" and ", " in text:
                problems.append(f"{lang}/keywords: virgülden sonra boşluk olmamalı")
            (folder / f"{key}.txt").write_text(text + "\n", encoding="utf-8")
        # App Store Connect adresleri (bütün dillerde aynı, `urls.md`); fastlane deliver biçiminde her dile yazılır.
        for key, url in URLS.items():
            (folder / f"{key}.txt").write_text(url + "\n", encoding="utf-8")
    missing = {"en-US", "tr", "de-DE", "es-ES", "fr-FR", "it", "pt-BR", "ja", "ko", "zh-Hans", "zh-Hant"} - set(M)
    problems += [f"{lang} eksik" for lang in sorted(missing)]
    for line in problems:
        print(line)
    print(f"{len(M)} dil yazıldı, {len(problems)} sorun")
    return 1 if problems else 0


if __name__ == "__main__":
    raise SystemExit(main())
