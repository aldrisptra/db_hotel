// src/controllers/AuthController.js
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import crypto from "crypto";
import pool, { callSP, mapSQLError } from "../db.js";

const JWT_SECRET = process.env.JWT_SECRET || "hotelaldri";
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || "7d";

// POST /api/auth/register
export const register = async (req, res) => {
  try {
    const { nama, email, password } = req.body || {};

    if (!nama || !email || !password) {
      return res.status(400).json({
        error: "nama, email, dan password wajib diisi",
      });
    }

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      return res.status(400).json({ error: "Format email tidak valid" });
    }

    if (password.length < 6) {
      return res.status(400).json({ error: "Password minimal 6 karakter" });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    // SP kamu return: LAST_INSERT_ID() AS id_customer (alias)
    const result = await callSP("CALL register_customer(?, ?, ?)", [
      nama,
      email,
      hashedPassword,
    ]);

    const id_user = result[0]?.id_customer; // alias -> id_user

    const jti = crypto.randomUUID();

    const payload = {
      id_user,
      id_customer: id_user, // alias biar aman
      email,
      nama,
      role: "customer",
      is_admin: false,
      jti,
    };

    const token = jwt.sign(payload, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

    res.status(201).json({
      message: "Registrasi berhasil",
      data: {
        id_user,
        nama,
        email,
        role: "customer",
        token,
      },
    });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// POST /api/auth/login
export const login = async (req, res) => {
  try {
    const { email, password } = req.body || {};

    if (!email || !password) {
      return res.status(400).json({
        error: "email dan password wajib diisi",
      });
    }

    const users = await callSP("CALL get_customer_by_email(?)", [email]);

    if (!users || users.length === 0) {
      return res.status(401).json({ error: "Email atau password salah" });
    }

    const user = users[0];

    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      return res.status(401).json({ error: "Email atau password salah" });
    }

    const id_user = user.id_customer; // alias dari SP

    const jti = crypto.randomUUID();

    const payload = {
      id_user,
      id_customer: id_user, // alias
      email: user.email,
      nama: user.nama,
      role: user.role,
      is_admin: user.role === "admin",
      jti,
    };

    const token = jwt.sign(payload, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

    res.json({
      message: "Login berhasil",
      data: {
        id_user,
        nama: user.nama,
        email: user.email,
        role: user.role,
        token,
      },
    });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};

// POST /api/auth/logout
export const logout = async (req, res) => {
  try {
    const decoded = req.user;
    const id_user = decoded.id_user ?? decoded.id_customer;

    if (!decoded.jti) {
      // Token lama tanpa jti - fallback: tetap anggap logout sukses
      return res.json({ message: "Logout berhasil" });
    }

    const expiresAt = new Date(decoded.exp * 1000);

    await pool.query(
      "INSERT INTO RevokedToken (jti, id_user, expires_at) VALUES (?, ?, ?)",
      [decoded.jti, id_user, expiresAt]
    );

    res.json({ message: "Logout berhasil" });
  } catch (err) {
    if (err?.code === "ER_DUP_ENTRY") {
      return res.json({ message: "Logout berhasil" });
    }
    res.status(400).json({ error: err.sqlMessage || "Bad request" });
  }
};

// GET /api/auth/me
export const getCurrentUser = async (req, res) => {
  try {
    const id_user = req.user.id_user ?? req.user.id_customer;

    const [rows] = await pool.query(
      "SELECT id_user, nama, email, role FROM `User` WHERE id_user = ?",
      [id_user]
    );

    if (!rows || rows.length === 0) {
      return res.status(404).json({ error: "User tidak ditemukan" });
    }

    res.json({ data: rows[0] });
  } catch (err) {
    const { status, error } = mapSQLError(err);
    res.status(status).json({ error });
  }
};
