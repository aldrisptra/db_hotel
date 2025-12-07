// src/controllers/reservasiController.js
import pool, { callSP, mapSQLError, createReservasiAndReturn } from "../db.js";

// helper kecil validasi email/date optional (biar rapi)
const isValidDate = (d) => !!d && !Number.isNaN(new Date(d).getTime());

// POST /api/reservasi  (booking + bayar langsung)
export const createReservasi = async (req, res) => {
  try {
    const id_user = req.user?.id_user; // ✅ hasil normalize middleware

    if (!id_user) {
      return res.status(401).json({
        error: "User belum terautentikasi. Silakan login terlebih dahulu.",
      });
    }

    const {
      id_kamar,
      tgl_checkin,
      tgl_checkout,
      metode_bayar,
      reference_bayar,
    } = req.body || {};

    if (!id_kamar || !tgl_checkin || !tgl_checkout) {
      return res.status(400).json({
        error: "id_kamar, tgl_checkin, tgl_checkout wajib",
      });
    }

    if (!isValidDate(tgl_checkin) || !isValidDate(tgl_checkout)) {
      return res.status(400).json({
        error: "Format tanggal tidak valid",
      });
    }

    // ✅ aturan bisnis kamu: booking wajib bayar langsung
    if (!metode_bayar) {
      return res.status(400).json({
        error:
          "metode_bayar wajib (cash|transfer|gateway). Reservasi harus dibayar saat pembuatan.",
      });
    }

    const row = await createReservasiAndReturn({
      id_user,
      id_kamar,
      tgl_checkin,
      tgl_checkout,
      metode_bayar,
      reference_bayar: reference_bayar ?? null,
    });

    res.status(201).json({
      message: "Reservasi dibuat & pembayaran berhasil",
      data: row,
    });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// GET /api/reservasi/:id
export const getReservasiById = async (req, res) => {
  try {
    const isAdmin = req.user?.role === "admin";
    const idUser = req.user?.id_user; // dari middleware kamu sudah dinormalisasi

    const sql = `
      SELECT 
        r.id_reservasi,
        u.nama       AS nama_user,
        u.email      AS email_user,
        k.nomor_kamar,
        k.tipe       AS tipe_kamar,
        k.harga      AS harga_kamar,
        r.tgl_checkin,
        r.tgl_checkout,
        r.status,
        r.total,
        r.metode_bayar,
        r.jumlah_bayar,
        r.status_bayar,
        r.reference_bayar,
        r.paid_at
      FROM Reservasi r
      JOIN \`User\` u ON r.id_user = u.id_user
      JOIN Kamar   k ON r.id_kamar = k.id_kamar
      WHERE r.id_reservasi = ?
      ${isAdmin ? "" : "AND r.id_user = ?"}
      LIMIT 1
    `;

    const params = isAdmin ? [req.params.id] : [req.params.id, idUser];

    const [rows] = await pool.query(sql, params);

    if (!rows.length) {
      // sengaja 404 biar tidak bocorin keberadaan reservasi orang lain
      return res.status(404).json({ error: "Reservasi tidak ditemukan" });
    }

    res.json({ data: rows[0] });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// PUT /api/reservasi/:id/tanggal
export const updateReservasiTanggal = async (req, res) => {
  try {
    const { tgl_checkin, tgl_checkout, metode_bayar, reference_bayar } =
      req.body || {};

    if (!tgl_checkin || !tgl_checkout) {
      return res
        .status(400)
        .json({ error: "tgl_checkin dan tgl_checkout wajib" });
    }

    const isAdmin = req.user?.role === "admin";
    const idUser = req.user?.id_user; // hasil normalisasi middleware kamu

    // ✅ ambil owner reservasi
    const [ownRows] = await pool.query(
      "SELECT id_user FROM Reservasi WHERE id_reservasi = ?",
      [req.params.id]
    );

    if (!ownRows.length) {
      return res.status(404).json({ error: "Reservasi tidak ditemukan" });
    }

    // ✅ kalau bukan admin, wajib pemilik
    if (!isAdmin && ownRows[0].id_user !== idUser) {
      return res.status(403).json({ error: "Akses ditolak" });
      // alternatif lebih aman: return 404 biar nggak bocorin data orang
    }

    await callSP("CALL update_reservasi_tanggal_dengan_bayar(?,?,?,?,?)", [
      req.params.id,
      tgl_checkin,
      tgl_checkout,
      metode_bayar ?? null,
      reference_bayar ?? null,
    ]);

    const [rows] = await pool.query(
      "SELECT * FROM Reservasi WHERE id_reservasi = ?",
      [req.params.id]
    );

    res.json({
      message: "Tanggal reservasi berhasil diupdate",
      data: rows[0],
    });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// PUT /api/reservasi/:id/status (ADMIN)
export const updateReservasiStatus = async (req, res) => {
  try {
    const { status: statusBaru } = req.body || {};

    if (!statusBaru) {
      return res
        .status(400)
        .json({ error: 'body { "status": "aktif|selesai|batal" } wajib' });
    }

    await callSP("CALL update_status_reservasi(?, ?)", [
      req.params.id,
      statusBaru,
    ]);

    const [rows] = await pool.query(
      "SELECT * FROM Reservasi WHERE id_reservasi = ?",
      [req.params.id]
    );

    res.json({ message: "Status diupdate", data: rows[0] });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// DELETE /api/reservasi/:id  (batal)
export const cancelReservasi = async (req, res) => {
  try {
    const isAdmin = req.user?.role === "admin";
    const idUser = req.user?.id_user;

    const [ownRows] = await pool.query(
      "SELECT id_user FROM Reservasi WHERE id_reservasi = ?",
      [req.params.id]
    );

    if (!ownRows.length) {
      return res.status(404).json({ error: "Reservasi tidak ditemukan" });
    }

    if (!isAdmin && ownRows[0].id_user !== idUser) {
      return res.status(403).json({ error: "Akses ditolak" });
    }

    await callSP("CALL batal_reservasi(?)", [req.params.id]);

    res.json({ message: "Reservasi dibatalkan" });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};
