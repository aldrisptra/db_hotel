import jwt from "jsonwebtoken";
import pool from "../db.js";

const JWT_SECRET = process.env.JWT_SECRET || "hotelaldri";

export const authenticateToken = async (req, res, next) => {
  const authHeader = req.headers["authorization"];
  const token = authHeader && authHeader.split(" ")[1];

  if (!token) {
    return res.status(401).json({
      error: "Token tidak ditemukan. Silakan login terlebih dahulu.",
    });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);

    // ✅ Normalize transisi id_customer -> id_user
    decoded.id_user = decoded.id_user ?? decoded.id_customer;

    // Simpan token biar bisa dipakai endpoint logout
    req.token = token;
    req.user = decoded;

    // ✅ Jika token punya jti, cek apakah sudah di-revoke
    if (decoded.jti) {
      const [rows] = await pool.query(
        "SELECT 1 FROM RevokedToken WHERE jti = ? LIMIT 1",
        [decoded.jti]
      );

      if (rows.length) {
        return res.status(401).json({
          error: "Token sudah logout. Silakan login kembali.",
        });
      }
    }

    next();
  } catch (err) {
    return res.status(403).json({
      error: "Token tidak valid.",
    });
  }
};

export const requireAdmin = (req, res, next) => {
  const role = req.user?.role;
  if (role !== "admin") {
    return res.status(403).json({
      error: "Akses ditolak. Hanya admin yang diizinkan.",
    });
  }
  next();
};
