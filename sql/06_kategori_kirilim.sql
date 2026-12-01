-- 06 · Ürün kategorisine göre kırılım
-- Soru: Kullanıcılar en çok hangi yemek türlerini sipariş ediyor?
-- Arama çubuğunda "yemek türü" aramasının neden gerekli olduğunu gösterir:
-- talep birkaç kategoride yoğunlaşıyorsa kullanıcı aklındaki türü hızlıca bulmak ister.

SELECT
    kategori,
    COUNT(DISTINCT siparis_id)                 AS bu_kategoriyi_iceren_siparis, -- bir siparişte 2 pizza olsa da 1 sayılır
    ROUND(100.0 * COUNT(DISTINCT siparis_id) / (SELECT COUNT(*) FROM siparisler), 1) AS siparislerin_yuzde_kaci,
    SUM(adet)                                  AS toplam_adet,
    -- Bu kategoriyi içeren siparişlerden kaçı teslim edilemedi?
    ROUND(100.0 * (COUNT(DISTINCT siparis_id) - COUNT(DISTINCT CASE WHEN basarili = 1 THEN siparis_id END))
          / COUNT(DISTINCT siparis_id), 2)     AS basarisizlik_orani_yuzde
FROM siparis_urunleri
GROUP BY kategori
ORDER BY bu_kategoriyi_iceren_siparis DESC;
