import { Router } from "express";
import { db } from "../lib/database.js";
import { getClip, getLyrics } from "../lib/api.js";

export const songsRouter = Router();

songsRouter.get("/search", async (req, res) => {
  const { artist, title } = req.query;
  if (
    typeof artist !== "string" ||
    typeof title !== "string" ||
    !artist ||
    !title
  ) {
    return res.status(400).json({ error: "artist et title sont requis" });
  }
  const { rows } = await db.query(
    "SELECT id, title, artist, synced_lyrics, clip FROM song WHERE lower(title)=lower($1) AND lower(artist)=lower($2)",
    [title, artist],
  );
  if (rows.length) return res.json(rows[0]);

  // Recherche n'a pas abouti, artillerie lourde
  const [clip, lyrics] = await Promise.all([
    getClip(artist, title),
    getLyrics(artist, title),
  ]);

  const { rows: created } = await db.query(
    `INSERT INTO song (title, artist, synced_lyrics, clip)
   VALUES ($1, $2, $3, $4)
   RETURNING id, title, artist, synced_lyrics, clip`,
    [title, artist, lyrics?.syncedLyrics ?? null, clip],
  );
  return res.status(201).json(created[0]);
});
