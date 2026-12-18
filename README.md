# Vuruş sandbox'ı (Three.js)

**Tarayıcıda oyna:** https://extrmntr.github.io/vurus_threejs/

**Arkadaşınla oynamak için**
1. Oyunu aç, sağ alttaki **Çevrim içi** kutusunda **Oda kur**'a bas.
2. **Bağlantıyı kopyala**'ya bas ve adresi arkadaşına gönder (ya da 6 karakterlik oda kodunu söyle).
3. Arkadaşın bağlantıyı açar (ya da kodu yazıp **Katıl**'a basar). İki tarafta da "bağlı" yazınca başla.
4. Ekrana tıklayıp fareyi kilitle; sol/sağ tık ile vur. Bağlantı koparsa **Yeniden bağlan**.

Not: Bağlantı doğrudan iki tarayıcı arasında kurulur (WebRTC); bazı kurum/okul ağlarında kurulamayabilir.

UE oyunundaki iki elle beyzbol sopası vuruşunu tartışmak ve ayarlarını denemek için tek dosyalık prototip.
Amaç: "nişangah nereyi gösteriyorsa sopa oraya vurur" hissini göstermek.

## Nasıl açılır
- **Çift tıkla:** `index.html` doğrudan tarayıcıda açılır (three.js ve lil-gui jsdelivr CDN'den gelir, internet gerekir).
- **Yerel sunucu:** `powershell -NoProfile -ExecutionPolicy Bypass -File serve.ps1` → http://localhost:8765/
  (Masaüstündeki `.claude/launch.json` içinde `vurus-threejs` adıyla da tanımlı.)

## Kontroller
| Girdi | İş |
|---|---|
| Ekrana tıkla | Fareyi kilitle (Esc bırakır; kilidi alan tıklama vurmaz). Kilitli değilken her tıklama kilidi yeniden dener. Esc'ten hemen sonra tarayıcı ~1 s kilidi reddedebilir: o tıklama sürükleyerek bakış/tıklayarak vuruş yedeğiyle çalışır, biraz bekleyip tekrar tıklayınca kilitlenir |
| Fare | Bakış (nişangah ekranın ortasında) |
| WASD | Kameraya göre yürü; vururken de yürünebilir ("Vuruşta hareket" açıksa) |
| Shift | Koş (~6 m/s, yürüme 2 m/s); koşarken de vurulabilir |
| Sol tık / Z | Forehand (sağdan sola) |
| Sağ tık / X | Backhand (soldan sağa) |
| E | Otomatik yay eğimi aç/kapa (eğim nişan yüksekliğine göre) |
| Fare tekerleği / 1-2 / ↑↓ | Yay eğimi ±2° (alt-ortadaki HUD kaydıracı; kilit yokken fareyle de sürüklenir) |
| M | Sesi kapat/aç |
| H | Hata ayıklama görselleri aç/kapa |
| R | Hedefleri sıfırla |

### Otomatik yay eğimi (E)
Açıkken yay eğimi, kameranın nişan pitch'inin doğrusal fonksiyonudur: en aşağı nişan (kamera sınırı −75°) →
"Oto eğim min", en yukarı nişan (+70°) → "Oto eğim max", arası doğrusal (varsayılan −30° / +45°; min > max da
çalışır). "Sağ tıkta oto eğimi ters çevir" varsayılan olarak açıktır: backhand'e oto eğimin eksi işaretlisi uygulanır,
böylece yukarı nişanda iki vuruş da yükselerek savurur. Kapatılırsa sağ tık forehand'le aynı eğim değerini kullanır
(o zaman backhand yukarı nişanda alçalarak savurur). Otomatik eğim kurulmada nişanla
birlikte değişir, vuruş fazı başında kilitlenir. Açıkken tekerlek / 1-2 / oklar / HUD / panel eğimi değiştirmez
(elle değer saklı kalır, kapatınca geri gelir); HUD hesaplanan (forehand) eğimi canlı ve "OTO" etiketiyle gösterir.
Panel: "Otomatik eğim" klasörü. Ayarlar kalıcıdır; "Varsayılanlara dön" otomatiği kapatır.

### Yay eğimi HUD'u
Ekranın alt-ortasında her zaman görünür ("Yay eğimi", derece; 0'da "yatay"). Tekerlekle değişince kısa süre vurgulanır.
lil-gui'deki "Yay eğimi" ile aynı değeri kullanır (tek kaynak). Planlanan yay çizimi hemen güncellenir;
sürmekte olan vuruşun kilitli yayı değişmez (kurulmada kilit öncesiyse yeni eğimi takip eder), bir sonraki vuruş yeni eğimi kullanır.

### NPC'ler, can ve ragdoll
Sahnede oyuncuyla aynı mannequin'den (aynı kurucu, `mannequinKur`) 4 NPC var (kırmızımsı/mavimsi ton, sopasız, ayakta
nefes alır). Nişan ışını NPC'lere çarpar; oyuncu ayaktaki NPC'lerin içinden geçemez (daire çarpışması).
- **Can/hasar:** can 100. Hasar = taban hasar (38) × hız çarpanı (temas hızı / 24 m/s, 0.25–1.15) × bölge çarpanı
  (baş 1.6, gövde/kol 1.0, bacak 0.6). Tam hızlı gövde vuruşu ~3, baş vuruşu ~2 vuruşta öldürür. Vuruş başına NPC başına
  tek isabet. Başın üstünde kameraya dönük can çubuğu, isabette uçan hasar sayısı (başa sarı), kısa kırmızı parlama,
  vuruş yönünde sendeleme. Ses türü "npc" (boğuk "güm"; öldüren vuruşta daha güçlü).
- **Ragdoll:** can 0 olunca kendi basit ragdoll'umuz devreye girer: 18 eklem noktası (Verlet, SABIT_DT ile deterministik),
  kemik mesafe kısıtları, gövdeyi katlanmaz yapan çapraz kısıtlar (dik tutmaz), baş/uzuv için en az uzaklık kısıtları,
  diz/dirsek ters bükülmez, zemin + sürtünme, duvar/direk/kutulardan itilme, sönüm; durulunca uyur. Öldüren vuruşun itmesi
  isabet noktasına yakın eklemlere daha çok, sopa hızı yönünde uygulanır. Yerdeki ragdoll'a vuruş onu iter (hasar yok).
- **Panel "NPC":** NPC canı, taban hasar, baş çarpanı, ragdoll itme gücü, "NPC'leri yeniden doğur". R tuşu da NPC'leri
  canlandırıp yerine koyar. Ayarlar kalıcı kayda dahil.

### Çevrim içi (2 oyuncu)
**Nasıl:** sağ alttaki "Çevrim içi" kutusunda biri **Oda kur**'a basar ve 6 karakterlik kodu (ya da "Bağlantıyı kopyala"
ile `?oda=KOD` adresini) arkadaşına gönderir; arkadaş kodu yazıp **Katıl**'a basar ya da bağlantıyı açar. Sunucu yok:
bağlantı WebRTC veri kanalı (PeerJS 1.5.4, CDN), eşleşme PeerJS'in herkese açık bulut aracısıyla yapılır. Ad ya da
kişisel veri gönderilmez. Bağlı değilken oyun tamamen tek oyunculu ve eskisiyle aynıdır.

**Tasarım özeti**
- *Taşıma soyut:* `PeerTasima` (WebRTC) ve `YerelTasima` (`?ag=yerel`: aynı tarayıcıdaki sekmeler/iframe'ler arası
  `BroadcastChannel`; otomatik testler bununla). Mesajlar JSON; 16 KB'den büyük, bozuk, türü/aralığı yanlış paket yok sayılır;
  karşıdan gelen metin hiçbir zaman HTML olarak basılmaz.
- *Sahiplik:* her oyuncu kendi karakterinin sahibi. Durum paketi 25 Hz (konum, gövde yaw'ı, hız, nişan yönü/noktası,
  etkin eğim, can). Uzak karakter 100 ms geriden ara değerle oynatılır (paket gecikirse en çok 0.25 s tahmin, yumuşak düzeltme).
- *Vuruş:* "başladı" ve "çerçeve kilitlendi" olayları gider (tip, kurulma süresi; kilitli hedef yönü/noktası, düzlem, eğim,
  erişim, alçalma). Uzak karakter yerel oyuncuyla **aynı kodla** (karakter örneği, `karakterBagla`) aynı parametrelerle
  savrulur; kurulma kilit olayını bekler.
- *İsabet:* vuran taraf karar verir (NPC kapsül testiyle aynı), hasarı hesaplayıp gönderir; vurulan uygular ve canını
  yayınlar. Vuruş başına tek hasar. Bölge çarpanları NPC'dekiyle aynı. Can 100; bitince her istemci aynı itmeyle kendi
  yerelinde ragdoll simüle eder; ölen oyuncunun kamerası ragdoll'u izler, 3 s sonra başlangıç noktasında doğar
  (oda sahibi (0, 0), katılan (−1.2, 3.0)). Skor (öldürme sayısı) kutuda.
- *NPC'ler:* oda sahibi sahiptir. Katılanın NPC isabeti sahibe gider; sahip hasarı uygular ve can/ölümü (itme
  parametreleriyle) yayınlar. R / "yeniden doğur" sahipten yayılır (katılanın R'si NPC'leri sıfırlamaz).
