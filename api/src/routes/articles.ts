import { Router } from "express";
import { db } from "../lib/database.js";

export const articlesRouter = Router();

articlesRouter.get("/", async (req, res) => {
  const { rows } = await db.query("SELECT id, title, createdAt FROM article;");
  res.json(rows);
});

articlesRouter.get("/:rawId", async (req, res) => {
  const { rawId } = req.params;
  const id = Number(rawId);
  const { rows } = await db.query(
    "SELECT id, title, createdAt, content FROM article WHERE id=$1;",
    [id],
  );
  res.json(rows[0]);
});
