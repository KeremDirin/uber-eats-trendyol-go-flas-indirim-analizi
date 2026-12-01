-- 01 · Genel özet
-- Soru: Veride kaç sipariş, kaç müşteri var? Siparişlerin yüzde kaçı teslim edildi?
-- Ortalama sipariş değeri (AOV) ne kadar?

SELECT
    COUNT(*)                                   AS toplam_siparis,      -- tablodaki tüm satırları say
    COUNT(DISTINCT musteri_id)                 AS farkli_musteri,      -- aynı müşteriyi bir kez say
    SUM(basarili)                              AS teslim_edilen,       -- basarili=1 olanları topla
    COUNT(*) - SUM(basarili)                   AS basarisiz,           -- geri kalanı başarısız
    ROUND(100.0 * SUM(basarili) / COUNT(*), 2) AS tamamlanma_orani_yuzde,
    ROUND(100.0 * (COUNT(*) - SUM(basarili)) / COUNT(*), 2) AS basarisizlik_orani_yuzde,
    ROUND(AVG(sepet_tutari), 1)                AS ort_sepet_tutari_rs, -- AOV (indirim öncesi)
    ROUND(AVG(odenen_tutar), 1)                AS ort_odenen_tutar_rs, -- AOV (indirim sonrası)
    MIN(siparis_zamani)::DATE                  AS ilk_siparis_tarihi,
    MAX(siparis_zamani)::DATE                  AS son_siparis_tarihi
FROM siparisler;
