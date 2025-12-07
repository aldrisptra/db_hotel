// src/routes/kamarRoutes.js
import { Router } from "express";
import {
  getAllKamar,
  getKamarAvailability,
  tambahKamar,
  editKamar,
  hapusKamar,
} from "../controllers/kamarController.js";

import {
  authenticateToken,
  requireAdmin,
} from "../middleware/authMiddleware.js";

const router = Router();

// PUBLIC
router.get("/", getAllKamar);

// query parameter, bukan path parameter
router.get("/available", getKamarAvailability);

// ADMIN
router.post("/", authenticateToken, requireAdmin, tambahKamar);
router.put("/:id", authenticateToken, requireAdmin, editKamar);
router.delete("/:id", authenticateToken, requireAdmin, hapusKamar);

export default router;
