-- 09b · 09'daki oran yüksek mi, yoksa zaten beklenen mi?
-- Sorun: Bu veri bir restoran grubunun siparişleri ve tekrar gelen müşterilerin çoğu aynı restorana dönüyor.
-- Pizzacıya dönen müşterinin yine pizza alması şaşırtıcı değil. O yüzden bir karşılaştırma lazım:
-- Aynı restorandan, FARKLI iki müşterinin rastgele iki siparişi aynı kategoriyi ne sıklıkla paylaşıyor?
-- 09'daki oran bu "rastgele" orandan belirgin yüksekse, müşterilerin kendi alışkanlığına döndüğünü söyleyebiliriz.

WITH ana_kategori AS (
    -- Her siparişin ana yemek kategorileri (sos ve içecek hariç)
    SELECT DISTINCT siparis_id, kategori
    FROM siparis_urunleri
    WHERE kategori NOT IN ('Sos', 'İçecek')
),
ornek AS (
    -- Hız için 4.000 siparişlik rastgele örnek. 42 sabit sayısı sayesinde her çalıştırmada aynı örnek gelir
    SELECT siparis_id, musteri_id, restoran
    FROM siparisler
    USING SAMPLE 4000 ROWS (reservoir, 42)
),
ciftler AS (
    -- Aynı restorandan, farklı müşterilere ait sipariş çiftleri
    SELECT a.siparis_id AS siparis_1, b.siparis_id AS siparis_2
    FROM ornek a
    JOIN ornek b
      ON a.restoran = b.restoran
     AND a.musteri_id <> b.musteri_id
     AND a.siparis_id < b.siparis_id      -- aynı çifti iki kez sayma
),
eslesme AS (
    SELECT
        c.siparis_1,
        c.siparis_2,
        -- İki siparişte ortak en az bir kategori var mı?
        MAX(CASE WHEN k1.kategori = k2.kategori THEN 1 ELSE 0 END) AS ortak_kategori_var
    FROM ciftler c
    JOIN ana_kategori k1 ON k1.siparis_id = c.siparis_1
    JOIN ana_kategori k2 ON k2.siparis_id = c.siparis_2
    GROUP BY c.siparis_1, c.siparis_2
)
SELECT
    COUNT(*)                                     AS karsilastirilan_cift,
    ROUND(100.0 * AVG(ortak_kategori_var), 1)    AS rastgele_ayni_kategori_yuzde
FROM eslesme;
