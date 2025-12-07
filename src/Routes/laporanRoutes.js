import { Router } from "express";
import { getLaporanReservasi } from "../Controllers/LaporanController.js";
import {
  authenticateToken,
  requireAdmin,
} from "../middleware/authMiddleware.js";

const router = Router();

router.get("/", authenticateToken, requireAdmin, getLaporanReservasi);

export default router;
