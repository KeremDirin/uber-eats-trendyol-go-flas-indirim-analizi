# Trendyol Go · Flaş İndirim Ekranına Arama Özelliği

Ürün analizi + SQL/Python veri analizi + tıklanabilir prototip.

**Demo (konsept prototip):** https://keremdirinitu.github.io/uber-eats-trendyol-go-flas-indirim-analizi/
**Hazırlayan:** Kerem Dirin · İTÜ Endüstri Mühendisliği

> Bu çalışma bağımsız bir portföy projesidir. Trendyol ile bağlantısı yoktur ve Trendyol verisi kullanılmamıştır.

---

## Yöntem notu

Her cümlenin hangi tür bilgiye dayandığı etiketle belirtilmiştir:

| Etiket | Anlamı |
|---|---|
| **[Gözlem]** | Uygulamayı her gün kullanan biri olarak kendi deneyimim |
| **[Veri]** | Kaggle'daki benzer bir food delivery verisinden çıkan sonuç |
| **[Varsayım]** | Veriyle doğrulanmamış görüşüm veya tahminim (RICE puanları gibi) |
| **[Yorum]** | Veri bulgusunun bu probleme göre ne anlama geldiği hakkındaki yorumum |
| **[Doğrulanmış]** | Kaynağı verilen kamuya açık bilgi |

