-- 10 · Sipariş sonrası süreç hunisi
-- Önemli: Bu veride uygulama içi adımlar (listeye bakma, arama, sepete ekleme) YOK.
-- Sadece sipariş verildikten sonraki adımları görebiliyoruz. Yani bu huni, sohbetteki 6 adımlı huninin
-- 6. adımından ("Siparişi onayla") sonrasını gösterir; 3. adımdaki (Flaş İndirim'de arama) düşüşü ölçemez.

SELECT 1 AS adim_no, 'Sipariş verildi' AS adim, COUNT(*) AS siparis_sayisi
FROM siparisler
UNION ALL                                   -- UNION ALL: alt alta sonuçları birleştir
SELECT 2, 'Restoran kabul etti (reddedilmedi)', COUNT(*)
FROM siparisler
WHERE durum <> 'Rejected'
UNION ALL
SELECT 3, 'Teslim edildi', COUNT(*)
FROM siparisler
WHERE durum = 'Delivered'
UNION ALL
SELECT 4, 'Teslim edildi ve puanlandı', COUNT(*)
FROM siparisler
WHERE durum = 'Delivered' AND puan IS NOT NULL
ORDER BY adim_no;
