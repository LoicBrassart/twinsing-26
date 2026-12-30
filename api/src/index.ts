import express, { json } from "express";
import { config } from "dotenv";
import cors from "cors";
import { articlesRouter } from "./routes/articles.js";
import { songsRouter } from "./routes/songs.js";

config();
const { API_PORT } = process.env;
const PORT = API_PORT;
const app = express();
app.use(cors());
app.use(json());

app.use("/articles", articlesRouter);
app.use("/songs", songsRouter);

app.listen(PORT, () => {
  console.log(`API available on http://localhost:${PORT} !`);
});
