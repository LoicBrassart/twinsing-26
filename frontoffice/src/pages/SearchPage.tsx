import { type SubmitEvent } from "react";
import { Link } from "react-router";
import { useAppStore } from "../lib/globalState";
import type { Song } from "../lib/globalState/songSlice";

export default function SearchPage() {
  const setSong = useAppStore((state) => state.setSong);
  // const { song } = useAppStore(); // ❌: même si on n'utilise que song, le compo rerender à chaque changement d'une valeur dans le store
  const song = useAppStore((state) => state.song);
  const hSearch = async (evt: SubmitEvent) => {
    evt.preventDefault();
    const formData = new FormData(evt.target);
    const data = Object.fromEntries(formData);

    const rawData = await fetch(
      `http://localhost:5193/songs/search?title=${data.song}&artist=${data.artist}`,
    );
    const cleanData = (await rawData.json()) as Song;
    setSong(cleanData);
  };

  return (
    <>
      <h1>Search</h1>
      <form onSubmit={hSearch}>
        <label>
          Artiste
          <input type="text" name="artist" />
        </label>
        <label>
          Chanson
          <input type="text" name="song" />
        </label>
        <input type="submit" value="Search" />
      </form>
      {song && (
        <>
          <ul>
            <li>Lyrics: {song.synced_lyrics ? "✅" : "❌"}</li>
            <li>Clip: {song.clip ? "✅" : "❌"}</li>
          </ul>
          <Link to="/sing">Chanter !</Link>
        </>
      )}
      <p>{song?.artist}</p>
      <p>{song?.title}</p>
      <p>{song?.clip}</p>
      <p>{song?.synced_lyrics}</p>
    </>
  );
}
