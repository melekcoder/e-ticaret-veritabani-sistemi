-- Veritabanını sıfırdan oluştur ve kullanmaya başla
-- (Dosya tekrar çalıştırılabilsin diye varsa önce eskisini siler.)
DROP DATABASE IF EXISTS ETicaretSistemi;
CREATE DATABASE ETicaretSistemi CHARACTER SET utf8mb4;
USE ETicaretSistemi;

-- 1. Müşteri Tablosu
CREATE TABLE Musteri (
    musteri_id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL
);

-- 2. Adres Tablosu
CREATE TABLE Adres (
    adres_id INT AUTO_INCREMENT PRIMARY KEY,
    musteri_id INT,
    sehir VARCHAR(50),
    ilce VARCHAR(50),
    acik_adres TEXT,
    FOREIGN KEY (musteri_id) REFERENCES Musteri(musteri_id) ON DELETE CASCADE
);

-- 3. Kategori Tablosu
CREATE TABLE Kategori (
    kategori_id INT AUTO_INCREMENT PRIMARY KEY,
    kategori_adi VARCHAR(100) NOT NULL
);

-- 4. Satıcı Tablosu
CREATE TABLE Satici (
    satici_id INT AUTO_INCREMENT PRIMARY KEY,
    magaza_adi VARCHAR(100) NOT NULL
);

-- 5. Ürün Tablosu
CREATE TABLE Urun (
    urun_id INT AUTO_INCREMENT PRIMARY KEY,
    urun_adi VARCHAR(100) NOT NULL,
    fiyat DECIMAL(10,2) NOT NULL,
    adet INT NOT NULL,
    kategori_id INT,
    satici_id INT,
    CONSTRAINT chk_urun_fiyat CHECK (fiyat >= 0),
    CONSTRAINT chk_urun_adet CHECK (adet >= 0),   -- stok eksiye düşemez
    FOREIGN KEY (kategori_id) REFERENCES Kategori(kategori_id),
    FOREIGN KEY (satici_id) REFERENCES Satici(satici_id)
);

-- 6. Sipariş Tablosu
CREATE TABLE Siparis (
    siparis_id INT AUTO_INCREMENT PRIMARY KEY,
    musteri_id INT,
    adres_id INT,
    tarih DATETIME DEFAULT CURRENT_TIMESTAMP,
    toplam_tutar DECIMAL(10,2),
    FOREIGN KEY (musteri_id) REFERENCES Musteri(musteri_id),
    FOREIGN KEY (adres_id) REFERENCES Adres(adres_id)
);

-- 7. Sipariş Detay Tablosu
CREATE TABLE Siparis_Detay (
    siparis_id INT,
    urun_id INT,
    miktar INT NOT NULL,
    birim_fiyat DECIMAL(10,2) NOT NULL,   -- satış anındaki fiyat; ürün fiyatı sonradan değişse de korunur
    CONSTRAINT chk_detay_miktar CHECK (miktar > 0),
    CONSTRAINT chk_detay_birim_fiyat CHECK (birim_fiyat >= 0),
    PRIMARY KEY (siparis_id, urun_id),
    FOREIGN KEY (siparis_id) REFERENCES Siparis(siparis_id) ON DELETE CASCADE,
    FOREIGN KEY (urun_id) REFERENCES Urun(urun_id)
);

-- 8. Değerlendirme Tablosu
CREATE TABLE Degerlendirme (
    degerlendirme_id INT AUTO_INCREMENT PRIMARY KEY,
    musteri_id INT,
    urun_id INT,
    satici_id INT,
    puan INT CHECK (puan BETWEEN 1 AND 5),
    yorum TEXT,
    tarih DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (musteri_id) REFERENCES Musteri(musteri_id),
    FOREIGN KEY (urun_id) REFERENCES Urun(urun_id),
    FOREIGN KEY (satici_id) REFERENCES Satici(satici_id)
);

-- 9. İade Tablosu
CREATE TABLE Iade (
    iade_id INT AUTO_INCREMENT PRIMARY KEY,
    siparis_id INT,
    urun_id INT,
    musteri_id INT,
    iade_nedeni TEXT,
    FOREIGN KEY (siparis_id) REFERENCES Siparis(siparis_id),
    FOREIGN KEY (urun_id) REFERENCES Urun(urun_id),
    FOREIGN KEY (musteri_id) REFERENCES Musteri(musteri_id)
);