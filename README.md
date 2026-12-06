# E-Ticaret Veritabanı Sistemi

MySQL ile tasarlanmış bir e-ticaret veritabanı. Müşterileri, adresleri, ürünleri, kategorileri, satıcıları, siparişleri, değerlendirmeleri ve iadeleri kapsar. Proje; örnek veriler, sorgu örnekleri, iki trigger, iki saklı yordam ve iki fonksiyon içerir.

**Veri bütünlüğü:**
- Her sipariş satırı, ürünün **satış anındaki fiyatını** (`birim_fiyat`) saklar. Ürünün fiyatı sonradan değişse de eski siparişlerin tutarları doğru kalır.
- Stok yetmeyen bir sipariş satırı eklenemez; `stok_kontrol` trigger'ı anlaşılır bir hata mesajı verir.
- `CHECK` kısıtları sayesinde stok ve fiyat eksiye düşemez, sipariş miktarı 0 veya negatif olamaz.

## Veritabanı yapısı

```mermaid
erDiagram
    Musteri ||--o{ Adres : "sahiptir"
    Musteri ||--o{ Siparis : "verir"
    Adres ||--o{ Siparis : "teslimat adresi"
    Siparis ||--|{ Siparis_Detay : "içerir"
    Urun ||--o{ Siparis_Detay : "yer alır"
    Kategori ||--o{ Urun : "kapsar"
    Satici ||--o{ Urun : "satar"
    Musteri ||--o{ Degerlendirme : "yazar"
    Urun ||--o{ Degerlendirme : "alır"
    Satici ||--o{ Degerlendirme : "alır"
    Musteri ||--o{ Iade : "talep eder"
    Siparis ||--o{ Iade : "iade edilir"
    Urun ||--o{ Iade : "iade edilir"

    Musteri {
        int musteri_id PK
        varchar ad
        varchar soyad
    }
    Adres {
        int adres_id PK
        int musteri_id FK
        varchar sehir
        varchar ilce
        text acik_adres
    }
    Kategori {
        int kategori_id PK
        varchar kategori_adi
    }
    Satici {
        int satici_id PK
        varchar magaza_adi
    }
    Urun {
        int urun_id PK
        varchar urun_adi
        decimal fiyat
        int adet
        int kategori_id FK
        int satici_id FK
    }
    Siparis {
        int siparis_id PK
        int musteri_id FK
        int adres_id FK
        datetime tarih
        decimal toplam_tutar
    }
    Siparis_Detay {
        int siparis_id PK, FK
        int urun_id PK, FK
        int miktar
        decimal birim_fiyat
    }
    Degerlendirme {
        int degerlendirme_id PK
        int musteri_id FK
        int urun_id FK
        int satici_id FK
        int puan
        text yorum
        datetime tarih
    }
    Iade {
        int iade_id PK
        int siparis_id FK
        int urun_id FK
        int musteri_id FK
        text iade_nedeni
    }
```

## Dosyalar

| Dosya | İçerik |
|---|---|
| `sistem.sql` | `ETicaretSistemi` veritabanını ve 9 tabloyu oluşturur. |
| `proje.sql` | Örnek verileri ekler; sorgu, trigger, saklı yordam ve fonksiyon örneklerini içerir. |

### `proje.sql` içindekiler

| Bölüm | Konu | Örnek |
|---|---|---|
| 3.a | Toplama fonksiyonu | Ortalama ürün fiyatı (`AVG`) |
| 3.b | `UPDATE` | Bir ürünün fiyatını güncelleme |
| 3.c | `INSERT` | Yeni müşteri ekleme |
| 3.d | Trigger | `stok_kontrol`: stok yetmiyorsa ekleme hata verir; `stok_azalt`: siparişe ürün eklenince stok otomatik düşer |
| 3.e | `JOIN` | Sipariş, müşteri ve ürün bilgileri; birim fiyat ve satır tutarıyla |
| 3.f | `GROUP BY` / `ORDER BY` | Kategori başına ürün sayısı ve ortalama fiyat |
| 3.g | İç içe sorgu | Ortalamanın üstündeki ürünler; sipariş vermiş müşteriler |
| 3.h | Saklı yordam | `MusteriSiparisleri`, `KategoriUrunleri` |
| 3.i | Fonksiyon | `KdvliFiyat` (%20 KDV ekler), `StokDurumu` (stok seviyesini yazıyla verir) |

## Kurulum ve çalıştırma

Gereksinim: **MySQL 8.0** ve **MySQL Workbench** (ya da `mysql` komut satırı istemcisi).

**MySQL Workbench ile:**

1. `sistem.sql` dosyasını açıp çalıştırın.
2. Ardından `proje.sql` dosyasını açıp çalıştırın.

**Komut satırıyla:**

```bash
mysql -u root -p < sistem.sql
mysql -u root -p < proje.sql
```

> **Not:** `sistem.sql` her çalıştırıldığında veritabanını sıfırdan kurar; varsa eski veritabanı ve içindeki veriler silinir. Baştan başlamak için iki dosyayı aynı sırayla yeniden çalıştırmanız yeterlidir.

## Kullanılan teknolojiler

- MySQL 8.0
- SQL: tablolar, yabancı anahtarlar, `CHECK` kısıtları, trigger'lar (`SIGNAL` ile hata üretme), saklı yordam, fonksiyon
