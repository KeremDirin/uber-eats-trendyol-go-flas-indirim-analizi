-- 05 · Haftanın gününe göre kırılım
-- Soru: Hafta içi ile hafta sonu arasında sipariş hacmi ve sepet tutarı farkı var mı?

SELECT
    isodow(siparis_zamani)                     AS gun_no,   -- 1 = Pazartesi ... 7 = Pazar
    CASE isodow(siparis_zamani)
        WHEN 1 THEN 'Pazartesi' WHEN 2 THEN 'Salı'  WHEN 3 THEN 'Çarşamba'
        WHEN 4 THEN 'Perşembe'  WHEN 5 THEN 'Cuma'  WHEN 6 THEN 'Cumartesi'
        ELSE 'Pazar'
    END                                        AS gun,
    COUNT(*)                                   AS siparis_sayisi,
    ROUND(100.0 * (COUNT(*) - SUM(basarili)) / COUNT(*), 2) AS basarisizlik_orani_yuzde,
    ROUND(AVG(sepet_tutari), 1)                AS ort_sepet_tutari_rs
FROM siparisler
GROUP BY gun_no, gun
ORDER BY gun_no;
