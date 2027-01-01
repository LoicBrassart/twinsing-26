--
-- PostgreSQL database dump
--

\restrict CEO7MIkcOoiZiYcljYhFNnJjoBRHg9FtppJOqnUHzq6rPTinwiinKyGQmqRPPF6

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
-- Data for Name: article; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.article (id, title, content, createdat) FROM stdin;
1	Présentation du projet	"Hello World !" (c'est la tradition, on deconne pas avec la tradition)\nBienvenue sur TwinSing, dernier projet en date que je vais essayer de développer avec la stack enseignée aux DWWM, à savoir:\n\n- React/TS\n- Express/TS\n- PostreSQL\n  L'idée du projet est de fournir aux utilisateurs un espace où enregistrer des duos de karaoké en asynchrone.\n  Un utilisateur connecté arrive, choisit une chanson (artiste, titre, année, genre, etc... <- à définir). L'application va immédiatement chercher\n- les lyrics (source ?)\n- une vidéo YT adaptée (api classique)\n- d'éventuels enregistrements sur ce même morceau par d'autres utilisateurs\n  Une fois le choix arrêté, l'utilisateur est redirigé sur une page où il peut voir tous les éléments récupérés ainsi que son propre visage. Au clic sur Play tout se lance et l'enregistrement démarre.\n  Après avoir fini sa performance, l'utilisateur peut choisir s'il l'envoie ou non à TwinSing, qui pourra alors la proposer aux prochains utilisateurs sur ce morceau\n  Des fonctionnalités supplémentaires ont été évoquées telles que le challenge quotidien, ou le fait de pouvoir lancer un défi à un ou des utilisateurs sur un morceau spécifique\n	2026-12-16 14:00:19.150201+01
2	Initialiser le projet global	On a besoin d'un dossier (`mkdir twinsing && cd twinsing`) correctement configuré pour héberger notre projet. A la racine on souhaite avoir:\n\n- la documentation\n- les différents dumps de BdD utilisables\n- le frontoffice\n- le backoffice\n- l'api\n\nIl nous faut aussi penser à:\n\n- Initialiser un repo Git `git init`\n- Ecrire un readme permettant d'onboarder un developpeur exterieur ou à n'importe qui d'installer une instance de TwinSing sur sa machine\n	2026-12-16 14:00:52.028601+01
3	Initialiser BdD	On souhaitait utiliser. Supabase et MySQL étaient en lice mais le support de DB locale et la prévalence en entreprise ont mené à la décision d'utiliser PostgreSQL. L'installation sur Linux se fait sans trop de problèmes:\nsudo apt update\nsudo apt install postgresql postgresql-contrib\nsudo systemctl enable --now postgresql\nUne fois ceci fait, on se connecte au serveur (sudo -u postgres psql) et on crée une database et un utilisateur dédiés (credentials factices _évidemment_ pour raisons de sécurité):\ncreate database twinsing;\ncreate user twinsing with encrypted password 'twinsing';\nALTER DATABASE twinsing OWNER TO twinsing;\n\nOn crée aussi immédiatement une table articles qui nous permettra d'enregistrer les présents articles, pour servir de journal de bord du développement du site.\nCREATE TABLE article(\nid integer not null generated always as identity primary key,\ntitle text not null,\ncontent text not null,\ncreatedAt timestamptz not null\n);\n	2026-12-16 14:01:20.207992+01
4	Initialiser api	L'initialisation du backend a tout intérêt à ne pas être ratée sous peine d'handicaper tout le projet.\n\nOn a choisi de travailler avec Express, pour son ubiquité dans l'industrie et son approche minimaliste qui nous permettra d'aborder individuellement chaque fonctionnalité qu'on lui ajoutera.\n\nUne fois le dossier `api` créé et entré, on peut:\n\n- initialiser le projet npm: `npm init -y`\n- installer & initialiser TS: `npm i -D typescript tsx @types/node && npx tsc --init`\n- créer notre premier fichier de code: `mkdir src/ && touch src/index.ts`\n- installer: `npm i express && npm i -D @types/express`\n\nUn contenu minimaliste pour notre point d'entrée serait:\nimport express from "express";\nconst app = express();\napp.get("/", (req, res) => {\nres.send("Hello world!");\n});\napp.listen(3000, () => {\nconsole.log(`API available on http://localhost:3000 !`);\n});\n	2026-12-16 14:02:42.654164+01
5	Initialiser frontoffice	Ah, le frontend... Je suis Joie à l'idée de devoir travailler ça. Surtout l'apparence. /s. Bref.\nOn va travailler avec React (en Typescript toujours), en utilisant le framework Vite (très présent parmi les entreprises qui n'utilisent pas Next, facile à configurer et complet). Concernant le choix de la techno utilisée pour le styling, on utilisera des modules CSS classiques et _peut-être_ ShadCN pour une partie des composants.\nOn va commencer avec une architecture simple et voir si/quand le besoin se fera sentir d'adopter quelque chose de plus structurant (Atomic Design ou, plus difficile, Feature Sliced Design).\nA l'installation c'est relativement aisé: `npm create vite@latest frontoffice` crée toute la structure dont on va avoir besoin. On utilise ici les options:\n\n- framework: React (NB: oui, même si React est une librairie...)\n- langage: Typescript\n- linter: ESLint\n- devTools: oui (je ne les ai pas encore étudiés ceci dit)\n\nUne fois ceci fait, on peut supprimer tous les fichiers CSS de base, ainsi que le contenu de App qu'on viendra remplacer ultérieurement\n	2026-12-16 14:03:10.273826+01
6	Mettre en place des backups de bdd	Tous ces articles sont entrés en bdd via SQLectron.\ninsert into article\n(title, content, createdAt)\nvalues\n('Mon Titre', $$Blabla$$,now());\n\nLes points auxquels je dois personnellement continuer de prêter attention:\n\n- En SQL: un champ texte est délimité par des apostrophes, _pas_ des guillemets ou backticks\n- PostgreSQL fournit une syntaxe alternative permettant d'enregistrer des chaines contenant des apostrophes, guillemets et backticks: on délimite la chaine avec $$texte$$\n  - Si la chaine contient elle-même des "$$" (comme cet article), on peut modifier le délimiteur en insérant du texte entre les $. Exemple: `$lulz$Blablabla$lulz$`\n\nConcernant les dumps (copies de la base de donnée)\n\n- ils sont créés avec la commande `pg_dump`\n- j'en prévois deux distincts:\n  - un ne contenant que la structure de la base, utilisé pour initialiser une instance vide et partagé sur le repo du projet\n  - un contenant structure et données, qui ne sera pas versionné et conservé localement\n- ils seront stockés dans le dossier `db/`\n- les commandes de base:\n  - créer un dump de structure: `pg_dump --schema-only --clean --if-exists --no-owner --no-privileges -f db/schema.sql "$DATABASE_URL"`\n  - créer un dump de structure+données: `pg_dump --clean --if-exists --no-owner --no-privileges -f db/dumps/full.sql "$DATABASE_URL"`\n  - en restaurer un: `psql "$DATABASE_URL" -v ON_ERROR_STOP=1 --single-transaction -f db/dumps/full.sql`\n\nC'est bien mignon mais je ne retiendrai pas ces commandes (en plus elles sont longues à taper, et une typo peut ici couter cher...). On va donc créer un `makefile` qui nous permettra de stocker des commandes réutilisables à l'échelle de notre projet\n\n- on crée les dossiers `database/dumps/`\n- on crée un .env dédié à l'administration des dumps. Il contiendra les infos de connexion utiles au compte qui génère/load les dumps (pas nécessairement le même compte que l'user côté `api/`)\n- on crée immédiatement un fichier `.gitignore` qui versionnera notre dump de structure mais _pas_ les dumps de données\n\n```\n.env\ndb/dumps/\n```\n\n- on crée un fichier `makefile` qui va contenir nos commandes usuelles, ainsi que le .env qui contiendra la chaine de connexion à la base.\n\n```makefile\ninclude .env\n\nDUMP_DIR := database/dumps\nDATE := $(shell date +%Y-%m-%d_%H%M%S)\nOPTS := --clean --if-exists --no-owner --no-privileges\n\n.PHONY: db-schema db-dump db-restore\n\ndb-schema:\n\t@mkdir -p database\n\t@pg_dump --schema-only $(OPTS) -f database/schema.sql "$(DB_URL)"\n\ndb-dump:\n\t@mkdir -p $(DUMP_DIR)\n\t@pg_dump $(OPTS) -f $(DUMP_DIR)/$(DATE).sql "$(DB_URL)"\n\ndb-restore:\n\t@test -n "$(file)" || { echo "Usage: make db-restore file=chemin/du/dump.sql"; exit 1; }\n\t@psql "$(DB_URL)" -v ON_ERROR_STOP=1 --single-transaction -f "$(file)"\n```\n\nA l'usage, on tapera par exemple la commande `make db-schema` pour mettre à jour le dump versionné (à faire à chaque fois qu'on altère le MPD donc)\n	2026-12-16 14:03:51.051677+01
7	Pages /blog et /blog/:id	On a maintenant une base de projet saine, et on peut s'intéresser au contenu de notre site. Les premières fonctionnalités tournent autour du présent blog, entité à part du projet TwinSing lui-même.\n\nCommençons par le backend:\nAfin de ne pas avoir un fichier index.ts contenant l'application backend entière, on va séparer notre code dans plusieurs dossiers:\n\n- `lib/` contiendra le code utilitaire (Ex: initialisation du pool de connexion PSQL)\n- `routes/` contiendra... les routes. Ca nous permettra d'avoir des fichiers courts et spécialisés par entité métier.\n\nOn crée des routes de lecture pour l'entité Article, les routes seront donc "GET /articles" et "GET /articles/:rawId" dans e fichier `routes/articles.ts`. Chacune exécute la requête SQL adaptée et renvoie le résultat au client de l'api.\n\nQuelques points d'attention:\n\n- A ce stade on ne gère pas encore les erreurs (404, ...) ni l'authentification/autorisation\n- Par contre on gère immédiatement les attaques par _injection SQL_: à chaque fois qu'une donnée fournie par le client doit être intégrée à la requête à jouer, on échappe ladite donnée via les paramètres de la fonction `query(requete, parametres)`\n- le reste du BREAD des articles viendra plus tard, lorsqu'on s'attaquera au backoffice\n\nCôté frontoffice, quoi de beau à faire:\n\n- installer react-router et l'initialiser\n  - BrowserRouter dans main.tsx\n  - Routes dans App.tsx\n  - Création des composants de chaque Route dans un nouveau dossier `pages/`\n- HomePage (future BlogPage) et ArticlePage suivent un même schéma:\n  - useEffect pour appeler notre api\n  - useState pour stocker les données d'hydratation\n  - gestion d'un render temporaire\n  - render classique sur le contenu	2026-12-16 16:12:28.987671+01
8	Wireframes	Les maquettes (low-fidelity) ont été produites sous Excalidraw pour sa facilité d'utilisation et son esthétique inmanquablement "Quick & Dirty": personne ne peut se méprendre sur le fait que ces maquetets sont des documents de réflexion et non des engagements esthétiques.\n\nOn est partis sur du mobile-first (au moment où j'écris ces lignes on est même sur du mobile-_only_). Les trois pages qui ont été travaillées sont:\n\n- la landing page: présentation de TwinSing, CTA vers l'inscription\n- la page de choix du mode/chant: recherche simple, défi du jour (le même opur tous les utilisateurs), challenges personnalisés\n- la page de chant elle-même, coeur de l'application	2026-12-16 23:45:39.582924+01
9	Charte graphique, Maquettes, Theming & Accessibilité	Concernant la charte graphique, je suis passé par un outil d'IA générative, étant peu confiant dans mes compétences de designer. Je lui ai d'abord demandé de me fournir un moodboard à partir de la description du projet et des fonctionnalités principales. Une fois ce moodboard et la charte graphique associée validés, j'ai demandé la création de maquettes utilisant cette dernière. Les couleurs sont volontaireemnt très vives et l'ambiance faite pour se rapprocher d'enseignes de karaoké existantes.\n\nQuant à la mise en place des outils, je compte travailler avant tout avec des modules CSS. L'application de la charte graphique est une exception néanmoins puisque les modules s'appliquant par nature à un seul composant (on perd le côté "_Cascading_ Style Sheets"). Elle sera appliquée via des fichiers CSS classiques, et seuls les composants React auront leur module CSS attitré.\n\nreset.css: supprime la plupart des styles navigateur, et ajoute quelques comportements très souvent usités (exemple: les images ont maintenant un display block par défaut)\n\nfonts.css: contient exclusivement les liens vers les fonts enregistrées dans `public/assets/fonts/`\n\npalette.css: contient des variables CSS décrivant les "valeurs possibles". Ces variables _ne_ devront _pas_ être utilisées dans les modules (cf ci-dessous)\n\nthemes.css: contient les variables de "rôle" qui sertont utilisées dans les modules: color-primary, color-background, ... Ceci afin de permettre un changement de thème plus simple (on utilise une autre valeur de la palette dans le thème -> tout le site d'adapte immédiatement)\n\nglobal.css: son rôle est de centraliser les fichiers précédents, et potentiellement de déclarer quelques règles omniprésentes sur le site (ex: les fonts à utiliser)\n\nA noter: dans themes.css on utilise des déclarations optionnelles pour écraser les choix esthétiques de l'équipe derrière TwinSing par des préférences utilisateur: mode dark vslight, mode dyslexique (essentiel pour lire les paroles des chansons), tailles de police et espacements génériques.\nAinsi, si un utilisateur a des besoins spécifiques (accessibilité) on lui permet de changer l'apparence du site pour lui correspondre. Il y aura par contre probablement un vrai travail de fond pour s'assurer à chaque mise à jour de l'application que le site reste agréable à utiliser quelle que soit la combinaison de thèmes choisie.	2026-12-17 00:04:34.63988+01
12	## 008 - Rechercher une chanson	### Presentation\n\nEn tant qu'utilisateur, je souhaite renseigner un formulaire afin d'indiquer le nom et l'artiste de la chanson que je souhaite interpreter.\n\nLa page de recherche n'a pas besoin des données _elle même_: elle les a recoltées pour la prochaine page (/sing). On pourrait va les stocker dans un store global géré par Zustand\n\n### Etapes\n\n- Les appels d'api ont été déplacés dans le backend (src/lib/api.ts)\n- Une nouvelle route GET /songs/search fait une recherche locale\n  - Si on a un resultat, on le renvoie immédiatement\n  - Sinon\n    - on appelle simultanément les api de YTube (clips) et de lrclib (lyrics)\n    - on enregistre les resultats en bdd\n    - on renvoie au front les données toutes fraiches\n- Du point de vue du frontend, un seul appel d'api a permis de recuperer toutes les données nécessaires\n- Dans src/lib/globalStore, on initialise un Zustand avec une unique (pour le moment) slice: SongSlice\n- La page de recherche peut écrire dans ce store\n- la page de chant pourra à terme lire ce store	2027-01-01 23:45:26.196262+01
\.


