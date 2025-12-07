// src/controllers/laporanController.js
import { callSP, mapSQLError } from "../db.js";

// GET /api/laporan, dapatkan laporan reservasi
export const getLaporanReservasi = async (_req, res) => {
  try {
    const rows = await callSP("CALL lihat_laporan_reservasi()");
    res.json({ message: "Laporan reservasi", data: rows });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};
