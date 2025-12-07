-- MySQL dump 10.13  Distrib 8.0.33, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: db_hotel
-- ------------------------------------------------------
-- Server version	5.5.5-10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `kamar`
--

DROP TABLE IF EXISTS `kamar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `kamar` (
  `id_kamar` int(11) NOT NULL AUTO_INCREMENT,
  `nomor_kamar` varchar(10) NOT NULL,
  `tipe` varchar(50) NOT NULL,
  `harga` decimal(10,2) NOT NULL,
  `status` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  PRIMARY KEY (`id_kamar`),
  UNIQUE KEY `nomor_kamar` (`nomor_kamar`),
  KEY `idx_kamar_status` (`status`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`harga` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `reservasi`
--

DROP TABLE IF EXISTS `reservasi`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reservasi` (
  `id_reservasi` int(11) NOT NULL AUTO_INCREMENT,
  `id_user` int(11) NOT NULL,
  `id_kamar` int(11) NOT NULL,
  `tgl_checkin` date NOT NULL,
  `tgl_checkout` date NOT NULL,
  `status` enum('aktif','selesai') NOT NULL DEFAULT 'aktif',
  `total` decimal(10,2) NOT NULL,
  `metode_bayar` enum('cash','transfer','gateway') NOT NULL,
  `jumlah_bayar` decimal(10,2) NOT NULL,
  `status_bayar` enum('pending','berhasil','gagal') NOT NULL DEFAULT 'berhasil',
  `reference_bayar` varchar(100) NOT NULL,
  `paid_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_reservasi`),
  KEY `idx_reservasi_kamar_tgl` (`id_kamar`,`tgl_checkin`,`tgl_checkout`),
  KEY `idx_reservasi_status` (`status`),
  KEY `idx_reservasi_user` (`id_user`),
  CONSTRAINT `fk_reservasi_kamar` FOREIGN KEY (`id_kamar`) REFERENCES `kamar` (`id_kamar`) ON UPDATE CASCADE,
  CONSTRAINT `fk_reservasi_user` FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`) ON UPDATE CASCADE,
  CONSTRAINT `CONSTRAINT_1` CHECK (`tgl_checkout` > `tgl_checkin`),
  CONSTRAINT `CONSTRAINT_2` CHECK (`total` >= 0),
  CONSTRAINT `CONSTRAINT_3` CHECK (`jumlah_bayar` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_before_insert_reservasi
BEFORE INSERT ON Reservasi
FOR EACH ROW
BEGIN
  DECLARE v_conflict INT;

  IF NEW.tgl_checkout <= NEW.tgl_checkin THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Tanggal checkout harus setelah tanggal checkin';
  END IF;

  SELECT COUNT(*) INTO v_conflict
  FROM Reservasi r
  WHERE r.id_kamar = NEW.id_kamar
    AND r.status = 'aktif'
    AND NOT (NEW.tgl_checkout <= r.tgl_checkin OR NEW.tgl_checkin >= r.tgl_checkout);

  IF v_conflict > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Kamar sudah dipesan pada rentang tanggal tersebut';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_before_update_reservasi
BEFORE UPDATE ON Reservasi
FOR EACH ROW
BEGIN
  DECLARE v_conflict INT;

  IF OLD.status = 'selesai' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reservasi berstatus final tidak boleh diubah';
  END IF;

  IF NEW.tgl_checkout <= NEW.tgl_checkin THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Tanggal checkout harus setelah tanggal checkin';
  END IF;

  IF NEW.id_kamar <> OLD.id_kamar
     OR NEW.tgl_checkin <> OLD.tgl_checkin
     OR NEW.tgl_checkout <> OLD.tgl_checkout THEN

    SELECT COUNT(*) INTO v_conflict
    FROM Reservasi r
    WHERE r.id_kamar = NEW.id_kamar
      AND r.id_reservasi <> OLD.id_reservasi
      AND r.status = 'aktif'
      AND NOT (NEW.tgl_checkout <= r.tgl_checkin OR NEW.tgl_checkin >= r.tgl_checkout);

    IF v_conflict > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Perubahan membuat tabrakan dengan reservasi lain';
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `revokedtoken`
--

DROP TABLE IF EXISTS `revokedtoken`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `revokedtoken` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `jti` varchar(64) NOT NULL,
  `id_user` int(11) NOT NULL,
  `revoked_at` datetime NOT NULL DEFAULT current_timestamp(),
  `expires_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `jti` (`jti`),
  KEY `fk_revoked_user` (`id_user`),
  CONSTRAINT `fk_revoked_user` FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user` (
  `id_user` int(11) NOT NULL AUTO_INCREMENT,
  `nama` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('customer','admin') NOT NULL DEFAULT 'customer',
  PRIMARY KEY (`id_user`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `v_laporan_reservasi`
--

DROP TABLE IF EXISTS `v_laporan_reservasi`;
/*!50001 DROP VIEW IF EXISTS `v_laporan_reservasi`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_laporan_reservasi` AS SELECT 
 1 AS `id_reservasi`,
 1 AS `nama_customer`,
 1 AS `email_customer`,
 1 AS `nomor_kamar`,
 1 AS `tipe`,
 1 AS `tgl_checkin`,
 1 AS `tgl_checkout`,
 1 AS `total`,
 1 AS `status`,
 1 AS `status_bayar`,
 1 AS `paid_at`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'db_hotel'
