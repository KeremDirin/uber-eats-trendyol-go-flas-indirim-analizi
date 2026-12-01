-- 04 · Saate göre kırılım
-- Soru: Siparişler günün hangi saatlerinde yoğunlaşıyor? Başarısızlık oranı ve sepet tutarı saate göre değişiyor mu?
-- Flaş indirimin "ne zaman" açılacağı kararına veri sağlar.

SELECT
    hour(siparis_zamani)                       AS saat,               -- 0-23 arası saat
    COUNT(*)                                   AS siparis_sayisi,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS gunluk_pay_yuzde,
    COUNT(*) - SUM(basarili)                   AS basarisiz,
    ROUND(100.0 * (COUNT(*) - SUM(basarili)) / COUNT(*), 2) AS basarisizlik_orani_yuzde,
    ROUND(AVG(sepet_tutari), 1)                AS ort_sepet_tutari_rs,
    ROUND(100.0 * AVG(indirimli), 1)           AS indirimli_siparis_yuzde  -- indirimli=1/0 olduğu için ortalaması = oran
FROM siparisler
GROUP BY saat
ORDER BY saat;
