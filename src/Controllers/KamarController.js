// src/controllers/kamarController.js
import { callSP, mapSQLError } from "../db.js";

// GET /api/kamar
export const getAllKamar = async (_req, res) => {
  try {
    const rows = await callSP("CALL lihat_semua_kamar()");
    res.json({
      message: "Daftar semua kamar",
      data: rows,
    });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// GET /api/kamar/available?tgl_checkin=YYYY-MM-DD&tgl_checkout=YYYY-MM-DD
export const getKamarAvailability = async (req, res) => {
  try {
    const { tgl_checkin, tgl_checkout } = req.query;
    if (!tgl_checkin || !tgl_checkout) {
      return res
        .status(400)
        .json({ error: "tgl_checkin dan tgl_checkout wajib" });
    }

    const rows = await callSP("CALL lihat_kamar_dengan_ketersediaan(?, ?)", [
      tgl_checkin,
      tgl_checkout,
    ]);

    const clean = rows.map(
      ({ status_kamar, status, ketersediaan, ...rest }) => ({
        ...rest,
        status: ketersediaan,
      })
    );

    res.json({
      message: "Daftar kamar dengan status ketersediaan",
      data: clean,
    });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// POST /api/kamar (ADMIN)
export const tambahKamar = async (req, res) => {
  try {
    const { nomor_kamar, tipe, harga } = req.body || {};

    if (!nomor_kamar || !tipe || harga == null) {
      return res
        .status(400)
        .json({ error: "nomor_kamar, tipe, dan harga wajib diisi" });
    }

    await callSP("CALL tambah_kamar(?, ?, ?)", [
      nomor_kamar,
      tipe,
      Number(harga),
    ]);

    res.status(201).json({
      message: "Kamar berhasil ditambahkan",
      data: { nomor_kamar, tipe, harga: Number(harga) },
    });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// PUT /api/kamar/:id (ADMIN)
export const editKamar = async (req, res) => {
  try {
    const { nomor_kamar, tipe, harga } = req.body || {};

    if (!nomor_kamar || !tipe || harga == null) {
      return res
        .status(400)
        .json({ error: "nomor_kamar, tipe, dan harga wajib diisi" });
    }

    await callSP("CALL edit_kamar(?, ?, ?, ?)", [
      req.params.id,
      nomor_kamar,
      tipe,
      Number(harga),
    ]);

    res.json({
      message: "Kamar berhasil diupdate",
      data: {
        id_kamar: Number(req.params.id),
        nomor_kamar,
        tipe,
        harga: Number(harga),
      },
    });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// DELETE /api/kamar/:id (ADMIN)
export const hapusKamar = async (req, res) => {
  try {
    await callSP("CALL nonaktifkan_kamar(?)", [req.params.id]);

    res.json({
      message: "Kamar dihapus",
      data: { id_kamar: Number(req.params.id) },
    });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};
