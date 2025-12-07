// src/db.js
import pool from "../config/db.js";

// CALL stored procedure
export const callSP = async (sql, params = []) => {
  const [rows] = await pool.query(sql, params);
  // hasil CALL biasanya nested array: [ [rows], extra ]
  if (Array.isArray(rows) && Array.isArray(rows[0])) return rows[0];
  return rows;
};

// Dapat connection tunggal (untuk beberapa query berurutan)
export const withConn = async (fn) => {
  const conn = await pool.getConnection();
  try {
    return await fn(conn);
  } finally {
    conn.release();
  }
};

export const mapSQLError = (err) => {
  const msgRaw = err?.sqlMessage || err?.message || "";
  const msg = msgRaw.toLowerCase();

  if (!err?.code) {
    return { status: 500, error: msgRaw || "Internal server error" };
  }

  if (err.code === "ER_SIGNAL_EXCEPTION") {
    // konflik jadwal biasanya 409
    if (
      msg.includes("tabrakan") ||
      msg.includes("sudah dipesan") ||
      msg.includes("tidak tersedia")
    ) {
      return { status: 409, error: err.sqlMessage };
    }
    return { status: 400, error: err.sqlMessage };
  }

  if (err.code === "ER_DUP_ENTRY") {
    return { status: 409, error: "Duplicate entry" };
  }

  if (err.code === "ER_NO_REFERENCED_ROW_2") {
    return { status: 400, error: "Foreign key tidak valid" };
  }

  return { status: 400, error: err.sqlMessage || msgRaw || "Bad request" };
};

// Helper buat reservasi + pembayaran
export const createReservasiAndReturn = async ({
  id_user,
  id_kamar,
  tgl_checkin,
  tgl_checkout,
  metode_bayar,
  reference_bayar = null,
}) => {
  return withConn(async (conn) => {
    await conn.query("CALL buat_reservasi_dengan_pembayaran(?,?,?,?,?,?)", [
      id_user,
      id_kamar,
      tgl_checkin,
      tgl_checkout,
      metode_bayar,
      reference_bayar,
    ]);

    const [idRow] = await conn.query("SELECT LAST_INSERT_ID() AS id");
    const id = idRow[0]?.id;
    const [rows] = await conn.query(
      "SELECT * FROM Reservasi WHERE id_reservasi = ?",
      [id]
    );
    return rows[0];
  });
};

export default pool;
