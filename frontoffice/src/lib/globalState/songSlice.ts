import type { StateCreator } from "zustand";
import type { AppState } from "./index";

export type Song = {
  id: number;
  title: string;
  artist: string;
  synced_lyrics: string | null;
  clip: string | null;
};

export type SongSlice = {
  song: Song | null;
  setSong: (song: Song) => void;
  clearSong: () => void;
};

export const createSongSlice: StateCreator<
  AppState,
  [["zustand/devtools", never], ["zustand/persist", unknown]],
  [],
  SongSlice
> = (set) => ({
  song: null,
  setSong: (song) => set({ song }, undefined, "song/setSong"),
  clearSong: () => set({ song: null }, undefined, "song/clearSong"),
});
