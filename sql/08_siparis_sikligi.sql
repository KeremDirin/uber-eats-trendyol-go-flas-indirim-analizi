-- 08 · Sipariş sıklığı (order frequency)
-- Soru: Müşteriler kaç kez sipariş veriyor? Tekrar sipariş veren müşteri oranı ne?
-- Not: Veri tek bir restoran grubunun siparişleri. Müşterinin başka restoranlardan verdiği siparişleri göremiyoruz,
-- yani buradaki sıklık "bu restoranlara dönme sıklığı"dır.

WITH musteri AS (                          -- WITH: önce ara tablo hazırla, sonra onu kullan
    SELECT
        musteri_id,
        COUNT(*) AS siparis_sayisi
    FROM siparisler
    GROUP BY musteri_id
)
SELECT
    CASE
        WHEN siparis_sayisi = 1  THEN '1 sipariş'
        WHEN siparis_sayisi = 2  THEN '2 sipariş'
        WHEN siparis_sayisi <= 4 THEN '3-4 sipariş'
        WHEN siparis_sayisi <= 9 THEN '5-9 sipariş'
        ELSE '10+ sipariş'
    END                                        AS siparis_grubu,
    MIN(siparis_sayisi)                        AS sira,          -- sadece sıralamak için
    COUNT(*)                                   AS musteri_sayisi,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS musterilerin_yuzde_kaci,
    SUM(siparis_sayisi)                        AS toplam_siparis,
    ROUND(100.0 * SUM(siparis_sayisi) / SUM(SUM(siparis_sayisi)) OVER (), 1) AS siparislerin_yuzde_kaci
FROM musteri
GROUP BY siparis_grubu
ORDER BY sira;
