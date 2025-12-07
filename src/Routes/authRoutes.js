// src/routes/authRoutes.js
import { Router } from "express";
import {
  register,
  login,
  getCurrentUser,
  logout,
} from "../Controllers/AuthController.js";
import { authenticateToken } from "../middleware/authMiddleware.js";

const router = Router();

router.post("/register", register);
router.post("/login", login);
router.get("/me", authenticateToken, getCurrentUser);
router.post("/logout", authenticateToken, logout);

export default router;
