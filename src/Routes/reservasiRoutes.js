// src/routes/reservasiRoutes.js
import { Router } from "express";
import {
  createReservasi,
  getReservasiById,
  updateReservasiTanggal,
  updateReservasiStatus,
  cancelReservasi,
} from "../controllers/reservasiController.js";

import {
  authenticateToken,
  requireAdmin,
} from "../middleware/authMiddleware.js";

const router = Router();

// /api/reservasi  (booking + bayar langsung)
router.post("/", authenticateToken, createReservasi);

// /api/reservasi/:id
router.get("/:id", authenticateToken, getReservasiById);

// /api/reservasi/:id/tanggal
router.put("/:id/tanggal", authenticateToken, updateReservasiTanggal);

// /api/reservasi/:id/status  (ADMIN)
router.put(
  "/:id/status",
  authenticateToken,
  requireAdmin,
  updateReservasiStatus
);

// /api/reservasi/:id  (batal)
router.delete("/:id", authenticateToken, cancelReservasi);

export default router;
