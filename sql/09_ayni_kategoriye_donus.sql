-- 09 · Tekrar sipariş veren müşteri aynı kategoriye dönüyor mu?
-- Soru: Sohbette "kullanıcılar genel olarak aynı şeyi söyler diye düşünüyorum (elimde data yok)" varsayımı vardı.
-- Bu sorgu o varsayımı bu veri üzerinde kontrol eder: 2. siparişte, 1. siparişteki kategorilerden en az biri tekrar var mı?

WITH sirali AS (
    -- Her müşterinin siparişlerine tarih sırasına göre numara ver (1., 2., 3. sipariş ...)
    SELECT
        siparis_id,
        musteri_id,
        ROW_NUMBER() OVER (PARTITION BY musteri_id ORDER BY siparis_zamani) AS siparis_sirasi
    FROM siparisler
),
ilk_iki AS (
    -- Sadece 1. ve 2. siparişlerin kategorilerini al
    SELECT DISTINCT s.musteri_id, s.siparis_sirasi, u.kategori
    FROM sirali s
    JOIN siparis_urunleri u ON u.siparis_id = s.siparis_id   -- JOIN: iki tabloyu siparis_id üzerinden eşleştir
    WHERE s.siparis_sirasi <= 2
      AND u.kategori NOT IN ('Sos', 'İçecek')                -- yan ürünleri sayma, ana yemeğe bak
),
eslesme AS (
    -- 2. siparişteki kategori 1. siparişte de var mı?
    SELECT
        ikinci.musteri_id,
        MAX(CASE WHEN birinci.kategori IS NOT NULL THEN 1 ELSE 0 END) AS ayni_kategori_var
    FROM ilk_iki ikinci
    LEFT JOIN ilk_iki birinci                                  -- LEFT JOIN: eşleşme yoksa da satırı tut (boş gelir)
           ON birinci.musteri_id = ikinci.musteri_id
          AND birinci.siparis_sirasi = 1
          AND birinci.kategori = ikinci.kategori
    WHERE ikinci.siparis_sirasi = 2
    GROUP BY ikinci.musteri_id
)
SELECT
    COUNT(*)                                   AS ikinci_siparisi_olan_musteri,
    SUM(ayni_kategori_var)                     AS ayni_kategoriye_donen,
    ROUND(100.0 * SUM(ayni_kategori_var) / COUNT(*), 1) AS ayni_kategoriye_donus_yuzde
FROM eslesme;
