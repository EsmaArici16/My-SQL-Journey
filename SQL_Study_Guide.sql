/* ==========================================================================
   SQL & PL/SQL MASTER REFERENCE GUIDE (FULL & FORMATTED)
   ========================================================================== */

-- [1] TABLO OLUŞTURMA VE KISITLAMALAR (DDL)
-- Not: CREATE, ALTER, DROP komutları OTOMATİK COMMIT yapar!

CREATE TABLE dersler (
    DersID NUMBER(9) PRIMARY KEY,
    DersAdi VARCHAR2(50) NOT NULL,
    Kredi NUMBER(2) NOT NULL
);

CREATE TABLE Personel (
    PersonelID NUMBER(9) PRIMARY KEY,
    Maas NUMBER(6) NOT NULL,
    CONSTRAINT kontrol_maas CHECK (Maas >= 17000)
);

CREATE TABLE Kitaplar (
    KitapID NUMBER(9) PRIMARY KEY,
    KitapAdi VARCHAR2(99),
    SayfaSayisi NUMBER(5),
    CONSTRAINT kntrl_syfsysi CHECK (SayfaSayisi >= 50)
);

-- [2] VERİ İŞLEME VE GÜNCELLEME (DML)

INSERT INTO dersler (DersID, DersAdi, Kredi) 
VALUES (101, 'Data Management Systems', 4);

INSERT INTO Kitaplar (KitapID, KitapAdi, SayfaSayisi) 
VALUES (12313113, 'Sefiller', 1200);

UPDATE dersler 
SET Kredi = 5 
WHERE DersID = 101;

COMMIT;

-- [3] TEMEL SORGULAR VE FİLTRELEME (CO & EMPLOYEE TABLES)

-- co. Schema Sorguları
SELECT DISTINCT order_status 
FROM co.orders;

SELECT * FROM co.orders 
WHERE (order_status = 'COMPLETE' OR order_status = 'REFUNDED') 
AND store_id = 2;

SELECT * FROM co.orders 
WHERE store_id = 1 
AND order_status != 'CANCELLED';

SELECT full_name, email_address 
FROM co.customers 
WHERE full_name LIKE 'John%' 
OR email_address LIKE '%.com';

-- co.products Aramaları
SELECT * FROM co.products 
WHERE LOWER(product_name) LIKE '%red%';

SELECT * FROM co.products 
WHERE product_name LIKE '%Red%';

SELECT * FROM co.products 
WHERE product_name LIKE '%Blue%' 
AND product_name LIKE 'M%' 
OR product_name LIKE 'S%' 
AND unit_price != 10 
AND unit_price != 20;

-- EMPLOYEE Tablosu Filtreleri
SELECT * FROM EMPLOYEE 
WHERE SALARY < 100000;

SELECT FNAME, LNAME, SALARY 
FROM EMPLOYEE 
WHERE SALARY NOT IN (40000);

SELECT FNAME, LNAME, SALARY 
FROM EMPLOYEE 
WHERE SALARY BETWEEN 40000 AND 50000;

SELECT FNAME, LNAME, SALARY 
FROM EMPLOYEE 
WHERE SALARY IN (25000, 30000, 40000);

SELECT FNAME, LNAME, SALARY 
FROM EMPLOYEE 
WHERE SALARY NOT IN (25000, 30000, 40000);

SELECT FNAME, LNAME, SALARY 
FROM EMPLOYEE 
WHERE SALARY IS NULL;

SELECT FNAME, LNAME, SALARY 
FROM EMPLOYEE 
WHERE SALARY IS NOT NULL;

-- [4] SIRALAMA VE KISITLAMA (ORDER BY & FETCH)

SELECT FNAME, LNAME, SALARY 
FROM EMPLOYEE 
ORDER BY LNAME ASC;

SELECT FNAME, LNAME, SALARY 
FROM EMPLOYEE 
ORDER BY LNAME ASC, FNAME ASC;

SELECT FNAME, LNAME, SALARY 
FROM EMPLOYEE 
ORDER BY LNAME DESC;

