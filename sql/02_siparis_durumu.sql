-- 02 · Sipariş durumu ve iptal/red sebepleri
-- Soru: Teslim edilmeyen siparişler hangi durumda kaldı ve neden?

-- Durum dağılımı
SELECT
    durum,
    COUNT(*)                                            AS siparis_sayisi,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS pay_yuzde  -- OVER (): tüm tablonun toplamına böl
FROM siparisler
GROUP BY durum                 -- aynı duruma sahip siparişleri tek satırda topla
ORDER BY siparis_sayisi DESC;  -- en çoktan en aza sırala
