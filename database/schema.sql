--
-- PostgreSQL database dump
--

\restrict ZboP659YL7jcOAxU4OfFJDzQr4heASbQKpd6zw0Jr87DJKeBXvi3WEvKSDfa3hK

-- Dumped from database version 18.7 (Ubuntu 18.7-0ubuntu0.26.04.1)
-- Dumped by pg_dump version 18.7 (Ubuntu 18.7-0ubuntu0.26.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP INDEX IF EXISTS public.song_artist_title_unique;
ALTER TABLE IF EXISTS ONLY public.song DROP CONSTRAINT IF EXISTS song_pkey;
ALTER TABLE IF EXISTS ONLY public.article DROP CONSTRAINT IF EXISTS article_pkey;
DROP TABLE IF EXISTS public.song;
DROP TABLE IF EXISTS public.article;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: article; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.article (
    id integer NOT NULL,
    title text NOT NULL,
    content text NOT NULL,
    createdat timestamp with time zone NOT NULL
);


--
-- Name: article_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.article ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.article_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: song; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.song (
    id integer NOT NULL,
    artist text NOT NULL,
    title text NOT NULL,
    album text,
    year integer,
    duration integer,
    language text,
    lyrics text,
    synced_lyrics text,
    clip text,
    CONSTRAINT song_duration_check CHECK ((duration > 0))
);


--
-- Name: song_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.song ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.song_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: article article_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article
    ADD CONSTRAINT article_pkey PRIMARY KEY (id);


--
-- Name: song song_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.song
    ADD CONSTRAINT song_pkey PRIMARY KEY (id);


--
-- Name: song_artist_title_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX song_artist_title_unique ON public.song USING btree (lower(artist), lower(title));


--
-- PostgreSQL database dump complete
--

\unrestrict ZboP659YL7jcOAxU4OfFJDzQr4heASbQKpd6zw0Jr87DJKeBXvi3WEvKSDfa3hK