- *Ayarlar:* oynanışı etkileyen ayarlar (süreler, yay, nişan kilidi, tuş hafızası, kombo, hareket, alçalma, zaman ölçeği,
  NPC hasar/can/itme, omuz üstü bitiş) bağlantı süresince oda sahibininkidir; katılanın kendi değerleri ve kaydı korunur, kopunca geri gelir.
  Kamera, ses, eğim/oto eğim, hata ayıklama kişiseldir.
- *Sekme gizliyken:* rAF durur; bir zamanlayıcı mesajları işler ve durum yayınlar; ping/zaman aşımı (6 s) zamanlayıcıyla.
- *Bant genişliği:* ~25 paket/s, ~3 KB/s (her yöne).

**Kapsam dışı (ilk sürüm):** kutular, asılı hedefler, kukla ve izler eşitlenmez (herkes kendi yerelinde görür); ragdoll
pozları birebir aynı olmayabilir; hile koruması yok; 2'den fazla oyuncu yok.

**Test:** iki iframe/sekme `?temiz=1&ag=yerel`; `__vurus.agOdaKur()`, `agKatil(kod)`, `agKes()`, `agYenidenBaglan()`,
`durum().ag`.

### Nişan yardımı
Hedef noktası kameradan atılan ışının çarptığı noktadır. İki yardım (panel "Nişan yardımı", kişisel ayar, ikisi de varsayılan açık):
- **Derinlik hafızası** (tutma 0.6 s): ışın yakın bir nesneden çıkıp birden (0.5 m'den fazla) uzağa düşerse hedef derinliği
  (ışın boyunca uzaklık) bir süre tutulur, sonra yumuşakça gerçek derinliğe akar. Daha yakın bir çarpma hemen kazanır;
  nişangah 13°'den fazla dönerse hafıza bırakılır. Hedef noktası hep nişangah ışını üzerinde kalır. Önceden nişangah bir
  NPC'nin kafasından çıkınca hedef ~9 m uzağa sıçrıyor, sarı yay da onunla sıçrıyordu.
- **Sendeleyen hedefi izle** ("eğilmeyen kopya"): vurulup sendeleyen her NPC için isabet tepkisi (eğilme ve kayma)
  çıkarılmış, dik bekleme pozundaki bölge kapsülleri tutulur. Bu görünmez kopya yalnız NEYE nişan alındığını belirler;
  isabet testinde kullanılmaz (sopa yine gerçek kapsüllere değer). Işın bir kopya bölgesine değerse hedef, kopyadaki
  çarpma noktasının aynı bölgenin GERÇEK kapsülüne taşınmış karşılığıdır (kapsül yerel koordinatı korunur; "kafanın
  üst-sağı" gerçek kafanın üst-sağına gider). Öncelik: ışın gerçek bir karaktere kopyadan yakın (2 cm eşitlik payıyla)
  ya da aynı karakterin gerçek gövdesine değiyorsa gördüğüne nişan alınır; kopyadan önce dünya geometrisi (direk, duvar,
  kutu) varsa geometri kazanır. Süresi yoktur: nişangah kopyanın üstünde olduğu sürece çalışır, çekilince biter. Dik duran
  NPC'de kopya yoktur (gerçeğiyle aynıdır); ölü/ragdoll NPC'de de yoktur. Kilit kuralı aynıdır. Çevrim içi rakip için
  kopya bu sürümde **yok** (yalnız NPC'ler). Önceki sürümdeki zaman tabanlı "hedef yapışması" bunun yerine kaldırıldı.
- H çizimleri: kopya üzerinden çözülen hedef turuncu, kopyanın ilgili bölgesi soluk tel kafes, tutulan derinlik camgöbeği
  küçük işaretle gösterilir; durum yazısında "Nişan yardımı: kopya npc1/bas (kayma … cm)" satırı.
- Ayrıca NPC/oyuncu isabet kapsüllerinden gövde kapsülü artık pelvisten göğüs merkezine uzanır (yarıçap 0.15); önceden
  boyna kadar uzanıp başın alt yarısını yutuyor, baş hizasındaki temasları "gövde" sayıyordu.

### Kalıcı ayarlar
Paneldeki tüm ayarlar, HUD'daki yay eğimi, sessiz durumu ve hata ayıklama görselleri tarayıcının `localStorage`'ına
(`vurus_ayarlar_v3`) her değişiklikten kısa süre sonra kaydedilir ve sayfa açılışında geri yüklenir. Eski kayıt
(`vurus_ayarlar_v2`, yoksa `v1`) bir kereliğine v3'e taşınır: o sürümden sonra varsayılanı değişen ayarlar yeni
varsayılana geçer (yay eğimi 0°; v1'den gelirken "Sağ tıkta oto eğimi ters çevir" de açık olur), diğer ayarlar korunur. Kayıttaki bilinmeyen
anahtarlar, aralık dışı ya da türü yanlış değerler yok sayılır (varsayılan kullanılır); bozuk kayıt sayfayı kırmaz.
`_` ile başlayan iç ayarlar kaydedilmez. Panelde "Varsayılanlara dön (ayarlar)" kaydı siler ve her şeyi varsayılana çeker.
**Testler için:** `index.html?temiz=1` ile açılınca kayıt ne okunur ne yazılır (`adimla` ölçümleri kayıtlı ayarlardan etkilenmez).

### Hata ayıklama görselleri (H)
Planlanan yay (forehand sarı, backhand mavi), vuruş düzlemi, nişan çizgisi ve kırmızı hedef noktası işareti her zaman
o anki nişangahı izler; vuruş sürerken de "şimdi vursam" yayını gösterir (o anki eğim ve alçalma önizlemesiyle;
vuruş sürerken yalnız o vuruşun tipi çizilir). Gerçek vuruş yine vuruş fazı başında kilitlenen çerçeveyle oynar;
kilitlenen hedef noktası ayrı, küçük yeşil bir işaretle gösterilir.

### Koşarken vuruş
- Vuruşta gövde, kamera yaw'ına değil, karakterden hedef noktasına giden yönün yatay bileşenine döner (kurulma
  boyunca nişanı takip eder, kilitte sabitlenir). Böylece kameranın sağ omuz ofsetinden gelen paralaks (yakın
  hedefte ~13°) yayı gövdeye göre sağa kaydırmaz; yay her uzaklıkta simetrik kalır (forehand ≈ +115/−150,
  backhand ≈ +150/−115). Hedef köke 0.35 m'den yakınsa kamera yaw'ı kullanılır; gövde kamera yaw'ından en çok
  50° ayrılır ve vuruşta en çok 14 rad/s döner (çok yakın/yandaki hedefte savrulmasın diye).
  Hareket yönü WASD'den gelmeye devam eder (yana/geri giderken de vurulur).
- Bacaklar adım atmayı sürdürür; adım süresi hıza göre kısalır (adım başına gövde yer değiştirmesi ≤ ~0.66 m), basan ayak kaymaz.
  Adım atma yasağı yalnız karakter dururken (vuruş/devam/toparlanma) geçerlidir.
- Kilitli nişan çerçevesinin yönü (d, s) sabit kalır, pivot gövdeyle taşınır: temas anında sopa yine kilitli hedef yönündedir.
  İsabet süpürmesi dünya konumlarıyla yapıldığı için karakterin kendi hızını da içerir.
- "Vuruşta hareket" kapatılırsa eski davranış: vuruş boyunca karakter durur.

### Ses (WebAudio sentezi, dış dosya yok)
- Temas: filtreli gürültü patlaması + hızla sönen gövde tonu. Direk sert/tiz/kısa, kutu tok/içi boş, asılı hedef metalik çınlama,
  kukla boğuk. Şiddet (= temas hızı / 30, 0.15–1) ve perde (0.85–1.15) temas hızına bağlı.
- Savurma "vınn"ı: vuruş fazında bant geçiren gürültü, düzeyi/frekansı sopa ucu hızına bağlı.
- AudioContext ilk tıklama/tuşta başlar. Panelde "Ses" klasörü: ana ses düzeyi, savurma sesi, sessiz.

Not: Sopanın ucu göğüs pivotundan ~1.17 m uzağa erişir. Direk başlangıçta 2.6 m önde; vurmak için biraz yürü.

## Mekanik özeti
- Kameradan nişangah yönüne ışın atılır; çarptığı nokta (çarpmazsa 12 m ilerisi) **hedef noktası**dır.
  Karakterin "ön düzleminin" (kameranın yatay ileri yönüne göre karakter konumu) 0.25 m'den fazla gerisindeki
  çarpmalar, yani kamerayla karakter arasındaki nesneler, atlanır. Karakterin yanındaki ya da önündeki nesneler
  ne kadar yakın olursa olsun nişan alınabilir. Kamera artık −75°'ye kadar aşağı bakabilir (önceden −60°;
  ayağın dibindeki kutulara nişan alınamıyordu).
- **Alçak hedefe alçalma:** Hedef noktası pivotun belirgin altındaysa (≥0.2 m) ve ayakta durulurken sopanın
  "tatlı noktasına" (kabzadan 0.70 m) uzanılamıyorsa, karakter gereken en az kadar alçalır. Alçalma şöyle işler:
  - Kalça en çok "Alçalmada kalça inişi" kadar (varsayılan 0.11 m, hafif diz kırma) iner ve 0.06 m geri gider.
  - Gövde en çok 40° öne eğilir, kollar 0.10 m daha uzanır; pivot buna göre aşağı ve öne iner.
  - Alçalma kurulma boyunca yumuşakça uygulanır, kilitten sonra sabit kalır, toparlanmada geri döner.
  - Tam alçalınca bile uca erişilemiyorsa alçalma olmaz; sopa bugünkü gibi yalnızca yönü gösterir.
  - Düz ya da yukarı nişanda alçalma 0'dır.
  - Panelde "Alçak hedefe alçalma" ayarı var (0 = kapalı, varsayılan 1).
  - Pratikte erişim: alçak bir kutunun yüzeyine 0.45–0.9 m (ölçülen; 1.05 m'de erişilemez). 0.3 m'de kamera
    −75° sınırı yüzünden kutunun üstüne her zaman nişan alınamıyor.
- **Geçişler (kurulma ve toparlanma):** Sopa yönü ve el konumu, nişan çerçevesinin düzlemindeki açıyla doğrusal
  ara değerlenir; yol hiçbir zaman sopanın sırta baktığı yönden (±180°) geçmez. Aynı tip art arda vuruşta sopa
  önden, geldiği yay üzerinden geri kurulur; bunun okunaklı olması için kurulma "Aynı tip komboda ek kurulma"
  (varsayılan 0.12 s) kadar uzar. Önceden küresel ara değer bu geçişte kısa yolu, yani sırttan geçen yolu seçiyordu.
- **Öndeki dirsek:** Vuruşun gittiği taraftaki kolun dirseği (forehand'de sol, backhand'de sağ) vuruş fazı
  boyunca yukarı-dışa kalkar, devamda yüksek kalır, toparlanmada iner; arka kolun dirseği kurulmada geriye-dışa açılır.
  Ağırlıklar zaman içinde yumuşatılır. "Öndeki dirsek kalkması" (0 = eski davranış, varsayılan 1).
- **Omuz üstü bitiş:** Devam fazı boyunca sopa düz yaydan yumuşakça bir bitiş pozuna geçer: sopa öndeki omzun
  (forehand sol, backhand sağ) üstünden geriye-yukarı uzanır (~37° yükselen), eller o omzun önünde, öndeki dirsek
  omuz hizasında; kalça ve göğüs vuruş yönünde biraz daha döner. Poz kilitli çerçevenin yatay yönlerinden türer, bu
  yüzden nişan pitch'inden ve yay eğiminden bağımsızdır; backhand forehand'in aynasıdır. Geçiş devam başında sıfır
  ağırlık ve sıfır türevle başlar: temas anı ve isabet testi değişmez. "Omuz üstü bitiş" (0 = eski düz bitiş,
  varsayılan 1). Önceki sürümdeki "backhand devamında elleri yukarı kaldırma" düzeltmesi bununla kaldırıldı.
- **Nişan çerçevesi:** `d` = göğüs pivotundan hedefe birim yön, `r = d × yukarı` (sağ), `u = r × d`.
  Savurma düzlemi `d` ile `s = r·cos(eğim) − u·sin(eğim)` tarafından tanımlanır.
- Sopa yönü `b(θ) = d·cosθ + s·sinθ`, el merkezi `G(θ) = pivot + erişim·(d·cosφ + s·sinφ)`, `φ = elOranı·θ`.
  **θ = 0 temas anı**: sopa tam hedef yönündedir. Nişan yukarıdaysa yay da bütünüyle yukarı döner.
- Forehand θ: +başlangıç → −bitiş (sağ-alt → sol-üst/arka). Backhand: −başlangıç → +bitiş (sol-üst → sağ-alt).
- Bekleme pozu: sopa alçakta, sağ kalçada, ucu ileri ve ~35° yukarı; ayaklar omuz genişliğinde.
- Fazlar: kurulma (bekleme pozundan yay başına karışım, nişan takip edilir) → vuruş (θ hızlanarak, nişan kilitli,
  isabet testi burada) → devam (hız sürekli biçimde yavaşlar) → toparlanma (beklemeye karışım).
- Kol erişimi yetmezse el merkezi pivota doğru çekilir (kol uzamaz); iki kemikli IK ile kollar/bacaklar.

## Parametreler (lil-gui)
| Ayar | Varsayılan | Anlamı |
|---|---|---|
| Kurulma / Vuruş / Devam / Toparlanma | 0.22 / 0.14 / 0.28 / 0.30 s | Faz süreleri (toplam 0.94 s) |
| Başlangıç açısı | 115° | Kurulmanın sonunda sopanın hedef yönünden açısı |
| Bitiş açısı | 150° | Follow-through sonunda karşı taraftaki açı |
| Vuruş fazı sonu | 0.30 | Vuruş fazının bittiği θ, bitiş açısının oranı olarak (sonrası devam fazı) |
| Yay eğimi | 0° (yatay) | Savurma düzleminin eğimi (0 = tam yatay); artı değerde forehand yükselir, backhand iner |
| Erişim | 0.42 m | Temas anında el merkezinin pivottan uzaklığı |
| El yayı oranı | 0.55 | Ellerin sopaya göre ne kadar dönüş yaptığı (φ = oran·θ) |
| Nişan kilit anı | 1.0 | Kurulmanın hangi oranında nişan kilitlenir (1 = vuruş başında) |
| Tuş hafızası | 0.25 s | Vuruş sürerken basılan tuşun hatırlanma süresi |
| Kombo açılışı | 0.35 | Devam fazının bu oranından sonra sıradaki vuruş başlayabilir |
| Hit-stop | 0.05 s | İsabette donma süresi |
| İtme gücü | 1.0 | Hedeflere verilen itme çarpanı |
| Zaman ölçeği | 1.0 | Ağır çekim |
| Alçak hedefe alçalma | 1.0 | Alçak hedef için en çok alçalma (0 = kapalı) |
| Alçalmada kalça inişi | 0.11 m | Tam alçalmada kalçanın inişi (artırılabilir, en çok 0.35) |
| Öndeki dirsek kalkması | 1.0 | Vuruş sonu/devamda öndeki dirseğin kalkması (0 = eski) |
| Omuz üstü bitiş | 1.0 | Devam sonunda sopa öndeki omzun üstünde biter (0 = eski düz, düzlem içi bitiş) |
| Derinlik hafızası / tutma süresi | açık / 0.6 s | Nişan yardımı: ışın yakın nesneden çıkınca derinliği tut |
| Sendeleyen hedefi izle | açık | Nişan yardımı: sendeleyen NPC'nin eğilmeyen kopyasına nişan, sopa gerçek bölgeye |
| Aynı tip komboda ek kurulma | 0.12 s | Aynı tip art arda vuruşta kurulmaya eklenen süre |
| Vuruşta hareket | açık | Kapalıyken vuruş boyunca karakter durur (eski davranış) |
| Ana ses düzeyi / Savurma sesi / Sessiz | 0.7 / açık / kapalı | Ses klasörü |
| Kamera omuz ofseti X/Y, uzaklık, FOV | 0.55 / 0.12 / 2.4 m, 70° | Omuz üstü kamera |

## Test API'si (`window.__vurus`)
- `saldir('forehand'|'backhand')`, `nisanAyarla(yawDerece, pitchDerece)` (yaw + = sola, pitch + = yukarı)
- `durum()` → faz, vuruş tipi, sopa ucu (dünya/yerel), kilitli hedef, isabet sayaçları, temas ölçümü, kemik boyları, ayaklar
- `adimla(saniye)` → 1/120 s'lik deterministik adımlar. **Çağrıldığında canlı simülasyon durur; `devam()` ile sürer.**
- Ek: `nisanNoktaya(x,y,z)`, `isinla(x,z,yawDerece)`, `hedefleriSifirla()`, `sayaclariSifirla()`, `ayarlar`
- Tanı: `hedefMesafe(ad, x, y, z)` (hedef yüzeyine işaretli uzaklık); `durum()` içinde `nisanNesnesi`, `alcalma`,
  `alcalmaHedef`, `onizlemeAlcalma`, `pelvisY`, `dirsek` (dirsek/omuz konumları, kalkma ağırlıkları),
  `kurulmaSure`, `ayniTipKombo`; `temas` içinde `hedefIsabetBolgesiMesafe`, `hedefPivotMesafe`;
  `nisanNoktaya` artık `kalanAciDerece` de döndürür.
- Ek: `cizimler()` (hata ayıklama yaylarının uç noktaları, hedef ve kilitli hedef işaretleri), `kayit()`
  (kayıt anahtarı, temiz mod, yüklenen ayar sayısı), `varsayilanlaraDon()`
- Çevrim içi: `agOdaKur()`, `agKatil(kod)`, `agKes()`, `agYenidenBaglan()`; `durum().ag` (`durum, rol, odaKodu, mod, gecikmeMs,
  gonderilen, alinan, gonderilenBayt, alinanBayt, bozuk, skor, oyuncuCan, oyuncuCanli, ayarGecici, uzak {poz, yaw, can, canli, faz, …}`)
- Nişan yardımı: `durum().nisanYardimi` (`derinlikHafizasi {etkin, tutuluyor, tutulanDerinlik, kalanSure}`,
  `kopya {etkin, hedefAd, bolge, kopyaNokta, gercekNokta, kayma}`), `durum().nisanHamNesne` (ışının doğrudan çarptığı
  nesne; `nisanNesnesi` kopya çözümü dahil etkin hedef)
- Ek: `npcSifirla()`; `durum().npcler` (`ad, can, canMax, canli, ragdoll, uyuyor, poz, pelvis, bas, basY, pelvisY, sonHasar,
  isabet, hasarIsabet, ragdollEnDusukYuzeyY, kemikBoyuMaxHataYuzde, nanVar` …); `ses.sonGuclu`
- Ek: `otoEgimAyarla(acik)`; `durum()` içinde `otoEgim {acik, min, max, tersSag, hesaplanan}`,
  `etkinEgim {forehand, backhand, aktifVurus}`, `basMerkezi`, `gogusMerkezi`, `pelvisMerkezi`
- Ek: `tusBas(kod, basili)` (ör. `tusBas('KeyW', true)`, `tusBas('ShiftLeft', true)`), `egimAyarla(derece)`, `sesBaslat()`
- `durum()` ek alanları: `egim`, `hud`, `vurustaHareket`, `karakterHizi`, `ses` (`temasSesiSayisi`, `gercekCalinan`,
  `sonTur`, `sonSiddet`, `sonPerde`, `savurmaSesiSayisi`, `baglamDurumu`). `temasSesiSayisi` ses mantığının tetiklenme sayısıdır;
  `gercekCalinan` yalnız AudioContext "running" iken artar.
