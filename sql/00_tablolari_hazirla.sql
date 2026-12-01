-- 00 · Tabloları hazırla
-- Amaç: Ham CSV dosyasını okuyup analizde kullanacağımız iki temiz tablo (view) oluşturmak.
-- View = kayıtlı sorgu. Her seferinde CSV'yi baştan temizlemek yerine bir kez tanımlıyoruz,
-- sonraki sorgular "siparisler" ve "siparis_urunleri" adlarıyla bu temiz hâli kullanıyor.

-- 1) siparisler: her satır = 1 sipariş
CREATE OR REPLACE VIEW siparisler AS
SELECT
    "Order ID"                                   AS siparis_id,
    "Customer ID"                                AS musteri_id,
    "Restaurant name"                            AS restoran,
    -- "11:38 PM, September 10 2024" gibi bir metni gerçek tarih-saate çeviriyoruz
    strptime("Order Placed At", '%I:%M %p, %B %d %Y') AS siparis_zamani,
    "Order Status"                               AS durum,
    -- Teslim edildiyse 1, edilmediyse (red, iade, zaman aşımı vb.) 0
    CASE WHEN "Order Status" = 'Delivered' THEN 1 ELSE 0 END AS basarili,
    "Cancellation / Rejection reason"            AS iptal_sebebi,
    -- "Discount construct" boşsa siparişte indirim yok demektir
    CASE WHEN "Discount construct" IS NULL THEN 0 ELSE 1 END AS indirimli,
    "Discount construct"                         AS indirim_tipi,
    "Bill subtotal"                              AS sepet_tutari,      -- indirim öncesi ürün tutarı (Rs)
    "Total"                                      AS odenen_tutar,      -- indirim ve paketleme sonrası (Rs)
    "Rating"                                     AS puan,              -- 1-5, çoğu sipariş puansız
    "Items in order"                             AS urunler
FROM read_csv_auto('data/raw/order_history_kaggle_data.csv', header = true);

-- 2) siparis_urunleri: her satır = bir siparişteki 1 ürün
-- "1 x Margherita Pizza, 2 x Peri Peri Fries" metnini virgülden bölüp ürün ürün ayırıyoruz.
CREATE OR REPLACE VIEW siparis_urunleri AS
WITH bolunmus AS (
    SELECT
        siparis_id,
        musteri_id,
        siparis_zamani,
        basarili,
        indirimli,
        unnest(string_split(urunler, ', ')) AS ham_urun   -- unnest: listeyi satırlara açar
    FROM siparisler
),
temiz AS (
    SELECT
        *,
        CAST(regexp_extract(ham_urun, '^(\d+) x ', 1) AS INTEGER) AS adet,  -- baştaki "2 x" kısmındaki sayı
        regexp_replace(ham_urun, '^\d+ x ', '')                    AS urun   -- "2 x " kısmını silip sadece ürün adı
    FROM bolunmus
)
SELECT
    *,
    -- Ürün adındaki anahtar kelimeye göre kategori veriyoruz.
    -- Sıra önemli: "Peri Peri Grilled Chicken Pizza" önce Pizza'ya düşmeli, Tavuk'a değil.
    CASE
        WHEN lower(urun) LIKE '%pizza%'                                   THEN 'Pizza'
        WHEN lower(urun) LIKE '%garlic bread%'                            THEN 'Sarımsaklı Ekmek'
        WHEN lower(urun) LIKE '%pide%'                                    THEN 'Pide'
        WHEN lower(urun) LIKE '%melt%'                                    THEN 'Tost (Melt)'
        WHEN lower(urun) LIKE '%burger%'                                  THEN 'Burger'
        WHEN lower(urun) LIKE '%chicken%' OR lower(urun) LIKE '%tangdi%'
          OR lower(urun) LIKE '%tender%'                                  THEN 'Tavuk'
        WHEN lower(urun) LIKE '%fries%' OR lower(urun) LIKE '%cripser%'
          OR lower(urun) LIKE '%krisper%' OR lower(urun) LIKE '%potato%'
          OR lower(urun) LIKE '%onion rings%' OR lower(urun) LIKE '%onion bomb%'
          OR lower(urun) LIKE '%slaw%' OR lower(urun) LIKE '%tuk tuki%'   THEN 'Patates & Yan Ürün'
        WHEN lower(urun) LIKE '%soda%' OR lower(urun) LIKE '%ginger ale%'
          OR lower(urun) LIKE '%cola%' OR lower(urun) LIKE '%water%'
          OR lower(urun) LIKE '%tea%' OR lower(urun) LIKE '%shikanji%'    THEN 'İçecek'
        WHEN lower(urun) LIKE '%aioli%' OR lower(urun) LIKE '%mayo%'
          OR lower(urun) LIKE '%sauce%' OR lower(urun) LIKE '%dip%'
          OR lower(urun) LIKE '%pico%' OR lower(urun) LIKE '%salsa%'      THEN 'Sos'
        ELSE 'Diğer'
    END AS kategori
FROM temiz;