SELECT * FROM EMPLOYEE 
FETCH FIRST 4 ROWS ONLY;

-- [5] AGGREGATE FONKSİYONLAR VE GRUPLAMA (GROUP BY & HAVING)

SELECT COUNT(*) 
FROM EMPLOYEE;

SELECT COUNT(FNAME) 
FROM EMPLOYEE 
WHERE SALARY >= 50000;

SELECT MIN(SALARY), MAX(SALARY), AVG(SALARY), SUM(SALARY) 
FROM EMPLOYEE;

SELECT COUNT(PNAME) 
FROM PROJECT;

-- Proje Bazlı Gruplama
SELECT pID, COUNT(ESSN) AS Calisan_Sayisi 
FROM WORKS_ON 
GROUP BY pID;

SELECT pID, COUNT(ESSN) AS CALİSANSAYİSİ, SUM(HOURS) AS TOPLAM_CALISMA_SAATI 
FROM WORKS_ON 
GROUP BY pID;

-- HAVING Örnekleri
SELECT deptNo, MIN(salary) AS En_Dusuk, MAX(salary) AS En_Yuksek 
FROM EMPLOYEE 
GROUP BY deptNo 
HAVING MIN(salary) < 50000;

SELECT deptNo, AVG(salary) AS Bolum_Ortalamasi 
FROM EMPLOYEE 
GROUP BY deptNo 
HAVING AVG(salary) > (SELECT AVG(salary) FROM EMPLOYEE);

-- [6] JOIN VE SET OPERATÖRLERİ

SELECT Ogrenciler.Ad, Notlar.VizeNotu 
FROM Ogrenciler 
INNER JOIN Notlar ON Ogrenciler.OgrenciID = Notlar.OgrenciID;

SELECT fName, lName, salary 
FROM EMPLOYEE, WORKS_ON 
WHERE EMPLOYEE.eSSN = WORKS_ON.eSSN 
AND WORKS_ON.hours > 2;

SELECT Personel.Adi, Personel.BolumID, Bolumler.BolumAdi 
FROM Personel 
LEFT JOIN Bolumler ON Personel.BolumID = Bolumler.BolumID;

SELECT MusteriAdi, Telefon 
FROM Istanbul_Subesi 
UNION 
SELECT MusteriAdi, Telefon 
FROM Ankara_Subesi;

-- [7] FONKSİYONLAR VE DÖNÜŞÜMLER

SELECT UrunAdi, (Fiyat - NVL(Indirim, 0)) AS Guncel_Fiyat 
FROM Urunler;

SELECT AdKodu, UPPER(SUBSTR(AdKodu, 1, 2)) AS Rapor_Ad 
FROM Personel;

SELECT GirisTarihi, TO_CHAR(GirisTarihi, 'YYYY') AS Rapor_Tarihi 
FROM Personel;

-- [8] VERİTABANI NESNELERİ VE DCL

CREATE VIEW Ogrenciler_Iletisim AS 
SELECT Ad, Soyad, Bolum 
FROM Ogrenciler;

CREATE SEQUENCE Kargo_Takip_No 
START WITH 1000 
INCREMENT BY 10;

INSERT INTO Kargo_Takip (Kargo_Takip_No) 
VALUES (Kargo_Takip_No.NEXTVAL);

CREATE PUBLIC SYNONYM Faturalar 
FOR MUHASEBE_FATURA_DETAYLARI_2026_V2;

CREATE INDEX idx_telefon 
ON Musteriler (Telefon);

CREATE USER muhasebe_uzmani 
IDENTIFIED BY 'para1234';

GRANT CONNECT, SELECT, UPDATE 
ON Personel TO muhasebe_uzmani;

-- [9] PL/SQL BLOKLARI, PROCEDURE VE TRIGGERLAR

-- Temel Hesaplama
DECLARE 
    Sayi1 NUMBER(2) := 10; 
    Sayi2 NUMBER(2) := 5; 
    Sonuc NUMBER;
BEGIN 
    sonuc := Sayi1 + Sayi2;
    DBMS_OUTPUT.PUT_LINE('Toplam: ' || sonuc);