**Proxy veri:** Trendyol'un verisine erişimim yok. Yöntemi göstermek için Kaggle'daki [Food Delivery Order History Data](https://www.kaggle.com/datasets/sujalsuthar/food-delivery-order-history-data) verisini kullandım (MIT lisansı). Hindistan'ın Delhi bölgesindeki 6 restoranın Eylül 2024 – Ocak 2025 arasındaki 21.321 siparişi. **Bu, benzer bir food delivery verisi üzerinde yöntem gösterimidir.** Buradaki sayılar Trendyol Go için geçerli değildir.

**Verinin gösteremediği:** Veride sadece verilmiş siparişler var. Flaş İndirim ekranına bakıp aradığını bulamayan ve çıkan kullanıcı veride görünmez. Yani asıl problemi (3. adımdaki düşüş) bu veriyle ölçemiyorum; veriyi önerilerimin arkasındaki varsayımları kontrol etmek için kullandım. Asıl düşüşü ölçmek için uygulama içi olay verisi (ekran açıldı, kaydırıldı, çıkıldı) gerekir.

Analiz adımları: SQL sorguları `sql/` klasöründe (DuckDB, her sorguda Türkçe açıklama), grafikler `notebooks/analiz.ipynb` içinde.

## Nasıl yapıldı

Bu projede yapay zekâ kullandım; iş bölümü şöyle:

| Bana ait | Claude ile yapıldı |
|---|---|
| Problemin tespiti ve uygulama gözlemleri | Uygun veri setinin bulunması |
| Persona, funnel ve drop-off noktası | SQL sorguları ve Python kodu |
| Çözüm önerileri ve sponsorlu restoran fikri | Grafikler |
| RICE / MoSCoW kararları ve roadmap sırası | Prototip kodu |
| User story, acceptance criteria, A/B test tasarımı | README düzeni ve kamuya açık bilgilerin kaynaklarıyla doğrulanması |

PM kavramlarını bir Claude sohbetinde Trendyol Go örneği üzerinden çalışırken bu analizi yazdım. Veri bulgularının altındaki **[Yorum]** cümleleri, o sohbetteki görüşlerimden bulgulara bağlandı. Commit'lerde Claude'un ortak yazar olarak görünmesi bu yüzden.

---

## 1. Ürün tanımı

Trendyol Go, Trendyol ekosisteminin market ve yemek siparişi odağındaki hızlı teslimat servisidir. Restoranları, mahalle esnafını ve büyük market zincirlerini kullanıcıyla buluşturarak "anlık ihtiyaç" pazarını domine eder. Temel kullanıcı kitlesi; Kerem gibi dijital hıza alışkın, zamanını fiziksel alışverişle harcamak istemeyen ve Trendyol ekosisteminin sunduğu ödeme kolaylığı ile canlı takip avantajını hayatının merkezine koyan şehirli modern tüketicilerdir.

**[Doğrulanmış]** Uber, Trendyol Go'nun %85'ini yaklaşık 700 milyon dolara satın aldığını Mayıs 2025'te duyurdu; satın alma 17 Haziran 2025'te tamamlandı. Uber'in payı 30 Haziran 2026 itibarıyla %92. Uygulama Trendyol Go adıyla çalışmaya devam ediyor. ([CNBC](https://www.cnbc.com/2025/05/06/uber-buys-85percent-stake-in-turkish-food-delivery-platform-for-700-million.html), [Uber 10-Q, Eylül 2025](https://www.sec.gov/Archives/edgar/data/1543151/000154315125000033/uber-20250930.htm), [Uber 10-Q, Haziran 2026](https://www.sec.gov/Archives/edgar/data/0001543151/000154315126000032/uber-20260630.htm))

## 2. Problem tanımı

**[Gözlem]** Trendyol Go'nun Flaş İndirim ekranında yaklaşık 20-25 restoran ve market zinciri sıralanmakta olup kullanıcılara 15 dakika boyunca indirim fırsatı sunulmaktadır. Ancak bu ekranda herhangi bir arama veya filtreleme özelliği bulunmamaktadır. Kısıtlı süre baskısı altında istediği yemeği bulamayan kullanıcı sipariş tamamlamadan uygulamayı terk etmekte, bu da funnel'da drop-off yaşanmasına ve conversion rate ile kullanıcı memnuniyetinin olumsuz etkilenmesine yol açmaktadır.

**[Veri]** Proxy veride siparişlerin %36'sı 19:00–22:00 arasında veriliyor. Sabah 04:00–11:00 arasında neredeyse sipariş yok.

![Siparişlerin saatlere dağılımı](figures/01_saatlik_siparis.png)

**[Yorum]** Akşam saatlerinde talep zaten yüksek. 15 dakikalık bir indirim bu saatlere denk gelirse aynı anda çok kullanıcı listeyi tarayacak; arama eksikliği en çok o saatte hissedilir.

## 3. Kullanıcı persona'sı

**İsim:** Kerem, 23, Öğrenci, İstanbul

Üniversite öğrencisi olan ve final döneminde yoğun tempoda çalışan Kerem, markete gidip vakit kaybetmek yerine Trendyol Go'yu kullanarak hem en sevdiği restorandan sıcak yemek siparişi verebilir hem de evindeki temel ihtiyaçlarını 30 dakika gibi kısa bir sürede kapısında bulabilir. Ancak Flaş İndirim ekranında istediği yemeği bulamadığında zamanı daralmakta ve bazen indirimsiz sipariş vermek zorunda kalmaktadır. Kerem'in Trendyol Go'yu rakiplerine tercih etmesinin temel sebebi; yemek kartı kullanımının indirimlerle çakışmaması ve arayüzün sunduğu kullanım sadeliğidir.

## 4. Rakip analizi

**[Gözlem]** Trendyol Go'nun arkasında koskoca Trendyol ekosistemi var; hem Trendyol Yemek'teki kurye ağını ortak kullanıyor hem de hazırda bekleyen milyonlarca aktif müşteriye çok rahat ulaşıyor. En büyük gücü bu taraftaki hızı ve çeşitliliği.

**[Gözlem]** GetirYemek'in anlık indirim kısmında daha az restoran öneriliyor gibi görünüyor.

**[Gözlem]** Yemeksepeti'nde indirim var ama yemek kartı kullanınca indirim gidiyor. Trendyol Go'da bu sorun yok.

**[Doğrulanmış]** Uber, Getir'in Türkiye'deki yemek teslimat işini de satın aldı: anlaşma Şubat 2026'da duyuruldu, Rekabet Kurulu 19 Haziran 2026'da şartlı onay verdi, Uber'in raporuna göre satın alma 1 Temmuz 2026'da tamamlandı. Getir ve Trendyol Go uygulamaları ayrı ayrı çalışmaya devam ediyor. Yani bu iki marka artık aynı şirketin çatısı altında. ([Business Wire](https://www.businesswire.com/news/home/20260209015918/en), [AGBI](https://www.agbi.com/retail/2026/06/turkey-clears-uber-takeover-of-getirs-delivery-arm/), [Uber 10-Q](https://www.sec.gov/Archives/edgar/data/0001543151/000154315126000032/uber-20260630.htm))

| Konu | Durum |
|---|---|
| GetirYemek'te Multinet yemek kartı ile ödeme | Multinet'in kendi sitesine göre mümkün ([kaynak](https://multinet.com.tr/bireysel-kampanyalar/getir-yemek-multinet-yemek-karti)); diğer yemek kartları **doğrulanmadı** |
| GetirYemek'te Flaş İndirim benzeri bir özellik ve bu özellikte arama | **Doğrulanmadı** |

## 5. Funnel analizi ve drop-off noktası

**[Gözlem]** Kullanıcı uygulamaya girip kategorisini seçiyor, tam o sırada "Flaş İndirim" kısmında gözüne kestirdiği bir şeyler aramak istiyor ama içeride bir arama çubuğu yok. Fonksiyon eksik olduğu için de kullanıcı ne yapacağını bilemeyip kalıyor ve tam bu 3. adımda uygulamayı terk ediyor. Haliyle ne restoranı değerlendirme ne de sepeti onaylama aşamasına geçebiliyoruz. Süreç daha en başında tıkanıyor.

| Adım | Eylem | Durum |
|---|---|---|
| 1 | Uygulamayı aç | |
| 2 | Kategori seç (Yemek / Market) | |
| 3 | Flaş İndirim ekranında ara | **Drop-off: arama yok** |
| 4 | Restoranı değerlendir (puan, yorum) | |
| 5 | Sepete ekle | |
| 6 | Siparişi onayla (conversion) | |

**[Veri]** Proxy veri sadece 6. adımdan sonrasını gösteriyor: verilen siparişlerin %99,1'i teslim edilmiş, sadece %11,7'si puanlanmış. Başarısız 190 siparişin 89'unu müşteri, 81'ini platform iptal etmiş.

![Sipariş sonrası süreç](figures/07_surec_hunisi.png)

**[Yorum]** Sipariş verildikten sonra neredeyse kayıp yok. Bu da kaybın, verinin göremediği yerde, yani sipariş vermeden önceki adımlarda olduğu düşüncemi destekliyor; ama bunu kanıtlamıyor.

## 6. Çözüm önerileri

### 6.1 Flaş İndirim bölümüne arama çubuğu

Kullanıcıların Flaş İndirim ekranında yaşadığı drop-off sorununu çözmek için bu sayfaya doğrudan bir arama çubuğu entegre edilmelidir. Böylece kullanıcılar, yaklaşık 20-25 indirimli restoran arasında kaybolmadan aradıkları spesifik alternatife anında ulaşabilirler.

**Sponsorlu restoranlar:** Arama eklemek, sponsorlu restoranların öne çıkmasını zorlaştırabilir. Ama bir kullanıcı lahmacun arıyorsa (bunu en çok sipariş verdiği yemek türü verisinden çekerdim) ona lahmacun satan sponsorlu restoranları üstte gösterirdim. Arama çubuğuna lahmacun yazdığında doğal olarak karşısına önce onlar çıkar.

**User story:** Trendyol Go kullanıcısı olarak, Flaş İndirim ekranında hızlıca arama yapabilmek istiyorum; böylece onlarca restoran arasında kaybolmadan canımın çektiği indirimli yemeğe anında ulaşıp sipariş verebileyim.

**Acceptance criteria:**

- **Konum ve görünüm:** Flaş İndirim sayfası ilk açıldığında ekranın sağ üst köşesinde bir büyüteç/arama ikonu yer almalıdır. Kullanıcı bu ikona tıkladığında klavye otomatik olarak açılmalı ve aktif bir arama çubuğu görünmelidir.
- **Arama kapsamı:** Arama çubuğu hem restoran adı hem de yemek türü bazlı arama yapabilmelidir. Sistem sadece o an Flaş İndirim kampanyasına dahil olan aktif restoranları listelemelidir.
- **Hata toleransı (fuzzy search):** Kullanıcı "lahmcn" yazdığında sistem bunu "lahmacun", "borger" yazdığında "burger" olarak algılayıp ilgili indirimli restoranları getirmelidir.
- **Sonuç bulunamama durumu (empty state):** Ekrana boş beyaz bir sayfa basılmamalıdır. Üstte "Aradığınız kriterde aktif bir flaş indirim bulamadık" uyarısı, altında "Sizin İçin Seçtiğimiz Popüler Restoranlar" başlığıyla alternatif restoranlar listelenmelidir.

**Prototip:** Bu kriterlerin tamamı [demo sayfasında](https://keremdirinitu.github.io/uber-eats-trendyol-go-flas-indirim-analizi/) çalışıyor (kurgusal restoranlar). Deneyin: `lahmcn`, `borger`, `sushi`.

**[Veri]** Proxy veride siparişlerin %45'inde pizza, %31'inde tavuk var; talep birkaç yemek türünde toplanıyor. (Siparişlerin %68'i tek bir pizzacıdan geldiği için bu dağılım kayık.)

![Yemek türlerine göre siparişler](figures/03_kategori.png)

**[Yorum]** Kullanıcı aklındaki yemek türünü yazıp bulabilmeli. Bu, arama çubuğunda sadece restoran adı değil yemek türü aramasının da olması gerektiğini destekliyor.

### 6.2 Akıllı sıralama (smart sorting)

**[Gözlem]** Şu anki yapıda Flaş İndirim ekranındaki restoranlar karşımıza tamamen rastgele çıkıyor. Ne yüksek puana göre ne de en hızlı teslimat süresine göre bir filtreleme veya sıralama yapabiliyoruz. Bu çözümsüzlüğü ortadan kaldırmak için, kullanıcıların önceliklerine göre (hız, puan, fiyat vb.) listeyi anında optimize edebileceği akıllı bir filtreleme ve sıralama altyapısı kurulmalıdır.

### 6.3 Kişiselleştirilmiş indirim sayfası (personalization)

Ana sayfadaki Flaş İndirim alanı, her kullanıcının geçmiş sipariş verilerine, damak tadına ve sepet alışkanlıklarına göre dinamik olarak şekillenmelidir. Kullanıcı uygulamayı açtığında karşısında doğrudan kendi ilgi alanına yönelik indirimleri görürse, arama ihtiyacı bile duymadan hızla sepete yönelir.

**[Varsayım]** Kullanıcılar genel olarak aynı şeyi sipariş ediyor (elimde veri yoktu, kendi alışkanlığımdan yola çıktım).

**[Veri]** Proxy veride ikinci siparişi olan 3.888 müşterinin %81'i, ikinci siparişinde ilk siparişindeki yemek türlerinden en az birini tekrar almış. Karşılaştırma için, aynı restorandan farklı iki müşterinin rastgele iki siparişinde bu oran %61.

![Aynı yemek türüne dönüş](figures/06_ayni_kategori.png)

**[Yorum]** Varsayımım bu veride destekleniyor, bu da kişiselleştirmenin mantıklı olduğunu gösteriyor. Ama tek bir restoran grubunun verisi olduğu için RICE'taki düşük güven (confidence) puanını değiştirmeye yetmez.

## 7. Önceliklendirme (RICE & MoSCoW)

**[Varsayım]** Bu puanlar kendi tahminlerimdir, veriyle hesaplanmadı.

| Özellik | MoSCoW | RICE | Açıklama |
|---|---|---|---|
| Arama çubuğu | Must Have | Yüksek | Mevcut akıştaki 3. adımda yaşanan drop-off sorununu doğrudan çözen en kritik özellik. Geniş bir kullanıcı kitlesine hitap ediyor, etkisi çok yüksek ve geliştirme eforu diğer özelliklere göre düşük. |
| Akıllı sıralama | Should Have | Orta-Yüksek | Restoranların rastgele sıralanma ve filtrelenememe karmaşasını ortadan kaldırıyor. Hız ve puan odaklı bir listeleme dönüşüm oranlarını artıracaktır. |
| Kişiselleştirme | Could Have | Düşük-Orta | Kullanıcının geçmiş verilerine göre sayfayı şekillendirmek deneyimi mükemmelleştirse de geçmiş sipariş verisi ve altyapı gerektirdiği için eforu yüksek. Bu nedenle ilk fazda elzem değil, sonraki sürece bırakılmalı. |

İlk RICE denememde puanlar arama ~533, akıllı sıralama ~500, kişiselleştirme ~125 çıkmıştı. Akıllı sıralamanın puanı eforu çok düşük girdiğim için şişti; bu yüzden sıralamayı tek başına skora değil, MoSCoW ile birlikte verdim.

**Roadmap (ship and measure):**

| Dönem | Yapılacak |
|---|---|
| Ay 1 | Arama çubuğunu geliştir ve yayına al. Ay sonunda conversion rate ve drop-off'u ölç, A/B test sonuçlarına bak. |
| Ay 2 | Sonuçlar iyiyse akıllı sıralamaya geç (A/B test ile). Değilse arama çubuğunu düzelt. |
| Ay 3 | Akıllı sıralamayı ölç; sonuçlar iyiyse kişiselleştirmeye başla. |

**Akıllı sıralama için A/B test tasarımı:**

- **Kontrol grubu:** Flaş İndirim sayfasını eski hâliyle, yani restoranları rastgele görmeye devam eder.
- **Test grubu:** Flaş İndirim sayfasını yeni akıllı sıralama (puan ve hıza göre dizilmiş) hâliyle görür.
- **Başarı ölçütü:** Kontrol grubuna göre test grubunun conversion rate'i daha yüksekse ve drop-off düşmüşse sıralama başarılıdır. Olmamışsa A/B test sayesinde maliyete girmeden akıllı sıralamayı herkese açmadan devam ederim.
- **Süre:** 2 hafta. Kullanıcı sayısı çok yüksek olduğu için bu süre yeterli.

## 8. Başarı metrikleri

En büyük odak noktamız 3. adımdaki kırılmayı düzeltmek olduğu için ilk bakılacak yer burası. "Flaş İndirim ekranına giren kullanıcıların yüzde kaçı sepeti onayladı?" sorusunun yanıtı olan conversion rate'in yükselmesi ve 3. adımdaki drop-off oranının düşmesi doğrudan arama çubuğunun başarısını gösterir.

Akıllı sıralama ve kişiselleştirme düzgün çalışıyorsa, kullanıcının kaybolup vakit kaybetmesini engellemiş olmalıyız. Kullanıcının uygulamayı açıp siparişi tamamlayana kadar geçen sürenin kısalması, aradığı restorana çok daha zahmetsiz ulaştığının kanıtıdır.

Kişiselleştirilmiş indirimler sayesinde kullanıcının damak tadına oturan restoranları zamanında karşısına çıkarırsak hem aylık sipariş verme sıklığı (order frequency) artar hem de ortalama sipariş değeri (AOV) yukarı taşınır.

| Metrik | Hedef | İlgili özellik |
|---|---|---|
| Conversion rate (Flaş İndirim ekranı) | Artış | Arama çubuğu |
| Drop-off oranı (3. adım) | Düşüş | Arama çubuğu |
| Sipariş tamamlama süresi | Kısalma | Akıllı sıralama |
| Sipariş sıklığı (aylık) | Artış | Kişiselleştirme |
| Ortalama sipariş değeri (AOV) | Artış | Kişiselleştirme |

**[Veri]** Proxy veride bu metriklerin nasıl hesaplandığını gösterdim:

- Siparişlerin %74'ü indirimli. İndirimli siparişlerde ortalama sepet 738 Rs, indirimsizde 785 Rs; başarısız sipariş oranı %0,78 ve %1,22. Bu bir A/B testi değildir, fark "indirim yüzünden" diye okunamaz.
- Müşterilerin %66'sı sadece 1 sipariş vermiş. Tekrar gelen %34'lük kesim siparişlerin %64'ünü veriyor.

![İndirimli ve indirimsiz siparişler](figures/04_indirim.png)
![Sipariş sıklığı](figures/05_siklik.png)

**[Yorum]** İndirim, kullanıcıyı siparişe çeken ana sebeplerden biri gibi görünüyor; bu yüzden indirimli listede istediğini bulamamak doğrudan kaçırılmış sipariş demek. Ayrıca siparişlerin çoğunu az sayıdaki sadık kullanıcı veriyor; benim gibi her gün sipariş veren kullanıcıyı elde tutmak bu yüzden önemli.

---

## Sınırlar

- Proxy veri Trendyol verisi değil; başka ülke, başka platform, 6 restoran.
- Flaş İndirim ekranındaki asıl düşüş (3. adım) bu veriyle ölçülemiyor.
- Başarısız sipariş sayısı küçük (190); saat veya kategoriye göre oranlar dikkatli okunmalı.
- İndirim rastgele dağıtılmadığı için indirimli/indirimsiz farkı sebep-sonuç göstermez.
- Yemek türleri ürün adlarından anahtar kelimeyle türetildi; siparişlerin %1'i "Diğer"de kaldı.

## Repo yapısı

```
├── README.md
├── data/
│   ├── README.md                  # veri kaynağı, lisans, sınırlar
│   └── raw/order_history_kaggle_data.csv
├── sql/                           # DuckDB sorguları, her biri ayrı dosya
│   ├── 00_tablolari_hazirla.sql   # temiz tablolar ve yemek türü eşlemesi
│   ├── 01_genel_ozet.sql
│   ├── ...
│   └── 10_surec_hunisi.sql
├── scripts/run_sql.py             # tüm sorguları çalıştırıp results/ klasörüne yazar
├── results/                       # sorgu sonuçları (CSV)
├── notebooks/analiz.ipynb         # grafikler
├── figures/                       # README'deki grafikler
└── docs/index.html                # prototip (GitHub Pages)
```

## Nasıl çalıştırılır

```
pip install duckdb pandas matplotlib jupyter
python scripts/run_sql.py
jupyter notebook notebooks/analiz.ipynb
```

Prototip için `docs/index.html` dosyasını tarayıcıda açmak yeterli.

## Kaynaklar

- Veri: [Food Delivery Order History Data, Kaggle](https://www.kaggle.com/datasets/sujalsuthar/food-delivery-order-history-data) (MIT)
- [CNBC: Uber buys 85% stake in Trendyol Go](https://www.cnbc.com/2025/05/06/uber-buys-85percent-stake-in-turkish-food-delivery-platform-for-700-million.html)
- [Uber 10-Q, 30 Eylül 2025](https://www.sec.gov/Archives/edgar/data/1543151/000154315125000033/uber-20250930.htm)
- [Business Wire: Uber–Getir anlaşması](https://www.businesswire.com/news/home/20260209015918/en)
- [AGBI: Rekabet Kurulu onayı](https://www.agbi.com/retail/2026/06/turkey-clears-uber-takeover-of-getirs-delivery-arm/)
- [Uber 10-Q, 30 Haziran 2026](https://www.sec.gov/Archives/edgar/data/0001543151/000154315126000032/uber-20260630.htm)
- [Multinet: GetirYemek ile yemek kartı](https://multinet.com.tr/bireysel-kampanyalar/getir-yemek-multinet-yemek-karti)
