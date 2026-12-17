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

articlesRouter.delete("/:rawId", async (req, res) => {
  const { rawId } = req.params;
  const id = Number(rawId);
  const { rows } = await db.query("DELETE FROM article WHERE id=$1", [id]);
  res.json(rows[0]);
});

articlesRouter.post("/", async (req, res) => {
  const { title, content } = req.body;
  const { rows } = await db.query(
    `INSERT INTO article (title, content, createdAt) VALUES ($1,$2, NOW());`,
    [title, content],
  );
  res.status(201).json(rows);
});

articlesRouter.put("/:rawId", async (req, res) => {
  const { rawId } = req.params;
  const id = Number(rawId);
  const { title, content } = req.body;
  const { rows } = await db.query(
    `UPDATE article SET title=$1, content=$2 WHERE id=$3`,
    [title, content, id],
  );
  res.json(rows[0]);
});
