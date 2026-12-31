import { create } from "zustand";
import { devtools, persist } from "zustand/middleware";
import { createSongSlice, type SongSlice } from "./songSlice";

export type AppState = SongSlice;

export const useAppStore = create<AppState>()(
  devtools(
    persist(
      (...args) => ({
        ...createSongSlice(...args),
      }),
      {
        name: "twinsing-storage",
        partialize: (state) => ({ song: state.song }),
      },
    ),
    { name: "Twinsing", enabled: import.meta.env.DEV },
  ),
);
