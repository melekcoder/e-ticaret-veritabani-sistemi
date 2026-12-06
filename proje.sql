-- Hangi veritabanına ekleyeceğimizi belirtiyoruz
USE ETicaretSistemi;

-- Müşteri Ekleme
INSERT INTO Musteri (ad, soyad) VALUES 
('Mehmet', 'Erbilir'), ('Polat', 'Alemdar'), ('Bahri', 'Demir');

-- Adres Ekleme
INSERT INTO Adres (musteri_id, sehir, ilce, acik_adres) VALUES 
(1, 'İstanbul', 'Kadıköy', 'Moda Cad. No:1'),
(2, 'Ankara', 'Çankaya', 'Tunalı Hilmi Cad. No:10'),
(3, 'İzmir', 'Bornova', 'Ege Üniversitesi Yanı');

-- Kategori Ekleme
INSERT INTO Kategori (kategori_adi) VALUES 
('Elektronik'), ('Giyim'), ('KişiselBakım');

-- Satıcı Ekleme
INSERT INTO Satici (magaza_adi) VALUES 
('TeknolojiDev'), ('ZARA'), ('DermoEczane');

-- Ürün Ekleme
INSERT INTO Urun (urun_adi, fiyat, adet, kategori_id, satici_id) VALUES 
('Akıllı Telefon', 25000.00, 50, 1, 1),
('Dizüstü Bilgisayar', 45000.00, 30, 1, 1),
('Kışlık Mont', 1500.00, 100, 2, 2),
('Dermoeczane Kremi', 120.00, 200, 3, 3);

-- Sipariş Ekleme
INSERT INTO Siparis (musteri_id, adres_id, toplam_tutar) VALUES 
(1, 1, 26500.00), 
(2, 2, 120.00);

-- Sipariş Detay Ekleme (Hangi siparişte hangi üründen kaç tane, hangi fiyattan var)
INSERT INTO Siparis_Detay (siparis_id, urun_id, miktar, birim_fiyat) VALUES
(1, 1, 1, 25000.00),
(1, 3, 1, 1500.00),
(2, 4, 1, 120.00);

-- Değerlendirme Ekleme
INSERT INTO Degerlendirme (musteri_id, urun_id, satici_id, puan, yorum) VALUES 
(1, 1, 1, 5, 'Harika bir telefon, çok hızlı geldi.'),
(2, 4, 3, 4, 'Paketleme çok iyiydi.');

-- İade Ekleme
INSERT INTO Iade (siparis_id, urun_id, musteri_id, iade_nedeni) VALUES 
(1, 3, 1, 'Beden uymadı, bir küçüğünü alacağım.');


-- 3.a Sayısal bir sütunun ortalamasını alma
SELECT AVG(fiyat) AS ortalama_urun_fiyati
FROM Urun;


-- 3.b Başarılı UPDATE işlemi
UPDATE Urun
SET fiyat = 26000.00
WHERE urun_id = 1;


-- 3.c Başarılı INSERT işlemi
INSERT INTO Musteri (ad, soyad)
VALUES ('Zeynep', 'Arslan');


-- 3.d Trigger oluşturma
-- stok_kontrol: stok yetmiyorsa sipariş detayını hiç eklemez, anlaşılır bir hata verir
DROP TRIGGER IF EXISTS stok_kontrol;

DELIMITER //

CREATE TRIGGER stok_kontrol
BEFORE INSERT ON Siparis_Detay
FOR EACH ROW
BEGIN
    DECLARE mevcut_stok INT;

    SELECT adet INTO mevcut_stok
    FROM Urun
    WHERE urun_id = NEW.urun_id;

    IF mevcut_stok < NEW.miktar THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Yetersiz stok: siparis miktari mevcut stoktan fazla.';
    END IF;
END //

DELIMITER ;

-- stok_azalt: sipariş detayı eklenince ürünün stoğunu düşürür
DROP TRIGGER IF EXISTS stok_azalt;

DELIMITER //

CREATE TRIGGER stok_azalt
AFTER INSERT ON Siparis_Detay
FOR EACH ROW
BEGIN
    UPDATE Urun
    SET adet = adet - NEW.miktar
    WHERE urun_id = NEW.urun_id;
END //

DELIMITER ;


-- 3.d Trigger'ı çalıştıran kod
INSERT INTO Siparis (musteri_id, adres_id, toplam_tutar)
VALUES (3, 3, 45000.00);

