-- 03 · İptal / red sebepleri
-- Soru: Başarısız siparişlerde sebep kimden kaynaklanıyor? Müşteri mi, platform mu, restoran mı?

SELECT
    COALESCE(iptal_sebebi, 'Sebep girilmemiş') AS iptal_sebebi,  -- COALESCE: boşsa yerine bu metni yaz
    COUNT(*)                                   AS siparis_sayisi
FROM siparisler
WHERE basarili = 0             -- sadece teslim edilmeyen siparişler
GROUP BY 1                     -- 1 = SELECT'teki ilk kolon (iptal_sebebi)
ORDER BY siparis_sayisi DESC;
