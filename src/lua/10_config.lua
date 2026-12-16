-- ---------------------------------------------------------------------------
--  CONFIG : tout ce qui se règle sans toucher au reste du script
-- ---------------------------------------------------------------------------
MV.CFG = {
    DEBUG = false,
    GM_MIN_RANK = 2,                 -- rang MJ minimum pour les commandes .mv

    -- Accueil
    -- Nouveaux personnages téléportés au bourg (sauf chevaliers de la mort). Désactivé par défaut :
    -- un niveau 1 ne survit pas hors du bourg, et les gardes de Sombre-Comté attaquent la Horde
    -- tant que l'action « neutraliser » du script de déploiement n'a pas été appliquée.
    FIRST_LOGIN_TELEPORT = false,
    WELCOME_MESSAGE = true,

    -- Ambiance Dark Fantasy
    DARK_ZONES = { [10] = true, [41] = true },  -- 10 = Bois de la Pénombre, 41 = Défilé de Deuillevent
    FORCE_NIGHT = true,              -- heure de nuit envoyée au client dans les zones sombres
    NIGHT_HOUR = 23, NIGHT_MINUTE = 30,
    NIGHT_REFRESH = 300000,          -- ms : renvoi de l'heure de nuit (le client avance l'horloge)
    FORCE_WEATHER = true,
    WEATHER_PERIOD = 120000,         -- ms : changement d'étape du cycle d'orage
    -- type : 0 beau, 1 pluie, 2 neige, 3 tempête de sable, 86 orage (éclairs), 90 pluie noire
    WEATHER_CYCLE = {
        { type = 86, grade = 1.0 },
        { type = 1,  grade = 0.9 },
        { type = 86, grade = 1.0 },
        { type = 90, grade = 0.8 },
        { type = 1,  grade = 0.7 },
    },
    WHISPERS = true,
    WHISPER_PERIOD = 240000,         -- ms
    WHISPER_CHANCE = 30,             -- % par joueur et par passage
    GAZE_PERIOD = 600000,            -- ms : « le Colosse tourne la tête vers le bourg »
    CALM_AFTER_KILL = 3600,          -- s de ciel calme après la mort de Vael'Korr

    -- Reads Records
    READING_PERIOD = 900000,         -- ms : lecture nocturne automatique au Sanctuaire
    READING_RANGE = 30,
    READING_BUFFS = { 20217 },       -- Bénédiction des rois
    RITUAL_COOLDOWN = 60,            -- s entre deux Lectures Interdites
    RITUAL_RANGE = 45,
    RITUAL_BUFFS = { 20217, 976 },   -- Bénédiction des rois, Protection contre l'ombre

    -- Vael'Korr (les sorts « HIGH » servent si le Colosse est niveau 75+, « LOW » sinon)
    COLOSSUS = {
        CHAIN_HIGH = 64213, CHAIN_LOW = 10605,    -- Chaîne d'éclairs
        NOVA_HIGH = 64216, NOVA_LOW = 11581,      -- Nova de foudre / Coup de tonnerre
        ARMS_REDUCTION = 0.2,                     -- dégâts subis tant qu'une phalange vit (20 %)
        ARMS_RANGE = 90,
        MELEE_RANGE = 18,                         -- au-delà, la foudre frappe la cible qui le tient
        ENRAGE = 8599, ENRAGE_PCT = 20,
        STOMP = 20549,                            -- Choc martial (phalanges)
        CLAP_HIGH = 47502, CLAP_LOW = 11581,      -- Coup de tonnerre (phalanges)
        FRAG_BOLT_HIGH = 49238, FRAG_BOLT_LOW = 15208,
        CHAIN_TIMER = 12000, NOVA_TIMER = 30000, NOVA_WARNING = 3500,
        FRAGMENTS = 4,
    },

    -- Voix de proximité (Mumble) : s'active seule quand DIR/config.txt existe (menu « Voix » du déploiement)
    VOIX = {
        DIR = "/home/container/morrowveil_voix",  -- dossier partagé avec le pont morrowveil-voix
        EXPORT_MS = 200,                          -- export des positions
        STATUT_MS = 1000,                         -- lecture de l'état renvoyé par le pont
        CONFIG_MS = 30000,                        -- relecture de config.txt
        PREFIXE = "MVVOIX",                       -- préfixe des messages de l'addon MorrowveilVoix
    },
}

MV.COLOR = { VIOLET = "|cff9f7fff", JAUNE = "|cffffd27f", BLEU = "|cff6fb7ff", ROUGE = "|cffff6060", FIN = "|r" }
