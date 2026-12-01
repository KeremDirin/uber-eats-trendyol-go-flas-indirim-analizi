# Veri

**Bu veri Trendyol Go verisi değildir.** Benzer bir food delivery verisi üzerinde yöntem gösterimi için kullanılmıştır.

| | |
|---|---|
| Kaynak | [Food Delivery Order History Data (Kaggle, sujalsuthar)](https://www.kaggle.com/datasets/sujalsuthar/food-delivery-order-history-data) |
| Lisans | MIT |
| Dosya | `raw/order_history_kaggle_data.csv` (değiştirilmeden kopyalandı) |
| Kapsam | 21.321 sipariş, 11.607 müşteri, 6 restoran (adları kurgusal), Delhi NCR, 1 Eylül 2024 – 31 Ocak 2025 |
| Para birimi | Hindistan rupisi (Rs) |

## Bilinmesi gereken sınırlar
- Veri bir restoran grubunun sipariş geçmişi. Uygulama içi adımlar (listeye bakma, arama, sepete ekleme) **yok**; sadece verilmiş siparişler ve sonuçları var.
- Siparişlerin %99,1'i teslim edilmiş. Başarısız sipariş sayısı 190, bu yüzden saat veya kategoriye göre başarısızlık oranları küçük sayılara dayanıyor.
- Siparişlerin %68'i tek bir pizza restoranından geliyor; kategori dağılımı bu restoranın menüsüne doğru kayık.
- Müşterinin başka restoranlardan verdiği siparişler görünmüyor.