--
-- Data for Name: song; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.song (id, artist, title, album, year, duration, language, lyrics, synced_lyrics, clip) FROM stdin;
4	indochine	le grand secret	\N	\N	\N	\N	\N	[00:37.90] Laisse-moi être comme toi\n[00:41.52] Laisse-moi être toi\n[00:46.03] Laisse-moi être ton sang\n[00:50.48] Laisse-moi un peu de temps\n[00:54.07] Je rougirai quand je te verrai\n[00:58.35] Et quand je te parlerai\n[01:02.69] Mais quand les lumières seront éteintes\n[01:06.84] Je te dirigerai sans crainte\n[01:12.37] Laisse-moi faire comme un garçon\n[01:15.96] Laisse-moi cette illusion\n[01:20.55] Laisse-moi être ton roi\n[01:24.83] Laisse-moi le faire comme toi\n[01:28.45] Je te montrerai\n[01:30.44] Comment on fait\n[01:32.60] Et puis je te remplacerai\n[01:36.66] Je ferai comme une fille qui se défend\n[01:41.57] Une fille qui perd son sang\n[01:45.71] Laisse-moi être comme toi\n[01:50.68] Laisse-moi plusieurs fois\n[01:54.55] Laisse-moi être tes yeux\n[01:58.61] Laisse-moi faire l'amoureux\n[02:19.63] Mais si un jour\n[02:22.01] Tu devais t'en aller\n[02:28.57] Est-ce que tu pourrais bien m'emporter\n[02:37.00] Mais si un jour tu pouvais\n[02:40.79] Tout quitter\n[02:45.49] Est-ce que tu pourrais garder notre secret\n[03:11.62] Laisse-moi être ta croix\n[03:16.13] Laisse-moi essayer\n[03:20.48] Laisse-moi être juste toi\n[03:24.95] Laisse-moi être comme toi\n[03:28.54] Je te laisserai trouver la voie\n[03:32.70] Et puis je penserai comme toi\n[03:36.99] Comme une fille qui voudra prendre son temps\n[03:41.52] Comme si c'était la dernière fois\n[03:45.28] Si tu devais un soir\n[03:49.65] Est-ce que tu m'emmènerais?\n[03:54.12] Mais t'envoler sans moi\n[03:58.61] Est-ce que tu m'emmèneras?\n[04:20.03] Mais si un jour\n[04:22.09] On pouvait s'en aller\n[04:28.57] On pourrait bien enfin s'emmener\n[04:36.75] Mais si un jour on pouvait\n[04:41.04] Se quitter\n[04:45.51] On pourrait bien enfin\n[04:49.15] Se retrouver\n[04:54.61] 	stIuNObz56I
5	indochine	mao boy	\N	\N	\N	\N	\N	[00:44.05] Tiens je crois\n[00:47.71] Que c'est à moi aujourd'hui\n[00:50.67] De te montrer tout ça\n[00:55.01] Comment faire pour vivre ici\n[00:57.76] Mais personne je crois\n[01:02.28] Ne m'a vraiment bien appris\n[01:06.09] Laisse-moi te dire, boy\n[01:10.07] C'est difficile\n[01:13.71] La vie est sale, boy\n[01:17.23] Sous ses étoiles\n[01:35.71] Mais crois-moi\n[01:38.71] Comme toi aussi parfois j'ai peur\n[01:42.38] De la nuit dehors\n[01:46.60] De tout ce que tu vas découvrir\n[01:49.75] Ici, la vie, la mort\n[01:53.95] Crois-moi je n'en suis pas très fier\n[01:58.15] Laisse-moi te dire, boy\n[02:01.65] Te voir dormir\n[02:05.28] C'est un peu mourir, boy\n[02:08.92] Ainsi soit-il\n[02:13.13] On s'en ira\n[02:14.63] On nous oubliera\n[02:16.69] Ainsi soit-il\n[02:20.83] Et tu seras\n[02:22.30] La suite de ma vie\n[02:24.12] Ainsi soit-il\n[02:27.93] On partira\n[02:29.78] Au milieu de rien\n[02:31.57] Ainsi soit-il\n[02:49.55] Mais tu vois\n[02:52.99] Un jour tu comprendras\n[02:56.13] Des dieux ici ou là\n[03:00.17] Que tout ça n'existe pas\n[03:04.66] On s'en ira\n[03:06.45] On nous oubliera\n[03:08.33] Ainsi soit-il\n[03:12.35] Et tu seras\n[03:14.04] La suite de ma vie\n[03:15.80] Ainsi soit-il\n[03:19.56] On partira\n[03:21.57] Au milieu de rien\n[03:23.31] Ainsi soit-il\n[03:43.68] Boy\n[03:48.66] Et tu vois (boy)\n[03:52.41] C'était juste pour te dire\n[03:55.13] J'aimerais bien que tu me crois (boy)\n[03:59.61] Qu'aussi loin que tu verras\n[04:02.77] Un chemin vers moi (boy)\n[04:07.29] Tu nous retrouveras\n[04:24.30] Tu es ma vie\n[04:26.39] La suite de ma vie\n[04:28.02] Ainsi soit-il\n[04:31.63] Tu m'a appris\n[04:33.78] À sauver ma vie\n[04:35.35] Ainsi soit-il\n[04:39.04] Et on partira\n[04:40.90] Fabriquer nos vies\n[04:42.60] Ainsi soit-il\n[05:12.42] Boy\n[05:19.79] Boy\n[05:27.05] Boy\n[05:32.42] 	v_9VRRfgzL4
6	indochine	mao girl	\N	\N	\N	\N	\N	\N	v_9VRRfgzL4
7	indochine	canari bay	\N	\N	\N	\N	\N	\N	z3K-pBlZFWc
8	indochine	canari	\N	\N	\N	\N	\N	\N	hKr3U5CFPdQ
9	indochine	canari be	\N	\N	\N	\N	\N	\N	z3K-pBlZFWc
10	indochine	Canary Bay	\N	\N	\N	\N	\N	[00:42.38] Passé le cap de l'ouragan\n[00:45.64] L'endroit perdu isolé au bout des mers\n[00:49.08] Il y a des vaisseaux fantômes dans l'océan\n[00:52.12] Pour protéger toute la vie de toute la terre\n[00:55.55] Eh! Eh! C'est une baie qui est très loin, très loin d'ici\n[01:02.26] Eh! Eh! Une baie en secret ou personne ne peut aller\n[01:09.31] C'est à Canary Bay, ouh! ouh\n[01:12.55] Des filles qui vivaient en secret\n[01:15.65] C'est à Canary Bay, ouh! ouh\n[01:19.23] Des filles habitaient par milliers, armées\n[01:26.81] \n[01:33.38] Et rien qu'entre elles et sans garçon\n[01:36.24] Sur des rochers, des forêts elles habitaient\n[01:39.69] Toutes les journées dépensées en jeux fripons\n[01:42.72] Et rien de plus qui pouvait les déranger\n[01:46.34] Eh! Eh! Une pyramide sur des remparts les protégeait\n[01:53.08] Eh! Eh! Et puis derrière, elles se faisaient des choses bizarres\n[01:59.85] C'est à Canary Bay, ouh! Ouh!\n[02:03.13] Des filles qui s'aimaient par milliers\n[02:06.53] C'est à Canary Bay, ouh! Ouh!\n[02:09.88] Des filles qui s'aimaient et s'embrassaient, armées\n[02:12.25] Et dans la nuit et sous la lune\n[02:16.56] \n[02:18.75] Elles s'embrassaient, s'amusaient quand elles voulaient\n[02:21.37] Et elles se baignaient en short dans les écumes\n[02:26.35] \n[03:43.62] Et elles dansaient, s'amusaient comme elles voulaient\n[03:46.31] Eh! Eh! C'est dans cette baie, personne ne pouvait accéder\n[03:49.61] Eh! Eh! Une baie en secret ou personne ne peut aller\n[03:52.84] C'est à Canary Bay, ouh! ouh\n[03:58.36] Des filles qui vivaient en secret\n[04:01.42] C'est à Canary Bay, ouh! ouh\n[04:06.09] \n[04:09.82] Des filles habitaient par milliers, armées\n[04:11.03] C'est à Canary Bay, ouh! ouh\n[04:14.11] Des filles qui s'aimaient et s'embrassaient\n[04:17.28] C'est à Canary Bay, ouh! ouh\n[04:21.98] \n[04:40.43] Des filles qui vivaient en secret\n[04:43.14] C'est à Canary Bay, ouh! ouh\n[04:46.64] Des filles habitaient par milliers, armées\n[04:49.79] C'est à Canary Bay, ouh! ouh\n[04:52.39] 	z3K-pBlZFWc
11	gary jules	mad world	\N	\N	\N	\N	\N	[00:11.97] All around me are familiar faces\n[00:16.86] Worn-out places, worn-out faces\n[00:22.83] Bright and early for their daily races\n[00:27.74] Going nowhere, going nowhere\n[00:34.41] Their tears are filling up their glasses\n[00:39.09] No expression, no expression\n[00:44.94] Hide my head, I wanna drown my sorrow\n[00:49.99] No tomorrow, no tomorrow\n[00:55.94] And I find it kinda funny, I find it kinda sad\n[01:02.08] The dreams in which I'm dying are the best I've ever had\n[01:07.72] I find it hard to tell you, I find it hard to take\n[01:13.06] When people run in circles, it's a very, very\n[01:18.75] Mad world\n[01:24.57] Mad world\n[01:29.53] Children waiting for the day they feel good\n[01:33.96] Happy birthday, happy birthday\n[01:40.43] And I feel the way that every child should\n[01:45.13] Sit and listen, sit and listen\n[01:51.45] Went to school and I was very nervous\n[01:55.90] No one knew me, no one knew me\n[02:02.31] Hello, teacher, tell me, what's my lesson?\n[02:07.22] Look right through me, look right through me\n[02:13.32] And I find it kinda funny, I find it kinda sad\n[02:19.33] The dreams in which I'm dying are the best I've ever had\n[02:25.30] I find it hard to tell you, I find it hard to take\n[02:30.88] When people run in circles, it's a very, very\n[02:36.37] Mad world\n[02:41.66] Mad world\n[02:47.10] Enlarge your world\n[02:52.64] Mad world\n[02:56.64] 	Rn15UHVOHyw
\.


--
-- Name: article_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.article_id_seq', 12, true);


--
-- Name: song_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.song_id_seq', 11, true);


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

\unrestrict CEO7MIkcOoiZiYcljYhFNnJjoBRHg9FtppJOqnUHzq6rPTinwiinKyGQmqRPPF6