END;

-- FOR Döngüsü
DECLARE 
    sonuc NUMBER;
BEGIN 
    FOR sayac IN 1..10 LOOP
        sonuc := 3 * sayac;
        DBMS_OUTPUT.PUT_LINE('3 x ' || sayac || ' = ' || sonuc);
    END LOOP;
END;

-- Procedure ve Trigger
CREATE OR REPLACE PROCEDURE KDV_Hesapla(fiyat IN NUMBER) IS
    sonuc NUMBER;
BEGIN 
    sonuc := (fiyat * 1.20);
    DBMS_OUTPUT.PUT_LINE('KDV Dahil Fiyat:' || sonuc);
END;

CREATE OR REPLACE TRIGGER Fiyat_Yedekle 
BEFORE UPDATE ON Urunler 
FOR EACH ROW 
BEGIN 
    INSERT INTO Fiyat_Gecmisi (UrunID, EskiFiyat, DegisimTarihi)
    VALUES (:OLD.UrunID, :OLD.Fiyat, SYSDATE);
END;

-- [10] HACKERRANK ÇÖZÜMLERİ VE REGEX

SELECT COUNT(CITY) - COUNT(DISTINCT CITY) 
FROM STATION;

SELECT CITY, LENGTH(CITY) 
FROM STATION 
ORDER BY LENGTH(CITY) ASC, CITY ASC 
FETCH FIRST 1 ROWS ONLY;

SELECT CITY, LENGTH(CITY) 
FROM STATION 
ORDER BY LENGTH(CITY) DESC, CITY ASC 
FETCH FIRST 1 ROWS ONLY;

-- Regex Filtreleri
SELECT DISTINCT CITY 
FROM STATION 
WHERE REGEXP_LIKE(CITY, '^[AEIOU]', 'i');

SELECT DISTINCT CITY 
FROM STATION 
WHERE NOT REGEXP_LIKE(CITY, '^[aeiou]|[aeiou]$', 'i');

-- BST (Binary Search Tree)
SELECT DISTINCT N, 
    CASE 
        WHEN P IS NULL THEN 'Root' 
        WHEN N IN (SELECT P FROM BST) THEN 'Inner' 
        ELSE 'Leaf' 
    END AS BST_Type
FROM BST 
ORDER BY N ASC;

-- [11] OCCUPATIONS VE ANALİTİK FONKSİYONLAR

SELECT Name || '(' || SUBSTR(Occupation, 1, 1) || ')' 
FROM OCCUPATIONS 
ORDER BY Name ASC;

SELECT 'There are a total of ' || COUNT(Occupation) || ' ' || LOWER(Occupation) || 's.' 
FROM OCCUPATIONS 
GROUP BY Occupation 
ORDER BY COUNT(Occupation) ASC, Occupation ASC;

-- Window Functions (RANK, DENSE_RANK)
SELECT CITY, SALESMAN_ID, AMOUNT, 
    DENSE_RANK() OVER (PARTITION BY CITY ORDER BY AMOUNT DESC) AS sehir_ici_sira 
FROM SALES;

-- CTE ile Şampiyonu Bulma
WITH SatisSiralaması AS (
    SELECT CITY, SALESMAN_ID, AMOUNT, 
        DENSE_RANK() OVER (PARTITION BY CITY ORDER BY AMOUNT DESC) AS sira 
    FROM SALES
)
SELECT * FROM SatisSiralaması 
WHERE sira = 1;

WITH isimlistesi AS (
    SELECT Name, Occupation, 
        DENSE_RANK() OVER (PARTITION BY Occupation ORDER BY Name ASC) AS sira 
    FROM OCCUPATIONS
)
SELECT * FROM isimlistesi;

-- [12] PROFESYONEL İPUÇLARI
-- 1!) Her zaman önce sırala, sonra kısıtla!
-- 2!) Profesyonel Kural: SUM, COUNT, AVG gibi fonksiyonlar HAVING ile kullanılır.
-- 3!) Subqueries: İçerideki sorgu önce çalışır, sonucu dışarıya verir.