--
/*!50003 DROP FUNCTION IF EXISTS `hitung_total` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `hitung_total`(p_harga DECIMAL(10,2),
  p_checkin DATE,
  p_checkout DATE
) RETURNS decimal(10,2)
    DETERMINISTIC
BEGIN
  IF p_harga IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Harga kamar tidak ditemukan';
  END IF;
  IF p_checkout <= p_checkin THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tanggal checkout harus setelah tanggal checkin';
  END IF;
  RETURN p_harga * GREATEST(DATEDIFF(p_checkout, p_checkin), 1);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `buat_reservasi_dengan_pembayaran` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `buat_reservasi_dengan_pembayaran`(
  IN p_id_user INT,
  IN p_id_kamar INT,
  IN p_tgl_checkin DATE,
  IN p_tgl_checkout DATE,
  IN p_metode_bayar VARCHAR(20),
  IN p_reference_bayar VARCHAR(100)
)
BEGIN
  DECLARE v_harga DECIMAL(10,2);
  DECLARE v_total DECIMAL(10,2);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  IF p_metode_bayar NOT IN ('cash','transfer','gateway') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Metode pembayaran tidak valid (cash|transfer|gateway)';
  END IF;

  IF p_reference_bayar IS NULL OR p_reference_bayar = '' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reference pembayaran wajib diisi';
  END IF;

  CALL _lock_kamar_get_harga(p_id_kamar, v_harga);
  SET v_total = hitung_total(v_harga, p_tgl_checkin, p_tgl_checkout);

  INSERT INTO Reservasi (
    id_user, id_kamar, tgl_checkin, tgl_checkout,
    status, total,
    metode_bayar, jumlah_bayar, status_bayar, reference_bayar, paid_at
  )
  VALUES (
    p_id_user, p_id_kamar, p_tgl_checkin, p_tgl_checkout,
    'aktif', v_total,
    p_metode_bayar, v_total, 'berhasil', p_reference_bayar, CURRENT_TIMESTAMP
  );

  COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `cek_ketersediaan_kamar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `cek_ketersediaan_kamar`(
  IN p_in DATE,
  IN p_out DATE
)
BEGIN
  SELECT k.*
  FROM Kamar k
  WHERE k.status='aktif'
    AND NOT EXISTS (
      SELECT 1
      FROM Reservasi r
      WHERE r.id_kamar = k.id_kamar
        AND r.status = 'aktif'
        AND NOT (p_out <= r.tgl_checkin OR p_in >= r.tgl_checkout)
    )
  ORDER BY k.nomor_kamar;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `checkout_reservasi_admin` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `checkout_reservasi_admin`(IN p_id_reservasi INT)
BEGIN
  CALL update_status_reservasi(p_id_reservasi, 'selesai');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `edit_kamar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `edit_kamar`(
  IN p_id_kamar INT,
  IN p_nomor VARCHAR(10),
  IN p_tipe VARCHAR(50),
  IN p_harga DECIMAL(10,2)
)
BEGIN
  IF p_harga <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Harga harus > 0';
  END IF;

  UPDATE Kamar
  SET nomor_kamar = p_nomor,
      tipe = p_tipe,
      harga = p_harga
  WHERE id_kamar = p_id_kamar;

  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Kamar tidak ditemukan';
  END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_customer_by_email` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_customer_by_email`(IN p_email VARCHAR(100))
BEGIN
  SELECT 
    id_user AS id_customer,
    nama,
    email,
    password,
    role
  FROM `User`
  WHERE email = p_email;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `hapus_kamar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `hapus_kamar`(IN p_id_kamar INT)
BEGIN
  DECLARE v_used INT DEFAULT 0;

  SELECT COUNT(*) INTO v_used
  FROM Reservasi
  WHERE id_kamar = p_id_kamar;

  IF v_used > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Kamar tidak bisa dihapus karena memiliki data reservasi';
  END IF;

  DELETE FROM Kamar
  WHERE id_kamar = p_id_kamar;

  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Kamar tidak ditemukan';
  END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `lihat_kamar_dengan_ketersediaan` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `lihat_kamar_dengan_ketersediaan`(
  IN p_tgl_checkin DATE,
  IN p_tgl_checkout DATE
)
BEGIN
  SELECT 
    k.id_kamar,
    k.nomor_kamar,
    k.tipe,
    k.harga,
    k.status,
    CASE 
      WHEN k.status = 'nonaktif' THEN 'tidak_tersedia'
      WHEN EXISTS (
        SELECT 1
        FROM Reservasi r
        WHERE r.id_kamar = k.id_kamar
          AND r.status = 'aktif'
          AND NOT (p_tgl_checkout <= r.tgl_checkin OR p_tgl_checkin >= r.tgl_checkout)
      ) THEN 'tidak_tersedia'
      ELSE 'tersedia'
    END AS ketersediaan
  FROM Kamar k
  ORDER BY nomor_kamar;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `lihat_laporan_reservasi` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `lihat_laporan_reservasi`()
BEGIN
  SELECT *
  FROM v_laporan_reservasi
  ORDER BY tgl_checkin DESC, id_reservasi DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `lihat_semua_kamar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `lihat_semua_kamar`()
BEGIN
  SELECT id_kamar, nomor_kamar, tipe, harga, status
  FROM Kamar
  ORDER BY nomor_kamar;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `nonaktifkan_kamar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `nonaktifkan_kamar`(IN p_id_kamar INT)
BEGIN
  DECLARE v_used INT DEFAULT 0;

  -- kalau kamu mau tetap menjaga integritas data:
  -- cegah hapus jika pernah dipakai reservasi
  SELECT COUNT(*) INTO v_used
  FROM Reservasi
  WHERE id_kamar = p_id_kamar;

  IF v_used > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Kamar tidak bisa dihapus karena memiliki data reservasi';
  END IF;

  DELETE FROM Kamar
  WHERE id_kamar = p_id_kamar;

  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Kamar tidak ditemukan';
  END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `register_customer` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `register_customer`(
  IN p_nama VARCHAR(100),
  IN p_email VARCHAR(100),
  IN p_password VARCHAR(255)
)
BEGIN
  DECLARE v_exists INT;

  SELECT COUNT(*) INTO v_exists
  FROM `User`
  WHERE email = p_email;

  IF v_exists > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Email sudah terdaftar';
  END IF;

  INSERT INTO `User` (nama, email, password, role)
  VALUES (p_nama, p_email, p_password, 'customer');

  SELECT LAST_INSERT_ID() AS id_customer;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `tambah_kamar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `tambah_kamar`(
  IN p_nomor VARCHAR(10),
  IN p_tipe VARCHAR(50),
  IN p_harga DECIMAL(10,2)
)
BEGIN
  IF p_harga <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Harga harus > 0';
  END IF;

  INSERT INTO Kamar(nomor_kamar, tipe, harga, status)
  VALUES(p_nomor, p_tipe, p_harga, 'aktif');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_reservasi_tanggal_dengan_bayar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_reservasi_tanggal_dengan_bayar`(
  IN p_id_reservasi INT,
  IN p_tgl_checkin DATE,
  IN p_tgl_checkout DATE,
  IN p_metode_bayar VARCHAR(20),
  IN p_reference_bayar VARCHAR(100)
)
BEGIN
  DECLARE v_id_kamar INT;
  DECLARE v_harga DECIMAL(10,2);

  DECLARE v_old_in DATE;
  DECLARE v_old_out DATE;
  DECLARE v_old_nights INT;
  DECLARE v_new_nights INT;

  DECLARE v_status VARCHAR(20);
  DECLARE v_new_total DECIMAL(10,2);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  SELECT id_kamar, tgl_checkin, tgl_checkout, status
    INTO v_id_kamar, v_old_in, v_old_out, v_status
  FROM Reservasi
  WHERE id_reservasi = p_id_reservasi
  FOR UPDATE;

  IF v_id_kamar IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reservasi tidak ditemukan';
  END IF;

  IF v_status <> 'aktif' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Hanya reservasi aktif yang dapat diubah tanggalnya';
  END IF;

  SET v_old_nights = DATEDIFF(v_old_out, v_old_in);
  SET v_new_nights = DATEDIFF(p_tgl_checkout, p_tgl_checkin);

  IF v_new_nights > 0 AND v_new_nights < v_old_nights THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Durasi menginap tidak boleh dikurangi';
  END IF;

  CALL _lock_kamar_get_harga(v_id_kamar, v_harga);
  SET v_new_total = hitung_total(v_harga, p_tgl_checkin, p_tgl_checkout);

  IF v_new_nights > v_old_nights THEN

    IF p_metode_bayar NOT IN ('cash','transfer','gateway') THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Metode pembayaran wajib untuk menambah durasi';
    END IF;

    IF p_reference_bayar IS NULL OR p_reference_bayar = '' THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Reference pembayaran wajib saat menambah durasi';
    END IF;

    UPDATE Reservasi
    SET tgl_checkin     = p_tgl_checkin,
        tgl_checkout    = p_tgl_checkout,
        total           = v_new_total,
        metode_bayar    = p_metode_bayar,
        jumlah_bayar    = v_new_total,
        status_bayar    = 'berhasil',
        reference_bayar = p_reference_bayar,
        paid_at         = CURRENT_TIMESTAMP
    WHERE id_reservasi = p_id_reservasi;

  ELSE
    UPDATE Reservasi
    SET tgl_checkin  = p_tgl_checkin,
        tgl_checkout = p_tgl_checkout,
        total        = v_new_total
    WHERE id_reservasi = p_id_reservasi;
  END IF;

  COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_status_reservasi` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_status_reservasi`(
  IN p_id_reservasi INT,
  IN p_status VARCHAR(20)
)
BEGIN
  DECLARE v_curr VARCHAR(20);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  IF p_status NOT IN ('aktif','selesai') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Status reservasi tidak valid';
  END IF;

  SELECT status INTO v_curr
  FROM Reservasi
  WHERE id_reservasi = p_id_reservasi
  FOR UPDATE;

  IF v_curr IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reservasi tidak ditemukan';
  END IF;

  IF v_curr = p_status THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Status sama, tidak ada perubahan';
  END IF;

  IF v_curr <> 'aktif' AND p_status = 'selesai' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Hanya reservasi aktif yang bisa diselesaikan';
  END IF;

  UPDATE Reservasi
  SET status = p_status
  WHERE id_reservasi = p_id_reservasi;

  COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `_lock_kamar_get_harga` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `_lock_kamar_get_harga`(
  IN p_id_kamar INT,
  OUT p_harga DECIMAL(10,2)
)
BEGIN
  SELECT k.harga INTO p_harga
  FROM Kamar k
  WHERE k.id_kamar = p_id_kamar AND k.status='aktif'
  FOR UPDATE;

  IF p_harga IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Kamar tidak ditemukan atau nonaktif';
  END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `v_laporan_reservasi`
--

/*!50001 DROP VIEW IF EXISTS `v_laporan_reservasi`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_laporan_reservasi` AS select `r`.`id_reservasi` AS `id_reservasi`,`c`.`nama` AS `nama_customer`,`c`.`email` AS `email_customer`,`k`.`nomor_kamar` AS `nomor_kamar`,`k`.`tipe` AS `tipe`,`r`.`tgl_checkin` AS `tgl_checkin`,`r`.`tgl_checkout` AS `tgl_checkout`,`r`.`total` AS `total`,`r`.`status` AS `status`,coalesce(`r`.`status_bayar`,'belum') AS `status_bayar`,`r`.`paid_at` AS `paid_at` from ((`reservasi` `r` join `user` `c` on(`c`.`id_user` = `r`.`id_user`)) join `kamar` `k` on(`k`.`id_kamar` = `r`.`id_kamar`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-12-07 19:01:45