SET @yeni_siparis_id = LAST_INSERT_ID();

-- Birim fiyat, ürünün o anki fiyatından alınır
SELECT fiyat INTO @birim_fiyat
FROM Urun
WHERE urun_id = 2;

INSERT INTO Siparis_Detay (siparis_id, urun_id, miktar, birim_fiyat)
VALUES (@yeni_siparis_id, 2, 1, @birim_fiyat);


-- 3.d Trigger sonucunu kontrol etme
SELECT urun_id, urun_adi, adet
FROM Urun
WHERE urun_id = 2;

-- 3.d Yetersiz stok denemesi
-- Bu satırı ayrıca çalıştırırsanız 'Yetersiz stok' hatası alırsınız ve stok değişmez.
-- (Yorum satırı olarak bırakıldı, yoksa dosyanın geri kalanı çalışmazdı.)
-- INSERT INTO Siparis_Detay (siparis_id, urun_id, miktar, birim_fiyat)
-- VALUES (3, 3, 999, 1500.00);


-- 3.e Başarılı JOIN sorgusu
SELECT 
    s.siparis_id,
    m.ad,
    m.soyad,
    u.urun_adi,
    sd.miktar,
    sd.birim_fiyat,
    sd.miktar * sd.birim_fiyat AS satir_tutari,
    s.toplam_tutar
FROM Siparis s
JOIN Musteri m ON s.musteri_id = m.musteri_id
JOIN Siparis_Detay sd ON s.siparis_id = sd.siparis_id
JOIN Urun u ON sd.urun_id = u.urun_id;


-- 3.f GROUP BY ve ORDER BY sorgusu
SELECT 
    k.kategori_adi,
    COUNT(u.urun_id) AS urun_sayisi,
    AVG(u.fiyat) AS ortalama_fiyat
FROM Kategori k
JOIN Urun u ON k.kategori_id = u.kategori_id
GROUP BY k.kategori_adi
ORDER BY ortalama_fiyat DESC;


-- 3.g İç içe sorgu 1
SELECT urun_adi, fiyat
FROM Urun
WHERE fiyat > (
    SELECT AVG(fiyat)
    FROM Urun
);


-- 3.g İç içe sorgu 2
SELECT ad, soyad
FROM Musteri
WHERE musteri_id IN (
    SELECT musteri_id
    FROM Siparis
);


-- 3.h Saklı yordam 1
DROP PROCEDURE IF EXISTS MusteriSiparisleri;

DELIMITER //

CREATE PROCEDURE MusteriSiparisleri(IN p_musteri_id INT)
BEGIN
    SELECT 
        s.siparis_id,
        s.tarih,
        s.toplam_tutar
    FROM Siparis s
    WHERE s.musteri_id = p_musteri_id;
END //

DELIMITER ;

CALL MusteriSiparisleri(1);


-- 3.h Saklı yordam 2
DROP PROCEDURE IF EXISTS KategoriUrunleri;

DELIMITER //

CREATE PROCEDURE KategoriUrunleri(IN p_kategori_id INT)
BEGIN
    SELECT 
        urun_adi,
        fiyat,
        adet
    FROM Urun
    WHERE kategori_id = p_kategori_id;
END //

DELIMITER ;

CALL KategoriUrunleri(1);


-- 3.i Fonksiyon 1
DROP FUNCTION IF EXISTS KdvliFiyat;

DELIMITER //

CREATE FUNCTION KdvliFiyat(p_fiyat DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN p_fiyat * 1.20;
END //

DELIMITER ;

SELECT urun_adi, fiyat, KdvliFiyat(fiyat) AS kdvli_fiyat
FROM Urun;


-- 3.i Fonksiyon 2
DROP FUNCTION IF EXISTS StokDurumu;

DELIMITER //

CREATE FUNCTION StokDurumu(p_adet INT)
RETURNS VARCHAR(30)
DETERMINISTIC
BEGIN
    IF p_adet > 50 THEN
        RETURN 'Stok yeterli';
    ELSEIF p_adet > 0 THEN
        RETURN 'Stok az';
    ELSE
        RETURN 'Stok yok';
    END IF;
END //

DELIMITER ;

SELECT urun_adi, adet, StokDurumu(adet) AS stok_durumu
FROM Urun;