// src/index.js
import express from "express";
import dotenv from "dotenv";

import authRoutes from "./Routes/authRoutes.js";
import kamarRoutes from "./Routes/kamarRoutes.js";
import reservasiRoutes from "./Routes/reservasiRoutes.js";
import laporanRoutes from "./Routes/laporanRoutes.js";

dotenv.config();

const app = express();
app.use(express.json());

// Health
app.get("/", (_req, res) => {
  res.json({ ok: true, service: "Hotel API" });
});

// Mount
app.use("/api/auth", authRoutes);
app.use("/api/kamar", kamarRoutes);
app.use("/api/reservasi", reservasiRoutes);
app.use("/api/laporan", laporanRoutes);

// 404
app.use((_req, res) => res.status(404).json({ error: "Not found" }));

const PORT = Number(process.env.PORT || 3000);
app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});
