-- 07 · İndirimli ve indirimsiz siparişlerin karşılaştırması
-- Soru: İndirimli siparişler sepet tutarı, başarısızlık oranı ve puan açısından indirimsizlerden farklı mı?
-- Not: Bu bir A/B testi değildir. İndirim rastgele dağıtılmadığı için fark "indirim yüzünden" diye okunamaz,
-- sadece iki grup arasında fark olup olmadığını gösterir.

SELECT
    CASE WHEN indirimli = 1 THEN 'İndirimli' ELSE 'İndirimsiz' END AS grup,
    COUNT(*)                                   AS siparis_sayisi,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pay_yuzde,
    ROUND(AVG(sepet_tutari), 1)                AS ort_sepet_tutari_rs,
    ROUND(AVG(odenen_tutar), 1)                AS ort_odenen_tutar_rs,
    ROUND(100.0 * (COUNT(*) - SUM(basarili)) / COUNT(*), 2) AS basarisizlik_orani_yuzde,
    ROUND(AVG(puan), 2)                        AS ort_puan,        -- AVG boş (puansız) satırları otomatik atlar
    COUNT(puan)                                AS puanlanan_siparis
FROM siparisler
GROUP BY grup
ORDER BY grup;
