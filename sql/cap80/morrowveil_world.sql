-- =============================================================================
--  Morrowveil 1.0.0 : « Full Dark Fantasy » pour AzerothCore 3.3.5a (acore_world)
--  Niveau maximum : 80. Fichier GÉNÉRÉ par build/build.py : ne pas modifier à la main.
--  IDs réservés : 900000-909999. Ré-exécutable : tout est supprimé puis recréé.
--  Les modèles, apparences et positions sont résolus dans TA base au moment de
--  l'installation ; le rapport final liste ce qui a dû utiliser une valeur de secours.
-- =============================================================================
SET NAMES utf8mb4;
CREATE TABLE IF NOT EXISTS `morrowveil_meta` (`k` VARCHAR(32) NOT NULL PRIMARY KEY, `v` VARCHAR(255) NOT NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
DROP TEMPORARY TABLE IF EXISTS mv_report;
CREATE TEMPORARY TABLE mv_report (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY, `kind` VARCHAR(16), `ref` VARCHAR(120), `detail` VARCHAR(255)) DEFAULT CHARSET=utf8mb4;
START TRANSACTION;

-- ----- Nettoyage (ré-installation propre) -----
DELETE FROM `creature` WHERE `id1` BETWEEN 900000 AND 909999;
DELETE FROM `creature_template` WHERE `entry` BETWEEN 900000 AND 909999;
DELETE FROM `creature_template_model` WHERE `CreatureID` BETWEEN 900000 AND 909999;
DELETE FROM `creature_template_addon` WHERE `entry` BETWEEN 900000 AND 909999;
DELETE FROM `creature_template_movement` WHERE `CreatureId` BETWEEN 900000 AND 909999;
DELETE FROM `creature_equip_template` WHERE `CreatureID` BETWEEN 900000 AND 909999;
DELETE FROM `creature_loot_template` WHERE `Entry` BETWEEN 900000 AND 909999;
DELETE FROM `creature_queststarter` WHERE `quest` BETWEEN 900000 AND 909999;
DELETE FROM `creature_questender` WHERE `quest` BETWEEN 900000 AND 909999;
DELETE FROM `creature_queststarter` WHERE `id` BETWEEN 900000 AND 909999;
DELETE FROM `creature_questender` WHERE `id` BETWEEN 900000 AND 909999;
DELETE FROM `gameobject` WHERE `id` BETWEEN 900000 AND 909999;
DELETE FROM `gameobject_template` WHERE `entry` BETWEEN 900000 AND 909999;
DELETE FROM `gameobject_loot_template` WHERE `Entry` BETWEEN 900000 AND 909999;
DELETE FROM `item_template` WHERE `entry` BETWEEN 900000 AND 909999;
DELETE FROM `npc_vendor` WHERE `entry` BETWEEN 900000 AND 909999;
DELETE FROM `quest_template` WHERE `ID` BETWEEN 900000 AND 909999;
DELETE FROM `quest_template_addon` WHERE `ID` BETWEEN 900000 AND 909999;
DELETE FROM `quest_offer_reward` WHERE `ID` BETWEEN 900000 AND 909999;
DELETE FROM `quest_request_items` WHERE `ID` BETWEEN 900000 AND 909999;
DELETE FROM `gossip_menu` WHERE `MenuID` BETWEEN 900000 AND 909999;
DELETE FROM `gossip_menu_option` WHERE `MenuID` BETWEEN 900000 AND 909999;
DELETE FROM `npc_text` WHERE `ID` BETWEEN 900000 AND 909999;
DELETE FROM `game_tele` WHERE `id` BETWEEN 900000 AND 909999;

-- ----- Ancres de position -----
-- ancre « bourg »
SET @a_bourg_x := NULL, @a_bourg_y := NULL, @a_bourg_z := NULL, @a_bourg_o := NULL, @a_bourg_src := NULL;
SET @t := (SELECT `id` FROM `game_tele` WHERE `name` = 'Darkshire' AND `map` = 0 ORDER BY `id` LIMIT 1);
SET @a_bourg_x := IF(@a_bourg_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `game_tele` WHERE `id` = @t), @a_bourg_x);
SET @a_bourg_y := IF(@a_bourg_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `game_tele` WHERE `id` = @t), @a_bourg_y);
SET @a_bourg_z := IF(@a_bourg_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `game_tele` WHERE `id` = @t), @a_bourg_z);
SET @a_bourg_o := IF(@a_bourg_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `game_tele` WHERE `id` = @t), @a_bourg_o);
SET @a_bourg_src := IF(@a_bourg_src IS NULL AND @t IS NOT NULL, 'tele Darkshire', @a_bourg_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'bourg', 'teleport introuvable : coordonnees de secours' FROM DUAL WHERE @a_bourg_src IS NULL;
SET @a_bourg_x := COALESCE(@a_bourg_x, -10573);
SET @a_bourg_y := COALESCE(@a_bourg_y, -1182.51);
SET @a_bourg_z := COALESCE(@a_bourg_z, 28.0148);
SET @a_bourg_o := COALESCE(@a_bourg_o, 0.309);
-- ancre « tour »
SET @a_tour_x := NULL, @a_tour_y := NULL, @a_tour_z := NULL, @a_tour_o := NULL, @a_tour_src := NULL;
SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` WHERE t.`name` = 'Commander Althea Ebonlock' AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);
SET @a_tour_x := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `creature` WHERE `guid` = @t), @a_tour_x);
SET @a_tour_y := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `creature` WHERE `guid` = @t), @a_tour_y);
SET @a_tour_z := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `creature` WHERE `guid` = @t), @a_tour_z);
SET @a_tour_o := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `creature` WHERE `guid` = @t), @a_tour_o);
SET @a_tour_src := IF(@a_tour_src IS NULL AND @t IS NOT NULL, 'pnj Commander Althea Ebonlock', @a_tour_src);
SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` WHERE t.`name` = 'Lord Ello Ebonlock' AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);
SET @a_tour_x := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `creature` WHERE `guid` = @t), @a_tour_x);
SET @a_tour_y := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `creature` WHERE `guid` = @t), @a_tour_y);
SET @a_tour_z := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `creature` WHERE `guid` = @t), @a_tour_z);
SET @a_tour_o := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `creature` WHERE `guid` = @t), @a_tour_o);
SET @a_tour_src := IF(@a_tour_src IS NULL AND @t IS NOT NULL, 'pnj Lord Ello Ebonlock', @a_tour_src);
SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` WHERE t.`name` = 'Clerk Daltry' AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);
SET @a_tour_x := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `creature` WHERE `guid` = @t), @a_tour_x);
SET @a_tour_y := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `creature` WHERE `guid` = @t), @a_tour_y);
SET @a_tour_z := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `creature` WHERE `guid` = @t), @a_tour_z);
SET @a_tour_o := IF(@a_tour_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `creature` WHERE `guid` = @t), @a_tour_o);
SET @a_tour_src := IF(@a_tour_src IS NULL AND @t IS NOT NULL, 'pnj Clerk Daltry', @a_tour_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'tour', 'repere introuvable : position relative au bourg (a ajuster en jeu)' FROM DUAL WHERE @a_tour_src IS NULL;
SET @a_tour_x := COALESCE(@a_tour_x, @a_bourg_x + 12);
SET @a_tour_y := COALESCE(@a_tour_y, @a_bourg_y + -8);
SET @a_tour_z := COALESCE(@a_tour_z, @a_bourg_z + 0);
SET @a_tour_o := COALESCE(@a_tour_o, @a_bourg_o);
-- ancre « sanctuaire »
SET @a_sanctuaire_x := NULL, @a_sanctuaire_y := NULL, @a_sanctuaire_z := NULL, @a_sanctuaire_o := NULL, @a_sanctuaire_src := NULL;
SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` WHERE t.`name` = 'Madame Eva' AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);
SET @a_sanctuaire_x := IF(@a_sanctuaire_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `creature` WHERE `guid` = @t), @a_sanctuaire_x);
SET @a_sanctuaire_y := IF(@a_sanctuaire_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `creature` WHERE `guid` = @t), @a_sanctuaire_y);
SET @a_sanctuaire_z := IF(@a_sanctuaire_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `creature` WHERE `guid` = @t), @a_sanctuaire_z);
SET @a_sanctuaire_o := IF(@a_sanctuaire_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `creature` WHERE `guid` = @t), @a_sanctuaire_o);
SET @a_sanctuaire_src := IF(@a_sanctuaire_src IS NULL AND @t IS NOT NULL, 'pnj Madame Eva', @a_sanctuaire_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'sanctuaire', 'repere introuvable : position relative au bourg (a ajuster en jeu)' FROM DUAL WHERE @a_sanctuaire_src IS NULL;
SET @a_sanctuaire_x := COALESCE(@a_sanctuaire_x, @a_bourg_x + -12);
SET @a_sanctuaire_y := COALESCE(@a_sanctuaire_y, @a_bourg_y + -18);
SET @a_sanctuaire_z := COALESCE(@a_sanctuaire_z, @a_bourg_z + 0);
SET @a_sanctuaire_o := COALESCE(@a_sanctuaire_o, @a_bourg_o);
-- ancre « auberge »
SET @a_auberge_x := NULL, @a_auberge_y := NULL, @a_auberge_z := NULL, @a_auberge_o := NULL, @a_auberge_src := NULL;
SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` WHERE t.`name` = 'Innkeeper Trelayne' AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);
SET @a_auberge_x := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `creature` WHERE `guid` = @t), @a_auberge_x);
SET @a_auberge_y := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `creature` WHERE `guid` = @t), @a_auberge_y);
SET @a_auberge_z := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `creature` WHERE `guid` = @t), @a_auberge_z);
SET @a_auberge_o := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `creature` WHERE `guid` = @t), @a_auberge_o);
SET @a_auberge_src := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, 'pnj Innkeeper Trelayne', @a_auberge_src);
SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` WHERE t.`name` = 'Tavernkeep Smitts' AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);
SET @a_auberge_x := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `creature` WHERE `guid` = @t), @a_auberge_x);
SET @a_auberge_y := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `creature` WHERE `guid` = @t), @a_auberge_y);
SET @a_auberge_z := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `creature` WHERE `guid` = @t), @a_auberge_z);
SET @a_auberge_o := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `creature` WHERE `guid` = @t), @a_auberge_o);
SET @a_auberge_src := IF(@a_auberge_src IS NULL AND @t IS NOT NULL, 'pnj Tavernkeep Smitts', @a_auberge_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'auberge', 'repere introuvable : position relative au bourg (a ajuster en jeu)' FROM DUAL WHERE @a_auberge_src IS NULL;
SET @a_auberge_x := COALESCE(@a_auberge_x, @a_bourg_x + -5);
SET @a_auberge_y := COALESCE(@a_auberge_y, @a_bourg_y + 25);
SET @a_auberge_z := COALESCE(@a_auberge_z, @a_bourg_z + 0);
SET @a_auberge_o := COALESCE(@a_auberge_o, @a_bourg_o);
-- ancre « forge »
SET @a_forge_x := NULL, @a_forge_y := NULL, @a_forge_z := NULL, @a_forge_o := NULL, @a_forge_src := NULL;
SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` WHERE t.`name` = 'Gavin Gnarltree' AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);
SET @a_forge_x := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `creature` WHERE `guid` = @t), @a_forge_x);
SET @a_forge_y := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `creature` WHERE `guid` = @t), @a_forge_y);
SET @a_forge_z := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `creature` WHERE `guid` = @t), @a_forge_z);
SET @a_forge_o := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `creature` WHERE `guid` = @t), @a_forge_o);
SET @a_forge_src := IF(@a_forge_src IS NULL AND @t IS NOT NULL, 'pnj Gavin Gnarltree', @a_forge_src);
SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` WHERE t.`name` = 'Morg Gnarltree' AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);
SET @a_forge_x := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `creature` WHERE `guid` = @t), @a_forge_x);
SET @a_forge_y := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `creature` WHERE `guid` = @t), @a_forge_y);
SET @a_forge_z := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `creature` WHERE `guid` = @t), @a_forge_z);
SET @a_forge_o := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `creature` WHERE `guid` = @t), @a_forge_o);
SET @a_forge_src := IF(@a_forge_src IS NULL AND @t IS NOT NULL, 'pnj Morg Gnarltree', @a_forge_src);
SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` WHERE t.`name` = 'Matt Johnson' AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);
SET @a_forge_x := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `creature` WHERE `guid` = @t), @a_forge_x);
SET @a_forge_y := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `creature` WHERE `guid` = @t), @a_forge_y);
SET @a_forge_z := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `creature` WHERE `guid` = @t), @a_forge_z);
SET @a_forge_o := IF(@a_forge_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `creature` WHERE `guid` = @t), @a_forge_o);
SET @a_forge_src := IF(@a_forge_src IS NULL AND @t IS NOT NULL, 'pnj Matt Johnson', @a_forge_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'forge', 'repere introuvable : position relative au bourg (a ajuster en jeu)' FROM DUAL WHERE @a_forge_src IS NULL;
SET @a_forge_x := COALESCE(@a_forge_x, @a_bourg_x + 20);
SET @a_forge_y := COALESCE(@a_forge_y, @a_bourg_y + 15);
SET @a_forge_z := COALESCE(@a_forge_z, @a_bourg_z + 0);
SET @a_forge_o := COALESCE(@a_forge_o, @a_bourg_o);
-- ancre « vergers »
SET @a_vergers_x := NULL, @a_vergers_y := NULL, @a_vergers_z := NULL, @a_vergers_o := NULL, @a_vergers_src := NULL;
SET @t := (SELECT `id` FROM `game_tele` WHERE `name` = 'TheRottingOrchard' AND `map` = 0 ORDER BY `id` LIMIT 1);
SET @a_vergers_x := IF(@a_vergers_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `game_tele` WHERE `id` = @t), @a_vergers_x);
SET @a_vergers_y := IF(@a_vergers_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `game_tele` WHERE `id` = @t), @a_vergers_y);
SET @a_vergers_z := IF(@a_vergers_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `game_tele` WHERE `id` = @t), @a_vergers_z);
SET @a_vergers_o := IF(@a_vergers_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `game_tele` WHERE `id` = @t), @a_vergers_o);
SET @a_vergers_src := IF(@a_vergers_src IS NULL AND @t IS NOT NULL, 'tele TheRottingOrchard', @a_vergers_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'vergers', 'teleport introuvable : coordonnees de secours' FROM DUAL WHERE @a_vergers_src IS NULL;
SET @a_vergers_x := COALESCE(@a_vergers_x, -11028.6);
SET @a_vergers_y := COALESCE(@a_vergers_y, -883.618);
SET @a_vergers_z := COALESCE(@a_vergers_z, 61.4453);
SET @a_vergers_o := COALESCE(@a_vergers_o, 4.145);
-- ancre « cloitre »
SET @a_cloitre_x := NULL, @a_cloitre_y := NULL, @a_cloitre_z := NULL, @a_cloitre_o := NULL, @a_cloitre_src := NULL;
SET @t := (SELECT `id` FROM `game_tele` WHERE `name` = 'RavenHillCemetery' AND `map` = 0 ORDER BY `id` LIMIT 1);
SET @a_cloitre_x := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `game_tele` WHERE `id` = @t), @a_cloitre_x);
SET @a_cloitre_y := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `game_tele` WHERE `id` = @t), @a_cloitre_y);
SET @a_cloitre_z := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `game_tele` WHERE `id` = @t), @a_cloitre_z);
SET @a_cloitre_o := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `game_tele` WHERE `id` = @t), @a_cloitre_o);
SET @a_cloitre_src := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, 'tele RavenHillCemetery', @a_cloitre_src);
SET @t := (SELECT `id` FROM `game_tele` WHERE `name` = 'RavenHill' AND `map` = 0 ORDER BY `id` LIMIT 1);
SET @a_cloitre_x := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `game_tele` WHERE `id` = @t), @a_cloitre_x);
SET @a_cloitre_y := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `game_tele` WHERE `id` = @t), @a_cloitre_y);
SET @a_cloitre_z := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `game_tele` WHERE `id` = @t), @a_cloitre_z);
SET @a_cloitre_o := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `game_tele` WHERE `id` = @t), @a_cloitre_o);
SET @a_cloitre_src := IF(@a_cloitre_src IS NULL AND @t IS NOT NULL, 'tele RavenHill', @a_cloitre_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'cloitre', 'teleport introuvable : coordonnees de secours' FROM DUAL WHERE @a_cloitre_src IS NULL;
SET @a_cloitre_x := COALESCE(@a_cloitre_x, -10526.7);
SET @a_cloitre_y := COALESCE(@a_cloitre_y, 295.889);
SET @a_cloitre_z := COALESCE(@a_cloitre_z, 31.0954);
SET @a_cloitre_o := COALESCE(@a_cloitre_o, 6.277);
-- ancre « faille »
SET @a_faille_x := NULL, @a_faille_y := NULL, @a_faille_z := NULL, @a_faille_o := NULL, @a_faille_src := NULL;
SET @t := (SELECT `id` FROM `game_tele` WHERE `name` = 'DeadwindPass' AND `map` = 0 ORDER BY `id` LIMIT 1);
SET @a_faille_x := IF(@a_faille_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `game_tele` WHERE `id` = @t), @a_faille_x);
SET @a_faille_y := IF(@a_faille_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `game_tele` WHERE `id` = @t), @a_faille_y);
SET @a_faille_z := IF(@a_faille_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `game_tele` WHERE `id` = @t), @a_faille_z);
SET @a_faille_o := IF(@a_faille_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `game_tele` WHERE `id` = @t), @a_faille_o);
SET @a_faille_src := IF(@a_faille_src IS NULL AND @t IS NOT NULL, 'tele DeadwindPass', @a_faille_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'faille', 'teleport introuvable : coordonnees de secours' FROM DUAL WHERE @a_faille_src IS NULL;
SET @a_faille_x := COALESCE(@a_faille_x, -10438.8);
SET @a_faille_y := COALESCE(@a_faille_y, -1932.75);
SET @a_faille_z := COALESCE(@a_faille_z, 104.617);
SET @a_faille_o := COALESCE(@a_faille_o, 4.774);
-- ancre « colosse »
SET @a_colosse_x := NULL, @a_colosse_y := NULL, @a_colosse_z := NULL, @a_colosse_o := NULL, @a_colosse_src := NULL;
SET @t := (SELECT `id` FROM `game_tele` WHERE `name` = 'DeadwindRavine' AND `map` = 0 ORDER BY `id` LIMIT 1);
SET @a_colosse_x := IF(@a_colosse_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `game_tele` WHERE `id` = @t), @a_colosse_x);
SET @a_colosse_y := IF(@a_colosse_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `game_tele` WHERE `id` = @t), @a_colosse_y);
SET @a_colosse_z := IF(@a_colosse_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `game_tele` WHERE `id` = @t), @a_colosse_z);
SET @a_colosse_o := IF(@a_colosse_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `game_tele` WHERE `id` = @t), @a_colosse_o);
SET @a_colosse_src := IF(@a_colosse_src IS NULL AND @t IS NOT NULL, 'tele DeadwindRavine', @a_colosse_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'colosse', 'teleport introuvable : coordonnees de secours' FROM DUAL WHERE @a_colosse_src IS NULL;
SET @a_colosse_x := COALESCE(@a_colosse_x, -10811.7);
SET @a_colosse_y := COALESCE(@a_colosse_y, -1859.29);
SET @a_colosse_z := COALESCE(@a_colosse_z, 114.868);
SET @a_colosse_o := COALESCE(@a_colosse_o, 4.267);
-- ancre « mistmantle »
SET @a_mistmantle_x := NULL, @a_mistmantle_y := NULL, @a_mistmantle_z := NULL, @a_mistmantle_o := NULL, @a_mistmantle_src := NULL;
SET @t := (SELECT `id` FROM `game_tele` WHERE `name` = 'ManorMistmantle' AND `map` = 0 ORDER BY `id` LIMIT 1);
SET @a_mistmantle_x := IF(@a_mistmantle_src IS NULL AND @t IS NOT NULL, (SELECT `position_x` FROM `game_tele` WHERE `id` = @t), @a_mistmantle_x);
SET @a_mistmantle_y := IF(@a_mistmantle_src IS NULL AND @t IS NOT NULL, (SELECT `position_y` FROM `game_tele` WHERE `id` = @t), @a_mistmantle_y);
SET @a_mistmantle_z := IF(@a_mistmantle_src IS NULL AND @t IS NOT NULL, (SELECT `position_z` FROM `game_tele` WHERE `id` = @t), @a_mistmantle_z);
SET @a_mistmantle_o := IF(@a_mistmantle_src IS NULL AND @t IS NOT NULL, (SELECT `orientation` FROM `game_tele` WHERE `id` = @t), @a_mistmantle_o);
SET @a_mistmantle_src := IF(@a_mistmantle_src IS NULL AND @t IS NOT NULL, 'tele ManorMistmantle', @a_mistmantle_src);
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', 'mistmantle', 'teleport introuvable : coordonnees de secours' FROM DUAL WHERE @a_mistmantle_src IS NULL;
SET @a_mistmantle_x := COALESCE(@a_mistmantle_x, -10342.5);
SET @a_mistmantle_y := COALESCE(@a_mistmantle_y, -1250.62);
SET @a_mistmantle_z := COALESCE(@a_mistmantle_z, 35.3013);
SET @a_mistmantle_o := COALESCE(@a_mistmantle_o, 3.568);

-- ----- Objets (item_template) -----
-- Cylindre de Cire Fêlé
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 1180 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 955 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 3012 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE '%Scroll%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Cylindre de Cire Fêlé', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `ScriptName`, `VerifiedBuild`) VALUES (900000, 12, 0, -1, 'Cylindre de Cire Fêlé', COALESCE(@d, 1), 1, 0, 1, 0, 0, 0, -1, -1, 1, 0, 4, 4, 4, 'Un sillon fêlé grésille encore sous les doigts.', 0, 0, '', 0);

-- Résine d'Éclair Bleu
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 7082 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 7080 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 7079 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Résine d''Éclair Bleu', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `ScriptName`, `VerifiedBuild`) VALUES (900001, 12, 0, -1, 'Résine d''Éclair Bleu', COALESCE(@d, 1), 1, 0, 1, 0, 0, 0, -1, -1, 1, 0, 6, 6, 4, 'Une sève figée par la foudre. Elle vibre.', 0, 0, '', 0);

-- Fragment d'Obsidienne
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 22202 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 11370 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 12363 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Fragment d''Obsidienne', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `ScriptName`, `VerifiedBuild`) VALUES (900002, 12, 0, -1, 'Fragment d''Obsidienne', COALESCE(@d, 1), 1, 0, 1, 0, 0, 0, -1, -1, 1, 0, 5, 5, 4, 'Noir, coupant, étrangement tiède.', 0, 0, '', 0);

-- Cire Noire Résonnante
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 7972 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 12808 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 11370 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Cire Noire Résonnante', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `ScriptName`, `VerifiedBuild`) VALUES (900003, 12, 0, -1, 'Cire Noire Résonnante', COALESCE(@d, 1), 1, 0, 1, 0, 0, 0, -1, -1, 1, 0, 5, 5, 4, 'Des siècles de fréquences prisonnières de la cire.', 0, 0, '', 0);

-- Fil de Sillon
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 14341 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 8343 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 4291 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Fil de Sillon', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `ScriptName`, `VerifiedBuild`) VALUES (900004, 12, 0, -1, 'Fil de Sillon', COALESCE(@d, 1), 1, 0, 1, 0, 0, 0, -1, -1, 1, 0, 5, 5, 4, 'Un fil d''argent arraché à une voix spectrale.', 0, 0, '', 0);

-- Disque de Cendre
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 7971 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 11754 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Disque de Cendre', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `ScriptName`, `VerifiedBuild`) VALUES (900005, 12, 0, -1, 'Disque de Cendre', COALESCE(@d, 1), 1, 0, 1, 0, 0, 0, -1, -1, 1, 0, 1, 1, 4, 'Premier disque maître de Reads Records.', 0, 0, '', 0);

-- Disque de Brume
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 13926 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 4611 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 5498 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Disque de Brume', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `ScriptName`, `VerifiedBuild`) VALUES (900006, 12, 0, -1, 'Disque de Brume', COALESCE(@d, 1), 1, 0, 1, 0, 0, 0, -1, -1, 1, 0, 1, 1, 4, 'Deuxième disque maître de Reads Records.', 0, 0, '', 0);

-- Disque d'Orage
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 12361 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 12800 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 7910 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Disque d''Orage', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `ScriptName`, `VerifiedBuild`) VALUES (900007, 12, 0, -1, 'Disque d''Orage', COALESCE(@d, 1), 1, 0, 1, 0, 0, 0, -1, -1, 1, 0, 1, 1, 4, 'Troisième disque maître de Reads Records.', 0, 0, '', 0);

-- Lanterne de Veilleur
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lantern%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lamp%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 23 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Lanterne de Veilleur', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `ScriptName`, `VerifiedBuild`) VALUES (900100, 4, 0, -1, 'Lanterne de Veilleur', COALESCE(@d, 1), 2, 0, 1, 24, 6, 23, -1, -1, 6, 1, 0, 1, 1, 'Elle ne chasse pas le Colosse. Elle ramène vers une fenêtre jaune.', 4, 0, 7, 1, 6, 1, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900100;

-- Pendentif des Ondes
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 2 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Pendentif des Ondes', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `ScriptName`, `VerifiedBuild`) VALUES (900101, 4, 0, -1, 'Pendentif des Ondes', COALESCE(@d, 1), 2, 0, 1, 216, 54, 2, -1, -1, 8, 3, 0, 1, 1, 'Il grésille doucement quand le signal monte.', 4, 0, 5, 1, 7, 1, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900101;

-- Gants d'Archiviste
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 1 AND `InventoryType` = 10 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Gants d''Archiviste', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `armor`, `ScriptName`, `VerifiedBuild`) VALUES (900102, 4, 1, -1, 'Gants d''Archiviste', COALESCE(@d, 1), 2, 0, 1, 864, 216, 10, -1, -1, 11, 6, 0, 1, 1, '', 7, 35, 5, 1, 6, 1, 7, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900102;

-- Brassards de Veille
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 2 AND `InventoryType` = 9 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Brassards de Veille', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `armor`, `ScriptName`, `VerifiedBuild`) VALUES (900103, 4, 2, -1, 'Brassards de Veille', COALESCE(@d, 1), 2, 0, 1, 864, 216, 9, -1, -1, 11, 6, 0, 1, 1, '', 8, 35, 3, 1, 7, 1, 10, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900103;

-- Ceinture du Sillon
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 3 AND `InventoryType` = 6 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Ceinture du Sillon', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `armor`, `ScriptName`, `VerifiedBuild`) VALUES (900104, 4, 3, -1, 'Ceinture du Sillon', COALESCE(@d, 1), 2, 0, 1, 864, 216, 6, -1, -1, 11, 6, 0, 1, 1, '', 5, 35, 4, 1, 7, 1, 28, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900104;

-- Disque de Protection de Yunnashh
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Disque de Protection de Yunnashh', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `ScriptName`, `VerifiedBuild`) VALUES (900110, 4, 0, -1, 'Disque de Protection de Yunnashh', COALESCE(@d, 1), 3, 0, 1, 10800, 2700, 12, -1, -1, 23, 15, 0, 1, 1, 'Il chante sur la fréquence du géant, mais à l''envers.', 4, 0, 7, 3, 324, 0, 0, 120000, 0, -1, '', 0);
UPDATE `item_template` SET `StatsCount` = 1 WHERE `entry` = 900110;

-- Bague de Fréquence Pirate
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 11 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Bague de Fréquence Pirate', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `ScriptName`, `VerifiedBuild`) VALUES (900111, 4, 0, -1, 'Bague de Fréquence Pirate', COALESCE(@d, 1), 2, 0, 1, 6936, 1734, 11, -1, -1, 22, 17, 0, 1, 1, '', 4, 0, 5, 1, 6, 1, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900111;

-- Chevalière du Signal Volé
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 11 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Chevalière du Signal Volé', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `ScriptName`, `VerifiedBuild`) VALUES (900116, 4, 0, -1, 'Chevalière du Signal Volé', COALESCE(@d, 1), 2, 0, 1, 6936, 1734, 11, -1, -1, 22, 17, 0, 1, 1, '', 4, 0, 3, 1, 4, 1, 7, 1, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900116;

-- Capuche du Lecteur Interdit
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 1 AND `InventoryType` = 1 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Capuche du Lecteur Interdit', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `armor`, `ScriptName`, `VerifiedBuild`) VALUES (900112, 4, 1, -1, 'Capuche du Lecteur Interdit', COALESCE(@d, 1), 3, 0, 1, 23232, 5808, 1, -1, -1, 30, 22, 0, 1, 1, '', 7, 50, 5, 4, 6, 2, 7, 3, 43, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900112;

-- Épaulières de l'Orage Muet
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 3 AND `InventoryType` = 3 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Épaulières de l''Orage Muet', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `armor`, `ScriptName`, `VerifiedBuild`) VALUES (900113, 4, 3, -1, 'Épaulières de l''Orage Muet', COALESCE(@d, 1), 3, 0, 1, 23232, 5808, 3, -1, -1, 30, 22, 0, 1, 1, '', 5, 60, 4, 3, 3, 2, 7, 3, 171, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900113;

-- Cape des Sillons Sombres
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 1 AND `InventoryType` = 16 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Cape des Sillons Sombres', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `armor`, `ScriptName`, `VerifiedBuild`) VALUES (900114, 4, 1, -1, 'Cape des Sillons Sombres', COALESCE(@d, 1), 3, 0, 1, 23232, 5808, 16, -1, -1, 30, 22, 0, 1, 1, 'Aux couleurs des Archives des Sillons Sombres.', 7, 0, 7, 2, 3, 2, 19, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900114;

-- Mantelet de Veilleur Nocturne
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 2 AND `InventoryType` = 3 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Mantelet de Veilleur Nocturne', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `armor`, `ScriptName`, `VerifiedBuild`) VALUES (900115, 4, 2, -1, 'Mantelet de Veilleur Nocturne', COALESCE(@d, 1), 3, 0, 1, 23232, 5808, 3, -1, -1, 30, 22, 0, 1, 1, '', 8, 60, 3, 3, 7, 3, 77, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900115;

-- Lame Veinée d'Orage
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 19019 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Sword%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 2 AND `subclass` = 7 AND `InventoryType` = 13 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Lame Veinée d''Orage', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `delay`, `sheath`, `ScriptName`, `VerifiedBuild`) VALUES (900120, 2, 7, -1, 'Lame Veinée d''Orage', COALESCE(@d, 1), 3, 0, 1, 58800, 14700, 13, -1, -1, 43, 35, 0, 1, 1, 'Ses veines bleues battent au rythme du Colosse.', 1, 75, 4, 4, 7, 3, 47, 79, 0, 2600, 3, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900120;

-- Bâton des Fréquences Sombres
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Staff%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 2 AND `subclass` = 10 AND `InventoryType` = 17 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Bâton des Fréquences Sombres', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `delay`, `sheath`, `ScriptName`, `VerifiedBuild`) VALUES (900121, 2, 10, -1, 'Bâton des Fréquences Sombres', COALESCE(@d, 1), 3, 0, 1, 58800, 14700, 17, -1, -1, 43, 35, 0, 1, 1, '', 2, 100, 5, 8, 6, 6, 7, 6, 75, 126, 0, 3200, 2, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900121;

-- Croc d'Éclair
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Dagger%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 2 AND `subclass` = 15 AND `InventoryType` = 13 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Croc d''Éclair', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `delay`, `sheath`, `ScriptName`, `VerifiedBuild`) VALUES (900122, 2, 15, -1, 'Croc d''Éclair', COALESCE(@d, 1), 3, 0, 1, 58800, 14700, 13, -1, -1, 43, 35, 0, 1, 1, '', 1, 75, 3, 4, 7, 3, 30, 52, 0, 1800, 3, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900122;

-- Marteau Paratonnerre
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Mace2H%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Mace%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 2 AND `subclass` = 5 AND `InventoryType` = 17 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Marteau Paratonnerre', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `delay`, `sheath`, `ScriptName`, `VerifiedBuild`) VALUES (900123, 2, 5, -1, 'Marteau Paratonnerre', COALESCE(@d, 1), 3, 0, 1, 58800, 14700, 17, -1, -1, 43, 35, 0, 1, 1, 'Trempé dans l''eau d''orage de la Forge Paratonnerre.', 1, 100, 4, 10, 7, 7, 82, 138, 0, 3500, 1, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900123;

-- Faisceau de Liratsu
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lantern%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Orb%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 23 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Faisceau de Liratsu', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `ScriptName`, `VerifiedBuild`) VALUES (900130, 4, 0, -1, 'Faisceau de Liratsu', COALESCE(@d, 1), 3, 0, 1, 88752, 22188, 23, -1, -1, 51, 43, 0, 1, 1, 'Un éclat de la tour. Tant que tu le portes, quelqu''un veille.', 4, 0, 5, 6, 6, 5, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900130;

-- Talisman du Faisceau Violet
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 2 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Talisman du Faisceau Violet', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `ScriptName`, `VerifiedBuild`) VALUES (900131, 4, 0, -1, 'Talisman du Faisceau Violet', COALESCE(@d, 1), 3, 0, 1, 88752, 22188, 2, -1, -1, 51, 43, 0, 1, 1, '', 4, 0, 4, 4, 3, 4, 7, 5, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900131;

-- Sceau des Trois Disques
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 11 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Sceau des Trois Disques', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `ScriptName`, `VerifiedBuild`) VALUES (900132, 4, 0, -1, 'Sceau des Trois Disques', COALESCE(@d, 1), 3, 0, 1, 120000, 30000, 11, -1, -1, 58, 50, 0, 1, 1, 'Cendre, Brume, Orage.', 4, 0, 5, 7, 6, 4, 45, 7, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900132;

-- Anneau du Dernier Sillon
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 11 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Anneau du Dernier Sillon', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `ScriptName`, `VerifiedBuild`) VALUES (900133, 4, 0, -1, 'Anneau du Dernier Sillon', COALESCE(@d, 1), 3, 0, 1, 120000, 30000, 11, -1, -1, 58, 50, 0, 1, 1, '', 4, 0, 3, 5, 4, 5, 7, 5, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900133;

-- Lame des Veines d'Orage
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 19364 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Sword2H%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Sword%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 2 AND `subclass` = 8 AND `InventoryType` = 17 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Lame des Veines d''Orage', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `delay`, `sheath`, `ScriptName`, `VerifiedBuild`) VALUES (900140, 2, 8, -1, 'Lame des Veines d''Orage', COALESCE(@d, 1), 4, 0, 1, 614400, 153600, 17, -1, -1, 219, 80, 0, 1, 1, 'Forgée pour percer l''écorce de Vael''Korr.', 1, 100, 4, 105, 7, 90, 32, 60, 1459, 2433, 0, 3600, 1, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900140;

-- Archive Vivante de Reads Records
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Book%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Tome%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 23 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Archive Vivante de Reads Records', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `ScriptName`, `VerifiedBuild`) VALUES (900141, 4, 0, -1, 'Archive Vivante de Reads Records', COALESCE(@d, 1), 4, 0, 1, 614400, 153600, 23, -1, -1, 219, 80, 0, 1, 1, 'Un grimoire sonore qui chuchote la berceuse entière.', 4, 0, 5, 51, 45, 51, 6, 34, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900141;

-- Écho de Vael'Korr
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 0 AND `InventoryType` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Écho de Vael''Korr', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `ScriptName`, `VerifiedBuild`) VALUES (900142, 4, 0, -1, 'Écho de Vael''Korr', COALESCE(@d, 1), 4, 0, 1, 614400, 153600, 12, -1, -1, 219, 80, 0, 1, 1, 'Le dernier battement du géant, pris dans l''obsidienne.', 4, 0, 3, 54, 38, 72, '', 0);
UPDATE `item_template` SET `StatsCount` = 2 WHERE `entry` = 900142;

-- Écran d'Orage de Yunnashh
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE 'Monster - Shield%' AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 4 AND `subclass` = 6 AND `InventoryType` = 14 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Écran d''Orage de Yunnashh', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `sheath`, `block`, `armor`, `ScriptName`, `VerifiedBuild`) VALUES (900143, 4, 6, -1, 'Écran d''Orage de Yunnashh', COALESCE(@d, 1), 4, 0, 1, 614400, 153600, 14, -1, -1, 219, 80, 0, 1, 1, '', 1, 100, 7, 67, 12, 34, 4, 34, 4, 147, 8140, '', 0);
UPDATE `item_template` SET `StatsCount` = 3 WHERE `entry` = 900143;

-- Éclat de Veine d'Orage
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 22451 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 22572 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 7082 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 7 AND `subclass` = 0 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Éclat de Veine d''Orage', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `ScriptName`, `VerifiedBuild`) VALUES (900150, 7, 0, -1, 'Éclat de Veine d''Orage', COALESCE(@d, 1), 3, 0, 1, 1000000, 250000, 0, -1, -1, 8, 0, 0, 20, 0, 'Un éclat bleu-violet tombé du Colosse. Les marchands en offrent une fortune.', 0, 0, '', 0);

-- Fiole d'Eau d'Orage
SET @d := NULL;
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 2455 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 3385 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = 3827 AND `displayid` > 0));
SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 0 AND `subclass` = 1 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Fiole d''Eau d''Orage', 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `bonding`, `description`, `Material`, `MaxDurability`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `ScriptName`, `VerifiedBuild`) VALUES (900151, 0, 1, -1, 'Fiole d''Eau d''Orage', COALESCE(@d, 1), 1, 0, 1, 100, 25, 0, -1, -1, 1, 1, 0, 20, 0, 'De la pluie qui a reçu la foudre. Se boit d''une traite.', -1, 0, 324, 0, -1, -1, 0, -1, '', 0);


-- ----- Créatures (creature_template, modèles, équipement) -----
-- Veilleur Mareck <Garde de la Porte>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900001, 0, 'Veilleur Mareck', 'Garde de la Porte', 900001, 60, 60, 0, 35, 3, 1, 1.1429, 20, 1, 0, 1, 2000, 2000, 1, 0, 0, 7, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Watcher Ladimore' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Watcher Dodds' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Night Watch Guard' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Darkshire Guard' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Veilleur Mareck', 'aucun modele candidat trouve : modele de secours 1288' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900001, 0, COALESCE(@m, 1288), 1, 1, 0);
SET @e1 := NULL;
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Sword,%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Sword%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `class` = 2 AND `subclass` IN (7) AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := NULL;
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lantern%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lamp%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Torch%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e3 := 0;
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', 'Veilleur Mareck', 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES (900001, 1, COALESCE(@e1, 0), COALESCE(@e2, 0), COALESCE(@e3, 0), 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900001, 0, 0, 0, 1, 0, 0, '');

-- Liratsu <La Vigile des Ondes>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900002, 0, 'Liratsu', 'La Vigile des Ondes', 900010, 70, 70, 2, 35, 3, 1, 1.1429, 20, 1, 0, 1, 2000, 2000, 8, 0, 0, 7, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Vereesa Windrunner' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Lady Liadrin' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Archmage Modera' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Lady Jaina Proudmoore' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Liratsu', 'aucun modele candidat trouve : modele de secours 50' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900002, 0, COALESCE(@m, 50), 1, 1, 0);
SET @e1 := 0;
SET @e2 := NULL;
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lantern%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lamp%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Torch%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e3 := 0;
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', 'Liratsu', 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES (900002, 1, COALESCE(@e1, 0), COALESCE(@e2, 0), COALESCE(@e3, 0), 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900002, 0, 0, 0, 1, 0, 0, '');

-- Archiviste Noctavéda <Maître des Lectures Nocturnes>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900003, 0, 'Archiviste Noctavéda', 'Maître des Lectures Nocturnes', 900020, 70, 70, 2, 35, 3, 1, 1.1429, 20, 1, 0, 1, 2000, 2000, 8, 0, 0, 7, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Medivh' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Archmage Antonidas' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Rhonin' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Khadgar' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Lord Ello Ebonlock' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Archiviste Noctavéda', 'aucun modele candidat trouve : modele de secours 1288' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900003, 0, COALESCE(@m, 1288), 1, 1, 0);
SET @e1 := NULL;
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Book%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Tome%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := NULL;
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Candle%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lantern%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e3 := 0;
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', 'Archiviste Noctavéda', 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES (900003, 1, COALESCE(@e1, 0), COALESCE(@e2, 0), COALESCE(@e3, 0), 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900003, 0, 0, 0, 1, 0, 0, '');

-- Yunnashh <Le Tisseur d'Échos>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900004, 0, 'Yunnashh', 'Le Tisseur d''Échos', 900030, 70, 70, 2, 35, 3, 1, 1.1429, 20, 1, 0, 1, 2000, 2000, 4, 0, 0, 7, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Koltira Deathweaver' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Halduron Brightwing' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Thassarian' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Nightbane Shadow Weaver' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Yunnashh', 'aucun modele candidat trouve : modele de secours 203' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900004, 0, COALESCE(@m, 203), 1, 1, 0);
SET @e1 := NULL;
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Dagger%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `class` = 2 AND `subclass` IN (15) AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := NULL;
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Vial%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Potion%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Flask%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e3 := 0;
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', 'Yunnashh', 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES (900004, 1, COALESCE(@e1, 0), COALESCE(@e2, 0), COALESCE(@e3, 0), 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900004, 0, 0, 0, 1, 0, 0, '');

-- Oswin Paratonnerre <La Forge Paratonnerre>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900005, 0, 'Oswin Paratonnerre', 'La Forge Paratonnerre', 900040, 55, 55, 0, 35, 4225, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 7, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Smith Argus' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Oswin Paratonnerre', 'aucun modele candidat trouve : modele de secours 1288' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900005, 0, COALESCE(@m, 1288), 1, 1, 0);
SET @e1 := NULL;
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Hammer%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Blacksmith Hammer%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Mace%Hammer%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `class` = 2 AND `subclass` IN (4, 5) AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := 0;
SET @e3 := 0;
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', 'Oswin Paratonnerre', 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES (900005, 1, COALESCE(@e1, 0), COALESCE(@e2, 0), COALESCE(@e3, 0), 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900005, 0, 0, 0, 1, 0, 0, '');

-- Hesla <L'Auberge de la Fenêtre Jaune>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900006, 0, 'Hesla', 'L''Auberge de la Fenêtre Jaune', 900050, 45, 45, 0, 35, 65665, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 7, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Innkeeper Allison' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Innkeeper Farley' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Innkeeper Trelayne' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Hesla', 'aucun modele candidat trouve : modele de secours 1288' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900006, 0, COALESCE(@m, 1288), 1, 1, 0);
SET @e1 := NULL;
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Mug%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Tankard%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Bottle%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := 0;
SET @e3 := 0;
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', 'Hesla', 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES (900006, 1, COALESCE(@e1, 0), COALESCE(@e2, 0), COALESCE(@e3, 0), 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900006, 0, 0, 0, 1, 0, 0, '');

-- Onde <Luciole de Liratsu>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900007, 0, 'Onde', 'Luciole de Liratsu', 0, 1, 1, 0, 35, 0, 0.6, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 8, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Wisp%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Onde', 'aucun modele candidat trouve : modele de secours 11686' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900007, 0, COALESCE(@m, 11686), 0.8, 1, 0);
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`) VALUES (900007, 1, 1, 1, 0);

-- Éclaireur Halric <Garde du Bourg>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900010, 0, 'Éclaireur Halric', 'Garde du Bourg', 900060, 45, 45, 0, 35, 1, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 7, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Watcher Ladimore' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Watcher Dodds' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Night Watch Guard' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Darkshire Guard' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Éclaireur Halric', 'aucun modele candidat trouve : modele de secours 1288' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900010, 0, COALESCE(@m, 1288), 1, 1, 0);
SET @e1 := NULL;
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Sword,%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Sword%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `class` = 2 AND `subclass` IN (7) AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := NULL;
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Torch%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lantern%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e3 := 0;
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', 'Éclaireur Halric', 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES (900010, 1, COALESCE(@e1, 0), COALESCE(@e2, 0), COALESCE(@e3, 0), 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900010, 0, 0, 8, 1, 0, 0, '');

-- Éclaireuse Vesna <Garde du Bourg>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900011, 0, 'Éclaireuse Vesna', 'Garde du Bourg', 900060, 45, 45, 0, 35, 1, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 7, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Watcher Paige' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Commander Althea Ebonlock' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Watcher Ladimore' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Watcher Dodds' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Night Watch Guard' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Darkshire Guard' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Éclaireuse Vesna', 'aucun modele candidat trouve : modele de secours 1288' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900011, 0, COALESCE(@m, 1288), 1, 1, 0);
SET @e1 := NULL;
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Dagger%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `class` = 2 AND `subclass` IN (15) AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := NULL;
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Torch%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lantern%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e3 := 0;
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', 'Éclaireuse Vesna', 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES (900011, 1, COALESCE(@e1, 0), COALESCE(@e2, 0), COALESCE(@e3, 0), 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900011, 0, 0, 8, 1, 0, 0, '');

-- Éclaireur Tobben <Garde du Bourg>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900012, 0, 'Éclaireur Tobben', 'Garde du Bourg', 900060, 45, 45, 0, 35, 1, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 7, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Watcher Ladimore' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Watcher Dodds' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Night Watch Guard' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Darkshire Guard' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Éclaireur Tobben', 'aucun modele candidat trouve : modele de secours 1288' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900012, 0, COALESCE(@m, 1288), 1, 1, 0);
SET @e1 := NULL;
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Sword,%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Sword%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e1 := COALESCE(@e1, (SELECT `entry` FROM `item_template` WHERE `class` = 2 AND `subclass` IN (7) AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := NULL;
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Torch%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e2 := COALESCE(@e2, (SELECT `entry` FROM `item_template` WHERE `name` LIKE 'Monster - Item, Lantern%' AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @e3 := 0;
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', 'Éclaireur Tobben', 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES (900012, 1, COALESCE(@e1, 0), COALESCE(@e2, 0), COALESCE(@e3, 0), 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900012, 0, 0, 8, 1, 0, 0, '');

-- Loup de Statique
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900100, 0, 'Loup de Statique', '', 0, 16, 21, 0, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 1, 1, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Black Ravager' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Loup de Statique', 'aucun modele candidat trouve : modele de secours 741' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900100, 0, COALESCE(@m, 741), 1, 1, 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900100, 0, 0, 0, 0, 0, 0, '324');

-- Épouvantail Animé
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900101, 0, 'Épouvantail Animé', '', 0, 17, 23, 0, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 10, 0, 0, 900101, 20, 90, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Harvest Watcher' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Rusty Harvest Golem' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Harvest Golem' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Harvest Reaper' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Épouvantail Animé', 'aucun modele candidat trouve : modele de secours 1693' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900101, 0, COALESCE(@m, 1693), 1, 1, 0);

-- Cultiste de l'Orage Silencieux
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900102, 0, 'Cultiste de l''Orage Silencieux', '', 0, 19, 26, 0, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 8, 0, 0, 7, 0, 0, 900102, 60, 200, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Twilight Disciple' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Defias Night Blade' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Nightbane Shadow Weaver' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Cultiste de l''Orage Silencieux', 'aucun modele candidat trouve : modele de secours 203' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900102, 0, COALESCE(@m, 203), 1, 1, 0);

-- Spectre Acoustique
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900103, 0, 'Spectre Acoustique', '', 0, 31, 37, 0, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 8, 0, 0, 6, 0, 0, 900103, 120, 400, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Restless Shade' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Spectral Tutor' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Wailing Spirit' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Spectre%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Shade%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Spectre Acoustique', 'aucun modele candidat trouve : modele de secours 203' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900103, 0, COALESCE(@m, 203), 1, 1, 0);

-- Golem de Cire Noire
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900104, 0, 'Golem de Cire Noire', '', 0, 33, 40, 0, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 9, 0, 0, 900104, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Obsidian Sentinel' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Stone Keeper' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Stone Golem' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Golem%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Golem de Cire Noire', 'aucun modele candidat trouve : modele de secours 1693' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900104, 0, COALESCE(@m, 1693), 1, 1, 0);

-- Gardien Corrompu du Cloître
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900105, 0, 'Gardien Corrompu du Cloître', '', 0, 38, 44, 0, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 2, 0, 0, 6, 0, 0, 900105, 200, 700, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Scarlet Monk' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Skeletal Guardian' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Scarlet Defender' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Skeletal Warrior' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Gardien Corrompu du Cloître', 'aucun modele candidat trouve : modele de secours 203' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900105, 0, COALESCE(@m, 203), 1, 1, 0);

-- Élémentaire d'Orage Primordial
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900106, 0, 'Élémentaire d''Orage Primordial', '', 0, 45, 51, 0, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 8, 0, 0, 4, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Tempest Minion' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Thundering Exile' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Lightning Elemental' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Air Elemental%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Storm%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Élémentaire d''Orage Primordial', 'aucun modele candidat trouve : modele de secours 1693' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900106, 0, COALESCE(@m, 1693), 1, 1, 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900106, 0, 0, 0, 0, 0, 0, '324');

-- Aberration de Mousse-Foudre
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900107, 0, 'Aberration de Mousse-Foudre', '', 0, 46, 53, 0, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 4, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Bog Lord' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Bog Beast' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Bog%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Moss%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Aberration de Mousse-Foudre', 'aucun modele candidat trouve : modele de secours 1693' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900107, 0, COALESCE(@m, 1693), 1, 1, 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900107, 0, 0, 0, 0, 0, 0, '324');

-- Avant-garde du Colosse
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900108, 0, 'Avant-garde du Colosse', '', 0, 52, 57, 0, 14, 0, 1, 1.1429, 20, 1, 0, 1.6, 2000, 2000, 1, 0, 0, 5, 0, 0, 900108, 800, 2500, '', 0, 2, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Cliff Giant' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Mountain Giant' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Stone Giant' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Giant%' AND t.`type` = 5 AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Avant-garde du Colosse', 'aucun modele candidat trouve : modele de secours 1693' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900108, 0, COALESCE(@m, 1693), 0.9, 1, 0);

-- Ombre Électrique
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900109, 0, 'Ombre Électrique', '', 0, 18, 24, 0, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 8, 0, 0, 10, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Voidwalker Minion' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Restless Shade' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Voidwalker%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Shade%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Ombre Électrique', 'aucun modele candidat trouve : modele de secours 203' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900109, 0, COALESCE(@m, 203), 1, 1, 0);

-- Vael'Korr <Le Colosse aux Veines d'Orage>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900200, 0, 'Vael''Korr', 'Le Colosse aux Veines d''Orage', 0, 83, 83, 2, 14, 0, 1, 1.1429, 20, 3, 0, 25, 2000, 2000, 1, 0, 0, 5, 0, 4, 900200, 200000, 400000, '', 0, 150, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Emalon the Storm Watcher' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Runic Colossus' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Kologarn' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Thorim' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Archavon the Stone Watcher' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Gruul the Dragonkiller' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Giant%' AND t.`type` = 5 AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Vael''Korr', 'aucun modele candidat trouve : modele de secours 1693' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900200, 0, COALESCE(@m, 1693), 2.2, 1, 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900200, 0, 0, 0, 0, 0, 4, '');
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`) VALUES (900200, 1, 1, 0, 1);

-- Phalange Gauche du Colosse
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900201, 0, 'Phalange Gauche du Colosse', '', 0, 82, 82, 2, 14, 0, 1, 1.1429, 20, 1, 0, 14, 2000, 2000, 1, 0, 0, 5, 0, 0, 0, 0, 0, '', 0, 25, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Left Arm' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Kologarn' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Giant%' AND t.`type` = 5 AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Phalange Gauche du Colosse', 'aucun modele candidat trouve : modele de secours 1693' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900201, 0, COALESCE(@m, 1693), 1.4, 1, 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900201, 0, 0, 0, 0, 0, 3, '');
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`) VALUES (900201, 1, 1, 0, 1);

-- Phalange Droite du Colosse
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900202, 900201, 'Phalange Droite du Colosse', '', 0, 82, 82, 2, 14, 0, 1, 1.1429, 20, 1, 0, 14, 2000, 2000, 1, 0, 0, 5, 0, 0, 0, 0, 0, '', 0, 25, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Right Arm' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Kologarn' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Giant%' AND t.`type` = 5 AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Phalange Droite du Colosse', 'aucun modele candidat trouve : modele de secours 1693' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900202, 0, COALESCE(@m, 1693), 1.4, 1, 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900202, 0, 0, 0, 0, 0, 3, '');
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`) VALUES (900202, 1, 1, 0, 1);

-- Fragment d'Orage
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900203, 0, 'Fragment d''Orage', '', 0, 80, 80, 2, 14, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 8, 0, 0, 4, 0, 0, 0, 0, 0, '', 0, 3, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Tempest Minion' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Air Elemental%' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Fragment d''Orage', 'aucun modele candidat trouve : modele de secours 203' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900203, 0, COALESCE(@m, 203), 1, 1, 0);

-- Vael'Korr <Celui qui Regarde le Bourg>
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900290, 0, 'Vael''Korr', 'Celui qui Regarde le Bourg', 0, 83, 83, 2, 35, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 33555202, 0, 5, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, '', 0);
SET @m := NULL;
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Emalon the Storm Watcher' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Runic Colossus' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Kologarn' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Thorim' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Archavon the Stone Watcher' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = 'Gruul the Dragonkiller' AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE '%Giant%' AND t.`type` = 5 AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', 'Vael''Korr', 'aucun modele candidat trouve : modele de secours 1693' FROM DUAL WHERE @m IS NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900290, 0, COALESCE(@m, 1693), 5, 1, 0);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `visibilityDistanceType`, `auras`) VALUES (900290, 0, 0, 0, 0, 0, 4, '');
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`) VALUES (900290, 1, 1, 0, 1);

-- Lecture Interdite menée à son terme
INSERT INTO `creature_template` (`entry`, `KillCredit1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `detection_range`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `family`, `type_flags`, `lootid`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES (900300, 0, 'Lecture Interdite menée à son terme', '', 0, 1, 1, 0, 35, 0, 1, 1.1429, 20, 0, 0, 1, 2000, 2000, 1, 0, 0, 10, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 128, '', 0);
SET @m := NULL;
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (900300, 0, COALESCE(@m, 11686), 1, 1, 0);


-- ----- Objets de jeu (gameobject_template) -----
-- Lanterne de la Porte Nord
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Lantern%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Lamp%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Lanterne de la Porte Nord', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900010, 10, COALESCE(@gd, 0), 'Lanterne de la Porte Nord', '', '', '', 1, 0, 900001, 0, 3000, 0, 0, 0, 0, 0, 0, 0, '', '', 0);

-- Lanterne du Lavoir
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Lantern%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Lamp%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Lanterne du Lavoir', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900011, 10, COALESCE(@gd, 0), 'Lanterne du Lavoir', '', '', '', 1, 0, 900001, 0, 3000, 0, 0, 0, 0, 0, 0, 0, '', '', 0);

-- Lanterne du Vieux Cimetière
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Lantern%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Lamp%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Lanterne du Vieux Cimetière', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900012, 10, COALESCE(@gd, 0), 'Lanterne du Vieux Cimetière', '', '', '', 1, 0, 900001, 0, 3000, 0, 0, 0, 0, 0, 0, 0, '', '', 0);

-- Longue-Vue d'Éther
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Telescope%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Spyglass%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Lantern%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Longue-Vue d''Éther', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900020, 10, COALESCE(@gd, 0), 'Longue-Vue d''Éther', '', '', '', 1, 0, 900002, 0, 3000, 0, 0, 0, 0, 0, 0, 0, '', '', 0);

-- Récepteur d'Ondes
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Crystal%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Rune%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Obelisk%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Récepteur d''Ondes', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900021, 10, COALESCE(@gd, 0), 'Récepteur d''Ondes', '', '', '', 0.8, 0, 900002, 0, 3000, 0, 0, 0, 0, 0, 0, 0, '', '', 0);

-- Coffret d'Archives
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` = 'Battered Chest' AND `type` IN (3) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Chest%' AND `type` IN (3) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Coffret d''Archives', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900025, 3, COALESCE(@gd, 0), 'Coffret d''Archives', '', '', '', 0.8, 0, 900025, 0, 1, 0, 0, 0, 0, 900003, 0, 0, '', '', 0);
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900025, 900000, 0, 100, 1, 1, 0, 1, 1, 'Morrowveil');

-- Phonographe Runique
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Gramophone%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Phonograph%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Book%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Phonographe Runique', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900026, 10, COALESCE(@gd, 0), 'Phonographe Runique', '', '', '', 0.9, 0, 900003, 0, 3000, 0, 0, 0, 0, 0, 0, 0, '', '', 0);

-- Balise Relais des Vergers
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Beacon%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Signal Fire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Balise Relais des Vergers', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900030, 10, COALESCE(@gd, 0), 'Balise Relais des Vergers', '', '', '', 1, 0, 900005, 0, 3000, 0, 0, 0, 0, 0, 0, 0, '', '', 0);

-- Balise Relais du Chemin des Lanternes
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Beacon%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Signal Fire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Balise Relais du Chemin des Lanternes', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900031, 10, COALESCE(@gd, 0), 'Balise Relais du Chemin des Lanternes', '', '', '', 1, 0, 900005, 0, 3000, 0, 0, 0, 0, 0, 0, 0, '', '', 0);

-- Balise Relais du Lavoir Noir
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Beacon%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Signal Fire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Balise Relais du Lavoir Noir', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900032, 10, COALESCE(@gd, 0), 'Balise Relais du Lavoir Noir', '', '', '', 1, 0, 900005, 0, 3000, 0, 0, 0, 0, 0, 0, 0, '', '', 0);

-- Arbre Foudroyé
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Burnt Tree%' AND `type` IN (3, 5, 8) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Dead Tree%' AND `type` IN (3, 5, 8) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Stump%' AND `type` IN (3, 5, 8) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Mushroom%' AND `type` IN (3, 5, 8) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Chest%' AND `type` IN (3, 5, 8) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Arbre Foudroyé', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900040, 3, COALESCE(@gd, 0), 'Arbre Foudroyé', '', '', '', 0.7, 0, 900040, 0, 1, 0, 0, 0, 0, 900004, 0, 0, '', '', 0);
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900040, 900001, 0, 100, 1, 1, 0, 1, 2, 'Morrowveil');

-- Reliquaire des Sillons
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Reliquary%' AND `type` IN (3, 5, 8, 10) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Altar%' AND `type` IN (3, 5, 8, 10) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Chest%' AND `type` IN (3, 5, 8, 10) AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Reliquaire des Sillons', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900050, 3, COALESCE(@gd, 0), 'Reliquaire des Sillons', '', '', '', 1, 0, 900050, 0, 1, 0, 0, 0, 0, 900009, 0, 0, '', '', 0);
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900050, 900006, 0, 100, 1, 1, 0, 1, 1, 'Morrowveil');

-- Lanterne Chaude
SET @gd := NULL;
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Lantern%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Brazier%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE '%Campfire%' AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));
INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', 'Lanterne Chaude', 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES (900060, 5, COALESCE(@gd, 0), 'Lanterne Chaude', '', '', '', 0.9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '', '', 0);


-- ----- Butin des créatures -----
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900101, 900002, 0, 40, 1, 1, 0, 1, 1, 'Morrowveil');
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900102, 900002, 0, 60, 1, 1, 0, 1, 1, 'Morrowveil');
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT 900102, `entry`, 0, 30, 0, 1, 0, 1, 2, 'Morrowveil' FROM `item_template` WHERE `entry` = 2592;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900103, 900004, 0, 55, 1, 1, 0, 1, 1, 'Morrowveil');
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900104, 900003, 0, 55, 1, 1, 0, 1, 1, 'Morrowveil');
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900105, 900005, 0, 30, 1, 1, 0, 1, 1, 'Morrowveil');
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT 900105, `entry`, 0, 30, 0, 1, 0, 1, 2, 'Morrowveil' FROM `item_template` WHERE `entry` = 4306;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT 900105, `entry`, 0, 20, 0, 1, 0, 1, 2, 'Morrowveil' FROM `item_template` WHERE `entry` = 4338;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900108, 900007, 0, 25, 1, 1, 0, 1, 1, 'Morrowveil');
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT 900108, `entry`, 0, 30, 0, 1, 0, 1, 3, 'Morrowveil' FROM `item_template` WHERE `entry` = 14047;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES (900200, 900150, 0, 100, 0, 1, 0, 3, 5, 'Morrowveil');

-- ----- Marchands -----
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900005, 0, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 900151;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900005, 1, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 2880;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900005, 2, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 3466;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900005, 3, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 18567;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900005, 4, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 5956;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900005, 5, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 2901;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900005, 6, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 3857;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 0, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 159;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 1, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 1179;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 2, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 1205;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 3, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 1708;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 4, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 1645;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 5, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 8766;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 6, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 4540;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 7, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 4541;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 8, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 4542;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 9, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 4544;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 10, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 4601;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) SELECT 900006, 11, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = 8950;

-- ----- Dialogues (npc_text, gossip_menu, gossip_menu_option) -----
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900001, 'La brume monte, $N. Tant que les carreaux brûlent jaune, le bourg tient. Quand ils s''éteignent... on ferme les volets et on prie la Vigile.', 'La brume monte, $N. Tant que les carreaux brûlent jaune, le bourg tient. Quand ils s''éteignent... on ferme les volets et on prie la Vigile.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900001, 900001);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900001, 0, 0, 'Pourquoi les fenêtres brillent-elles toutes en jaune ?', 0, 1, 1, 900002, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900001, 1, 0, 'Qu''y a-t-il au-delà des murs ?', 0, 1, 1, 900003, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900001, 2, 0, 'Qui veille sur le bourg ?', 0, 1, 1, 900004, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900002, 'Ce n''est pas une mode, $C. C''est une règle. La brume violette déteste la lumière chaude. Les anciens disaient que le Colosse confond nos fenêtres avec des yeux ouverts, et qu''il n''ose pas avancer tant qu''on le regarde.$B$BAlors on ne dort jamais tous en même temps. Il y a toujours une fenêtre allumée, quelque part dans le bourg.', 'Ce n''est pas une mode, $C. C''est une règle. La brume violette déteste la lumière chaude. Les anciens disaient que le Colosse confond nos fenêtres avec des yeux ouverts, et qu''il n''ose pas avancer tant qu''on le regarde.$B$BAlors on ne dort jamais tous en même temps. Il y a toujours une fenêtre allumée, quelque part dans le bourg.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900002, 900002);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900002, 0, 0, 'Revenir.', 0, 1, 1, 900001, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900003, 'D''abord les Vergers Mourants et le Chemin des Lanternes : des loups chargés de statique, des épouvantails qui bougent quand on ne les regarde pas, et les cultistes de l''Orage Silencieux.$B$BPlus loin, le Cloître des Sillons, noyé dans la brume. Puis la Faille des Éclairs Bleus, aux pieds du géant. Et au bout... lui. Vael''Korr.$B$BNe va jamais plus loin que ta lanterne ne peut éclairer.', 'D''abord les Vergers Mourants et le Chemin des Lanternes : des loups chargés de statique, des épouvantails qui bougent quand on ne les regarde pas, et les cultistes de l''Orage Silencieux.$B$BPlus loin, le Cloître des Sillons, noyé dans la brume. Puis la Faille des Éclairs Bleus, aux pieds du géant. Et au bout... lui. Vael''Korr.$B$BNe va jamais plus loin que ta lanterne ne peut éclairer.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900003, 900003);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900003, 0, 0, 'Revenir.', 0, 1, 1, 900001, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900004, 'Liratsu tient la tour et les ondes. Noctavéda garde les archives de Reads Records, dans le sanctuaire aux mille bougies. Yunnashh... Yunnashh est partout où l''air grésille.$B$BMoi, je garde la porte. Chacun sa lumière.', 'Liratsu tient la tour et les ondes. Noctavéda garde les archives de Reads Records, dans le sanctuaire aux mille bougies. Yunnashh... Yunnashh est partout où l''air grésille.$B$BMoi, je garde la porte. Chacun sa lumière.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900004, 900004);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900004, 0, 0, 'Revenir.', 0, 1, 1, 900001, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900010, '...ici la Vigile des Ondes. Si tu m''entends, c''est que tu veilles encore. Approche : le signal est meilleur près de la lanterne.', '...ici la Vigile des Ondes. Si tu m''entends, c''est que tu veilles encore. Approche : le signal est meilleur près de la lanterne.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900010, 900010);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900010, 0, 0, 'Que captez-vous dans l''orage ?', 0, 1, 1, 900011, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900010, 1, 0, 'Parlez-moi de votre luciole.', 0, 1, 1, 900012, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900010, 2, 0, 'Vous ne dormez jamais ?', 0, 1, 1, 900013, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900011, 'Des murmures, surtout. Le vent électrique transporte tout : les voix des Vergers, les prières du Cloître, et sous tout ça, le pouls du Colosse. Une basse énorme, lente, régulière.$B$BCertaines nuits, il y a autre chose. Une mélodie. Je n''ai jamais réussi à la capter en entier.', 'Des murmures, surtout. Le vent électrique transporte tout : les voix des Vergers, les prières du Cloître, et sous tout ça, le pouls du Colosse. Une basse énorme, lente, régulière.$B$BCertaines nuits, il y a autre chose. Une mélodie. Je n''ai jamais réussi à la capter en entier.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900011, 900011);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900011, 0, 0, 'Revenir.', 0, 1, 1, 900010, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900012, 'Elle s''appelle Onde. Elle est née d''un éclair qui a frappé ma lanterne, il y a trois hivers. Elle ne parle pas, mais elle clignote au rythme du signal. Quand elle s''affole, je sais que le géant se rapproche.$B$BElle t''aime bien, je crois. Elle ne clignote comme ça que pour ceux qui reviennent.', 'Elle s''appelle Onde. Elle est née d''un éclair qui a frappé ma lanterne, il y a trois hivers. Elle ne parle pas, mais elle clignote au rythme du signal. Quand elle s''affole, je sais que le géant se rapproche.$B$BElle t''aime bien, je crois. Elle ne clignote comme ça que pour ceux qui reviennent.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900012, 900012);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900012, 0, 0, 'Revenir.', 0, 1, 1, 900010, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900013, 'Dormir ? Il y a ceux qui veillent tard dans la nuit, derrière les écrans d''orage, et ceux qui comptent sur eux pour se réveiller le matin. J''ai choisi mon camp.$B$BEt puis on n''est jamais vraiment seul à veiller. Il y a toujours quelqu''un, quelque part, sur la même fréquence que toi.', 'Dormir ? Il y a ceux qui veillent tard dans la nuit, derrière les écrans d''orage, et ceux qui comptent sur eux pour se réveiller le matin. J''ai choisi mon camp.$B$BEt puis on n''est jamais vraiment seul à veiller. Il y a toujours quelqu''un, quelque part, sur la même fréquence que toi.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900013, 900013);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900013, 0, 0, 'Revenir.', 0, 1, 1, 900010, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900020, 'Chut. Chaque sillon de cette pièce est une mémoire, $N. Parle bas, ou parle en musique.', 'Chut. Chaque sillon de cette pièce est une mémoire, $N. Parle bas, ou parle en musique.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900020, 900020);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900020, 0, 0, 'Qu''est-ce que Reads Records ?', 0, 1, 1, 900021, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900020, 1, 0, 'Comment le sceau tient-il le Colosse à distance ?', 0, 1, 1, 900022, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900020, 2, 0, 'Puis-je assister à une lecture ?', 0, 1, 1, 900023, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900021, 'Un label, disaient les fondateurs. Un ordre, disent ceux qui nous craignent. Une bibliothèque qui chante, dis-je.$B$BNous gravons sur des Cylindres de Cire Noire, des Disques d''Obsidienne et des Grimoires Sonores tout ce que la nuit voudrait effacer. Les Archives des Sillons Sombres.$B$BTant qu''un disque tourne, ce qu''il contient n''est pas tout à fait mort.', 'Un label, disaient les fondateurs. Un ordre, disent ceux qui nous craignent. Une bibliothèque qui chante, dis-je.$B$BNous gravons sur des Cylindres de Cire Noire, des Disques d''Obsidienne et des Grimoires Sonores tout ce que la nuit voudrait effacer. Les Archives des Sillons Sombres.$B$BTant qu''un disque tourne, ce qu''il contient n''est pas tout à fait mort.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900021, 900021);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900021, 0, 0, 'Revenir.', 0, 1, 1, 900020, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900022, 'Par la lecture. Chaque nuit, je lis à voix basse les chroniques interdites, et le sceau se resserre d''un tour. Si je m''arrête une seule nuit, le Colosse fait un pas. Si je m''arrête trois nuits... tu as vu ses doigts sur les falaises ?$B$BC''est pour ça que les bougies sont jaunes. Une lumière chaude, pour une voix qui ne doit pas trembler.', 'Par la lecture. Chaque nuit, je lis à voix basse les chroniques interdites, et le sceau se resserre d''un tour. Si je m''arrête une seule nuit, le Colosse fait un pas. Si je m''arrête trois nuits... tu as vu ses doigts sur les falaises ?$B$BC''est pour ça que les bougies sont jaunes. Une lumière chaude, pour une voix qui ne doit pas trembler.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900022, 900022);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900022, 0, 0, 'Revenir.', 0, 1, 1, 900020, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900023, 'Les lectures nocturnes ont lieu régulièrement, ici même. Reste près des pupitres quand les bougies vacillent : tu entendras les murmures, et le sillon te laissera un peu de sa force.$B$BMais n''écoute jamais un disque fêlé seul. Jamais.', 'Les lectures nocturnes ont lieu régulièrement, ici même. Reste près des pupitres quand les bougies vacillent : tu entendras les murmures, et le sillon te laissera un peu de sa force.$B$BMais n''écoute jamais un disque fêlé seul. Jamais.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900023, 900023);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900023, 0, 0, 'Revenir.', 0, 1, 1, 900020, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900030, 'Tu sens ça ? L''air grésille. Quelque chose cherche la bonne fréquence, ce soir.', 'Tu sens ça ? L''air grésille. Quelque chose cherche la bonne fréquence, ce soir.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900030, 900030);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900030, 0, 0, 'Qu''est-ce que la résine d''orage ?', 0, 1, 1, 900031, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900030, 1, 0, 'Pouvez-vous accorder mon arme ?', 0, 1, 1, 900032, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900030, 2, 0, 'Qui êtes-vous vraiment ?', 0, 1, 1, 900033, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900031, 'La sève des arbres foudroyés. L''éclair la traverse, la fige, et elle garde la vibration prisonnière. Mélangée à l''obsidienne, elle se presse comme une cire. Le son qu''on y grave ne s''efface plus.$B$BC''est avec ça que je fabrique mes reliques. Et mes armes.', 'La sève des arbres foudroyés. L''éclair la traverse, la fige, et elle garde la vibration prisonnière. Mélangée à l''obsidienne, elle se presse comme une cire. Le son qu''on y grave ne s''efface plus.$B$BC''est avec ça que je fabrique mes reliques. Et mes armes.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900031, 900031);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900031, 0, 0, 'Revenir.', 0, 1, 1, 900030, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900032, 'Toute arme a une note, même la tienne. Elle est juste... fausse. Je peux l''accorder sur la vibration du Colosse, pour qu''elle morde dans sa peau au lieu de glisser dessus. Mais il me faudra des matériaux qu''on ne trouve pas dans le bourg.$B$BGagne d''abord la confiance de Noctavéda. Ensuite, on parlera forge.', 'Toute arme a une note, même la tienne. Elle est juste... fausse. Je peux l''accorder sur la vibration du Colosse, pour qu''elle morde dans sa peau au lieu de glisser dessus. Mais il me faudra des matériaux qu''on ne trouve pas dans le bourg.$B$BGagne d''abord la confiance de Noctavéda. Ensuite, on parlera forge.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900032, 900032);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900032, 0, 0, 'Revenir.', 0, 1, 1, 900030, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900033, 'Co-fondateur de Reads Records. Tisseur d''échos. Veilleur du Sillon. Chasseur d''ombres, les mauvaises nuits.$B$BNoctavéda lit, Liratsu écoute. Moi, je vais chercher ce qui manque, là où personne ne va. Quelqu''un doit marcher sous les éclairs pour que les autres restent à la lumière.', 'Co-fondateur de Reads Records. Tisseur d''échos. Veilleur du Sillon. Chasseur d''ombres, les mauvaises nuits.$B$BNoctavéda lit, Liratsu écoute. Moi, je vais chercher ce qui manque, là où personne ne va. Quelqu''un doit marcher sous les éclairs pour que les autres restent à la lumière.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900033, 900033);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900033, 0, 0, 'Revenir.', 0, 1, 1, 900030, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900040, 'Bienvenue à la Forge Paratonnerre. Ici, on trempe l''acier dans l''eau d''orage : il en ressort plus dur, et il chante un peu quand on frappe.', 'Bienvenue à la Forge Paratonnerre. Ici, on trempe l''acier dans l''eau d''orage : il en ressort plus dur, et il chante un peu quand on frappe.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900040, 900040);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900040, 0, 1, 'Je voudrais voir vos marchandises.', 0, 3, 128, 0, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900040, 1, 1, 'Pouvez-vous réparer mon équipement ?', 0, 15, 4096, 0, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900040, 2, 0, 'Pourquoi « Paratonnerre » ?', 0, 1, 1, 900041, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900041, 'Regarde le toit. La grande tige de fer, là-haut ? Elle attire la foudre loin des maisons. Chaque éclair qui la frappe descend par le câble jusqu''à ma cuve. L''eau d''orage, c''est ça : de la pluie qui a reçu la foudre.$B$BYunnashh vient souvent remplir ses fioles ici. Il dit que mon eau a la meilleure fréquence du bourg. Je le crois sur parole.', 'Regarde le toit. La grande tige de fer, là-haut ? Elle attire la foudre loin des maisons. Chaque éclair qui la frappe descend par le câble jusqu''à ma cuve. L''eau d''orage, c''est ça : de la pluie qui a reçu la foudre.$B$BYunnashh vient souvent remplir ses fioles ici. Il dit que mon eau a la meilleure fréquence du bourg. Je le crois sur parole.', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900041, 900041);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900041, 0, 0, 'Revenir.', 0, 1, 1, 900040, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `text1_0`, `text1_1`, `BroadcastTextID1`, `lang1`, `Probability1`, `text2_0`, `text2_1`, `BroadcastTextID2`, `lang2`, `Probability2`, `text3_0`, `text3_1`, `BroadcastTextID3`, `lang3`, `Probability3`, `VerifiedBuild`) VALUES (900050, 'Bienvenue à l''Auberge de la Fenêtre Jaune ! La soupe est chaude, la cheminée aussi, et personne ne dort près de la vitre ouest. Ne demande pas pourquoi.', 'Bienvenue à l''Auberge de la Fenêtre Jaune ! La soupe est chaude, la cheminée aussi, et personne ne dort près de la vitre ouest. Ne demande pas pourquoi.', 0, 0, 0.25, 'On raconte que les épouvantails des Vergers changent de place chaque nuit. Le vieux Morris jure qu''il en a vu un regarder vers le bourg.', 'On raconte que les épouvantails des Vergers changent de place chaque nuit. Le vieux Morris jure qu''il en a vu un regarder vers le bourg.', 0, 0, 0.25, 'Un voyageur m''a dit qu''il avait entendu de la musique dans la Faille. De la musique ! Là-bas, où même les corbeaux se taisent.', 'Un voyageur m''a dit qu''il avait entendu de la musique dans la Faille. De la musique ! Là-bas, où même les corbeaux se taisent.', 0, 0, 0.25, 'Liratsu n''est pas descendue de sa tour depuis trois jours. Je lui monte du thé chaque soir. Elle dit toujours « merci, tu veilles bien », et elle n''a jamais le temps de le boire.', 'Liratsu n''est pas descendue de sa tour depuis trois jours. Je lui monte du thé chaque soir. Elle dit toujours « merci, tu veilles bien », et elle n''a jamais le temps de le boire.', 0, 0, 0.25, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900050, 900050);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900050, 0, 5, 'Je veux faire de cette auberge mon foyer.', 0, 8, 65536, 0, 0, 0, 0, '', 0, 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES (900050, 1, 1, 'Je voudrais à boire et à manger.', 0, 3, 128, 0, 0, 0, 0, '', 0, 0);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900060, 'Je... je ne vois plus le faisceau. Le sol chante, il chante sous mes mains...', 'Je... je ne vois plus le faisceau. Le sol chante, il chante sous mes mains...', 0, 0, 1, 0);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (900060, 900060);
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `BroadcastTextID0`, `lang0`, `Probability0`, `VerifiedBuild`) VALUES (900061, 'Merci. Je vois la lumière violette, maintenant. Je rentre au bourg.', 'Merci. Je vois la lumière violette, maintenant. Je rentre au bourg.', 0, 0, 1, 0);

-- ----- Quêtes -----
-- Quête 900001 : Tant que brûlent les carreaux
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900001, 2, 3, 1, 10, 0, 0, 0, 5, 90, 8, 900100, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tant que brûlent les carreaux', 'Rallumez les trois lanternes du périmètre du Bourg de Cendre-Lueur avant que la brume n''envahisse la rue.', 'Écoute-moi bien, $N, parce que je ne le répéterai pas quand la brume sera dans ta gorge.$B$BIci, on vit à la lumière des carreaux. Tant que les fenêtres brûlent jaune, la brume violette reste dans les champs. Quand une lanterne s''éteint, elle avance. Quand trois s''éteignent... on compte les absents au matin.$B$BLe vent d''orage a soufflé les lanternes du périmètre. Va les rallumer : celle de la porte nord, celle du lavoir et celle du vieux cimetière. Et ne traîne pas hors de la lumière.', '', 'Retournez voir le Veilleur Mareck à la porte du bourg.', -900010, 1, -900011, 1, -900012, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Lanterne de la Porte Nord rallumée', 'Lanterne du Lavoir rallumée', 'Lanterne du Vieux Cimetière rallumée', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900001, 0, 0, 0, 0, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900001, 1, 'Tu vois ? La rue a reculé d''un pas. La brume aussi.$B$BGarde cette lanterne de veilleur. Elle ne chasse pas le Colosse... mais elle te ramènera toujours vers une fenêtre jaune.$B$BMonte voir Liratsu, à la tour. Elle t''attend. Elle attend tout le monde. Elle a entendu ton pas avant que tu franchisses la porte.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900001, 1, 1, 'La brume ne dort jamais, $N. Et les lanternes ?', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900001, 900001);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900001, 900001);

-- Quête 900002 : La Voix dans la Tour
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900002, 2, 5, 2, 10, 0, 0, 0, 5, 250, 8, 900101, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'La Voix dans la Tour', 'Observez le Colosse à travers la Longue-Vue d''Éther, puis calibrez le Récepteur d''Ondes de la Tour du Veilleur.', '...ici la Vigile des Ondes. Si tu m''entends, c''est que tu veilles encore. Bienvenue, $N.$B$BLà-bas, au-delà des Vergers, il y a Vael''Korr. Le Colosse. Il ne dort pas : il écoute. Chaque nuit, ses veines d''orage grésillent sur une fréquence que je suis seule à capter. Pour l''instant.$B$BPrends la Longue-Vue d''Éther, juste là. Regarde-le, vraiment. Puis calibre le récepteur d''ondes à côté de moi. Ensemble, on va apprendre ce qu''il cherche.', '', 'Retournez voir Liratsu à la Tour du Veilleur.', -900020, 1, -900021, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Colosse observé', 'Récepteur d''ondes calibré', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900002, 0, 0, 0, 900001, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900002, 1, 'Tu as senti le froid, quand il a tourné la tête vers nous ? Ce n''est pas ton imagination. Il nous a entendus, nous aussi.$B$BPorte ce pendentif. Il vibre quand le signal monte. À force de veiller tard, on finit par aimer ce petit grésillement.$B$BNoctavéda voudra te voir : ce que tu as vu, il faut qu''il le grave avant qu''on l''oublie.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900002, 1, 1, 'Le signal est faible ce soir. Tu l''as vu ?', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900002, 900002);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900002, 900002);

-- Quête 900003 : Les Archives de Reads Records
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900003, 2, 8, 4, 10, 0, 0, 0, 5, 640, 8, 0, 0, 0, 0, 0, 0, 0, 0, 900102, 1, 900103, 1, 900104, 1, 0, 0, 0, 0, 0, 0, 0, 'Les Archives de Reads Records', 'Récupérez 4 Cylindres de Cire Fêlés dans les coffrets d''archives du Sanctuaire, puis écoutez la première lecture au Phonographe Runique.', 'Chut. Approche, mais doucement : les sillons se fêlent au moindre éclat de voix.$B$BCe sanctuaire est la dernière maison de Reads Records. Nous gravons ici ce que la nuit voudrait effacer : prophéties, berceuses, noms des disparus. Et les fréquences qui tiennent le Colosse à distance.$B$BLa foudre a frappé les archives cette nuit. Quatre cylindres de cire sont tombés de leurs étagères. Rapporte-les-moi, puis approche-toi du phonographe runique. Il est temps que tu entendes ta première lecture.', '', 'Retournez voir l''Archiviste Noctavéda au Sanctuaire.', -900026, 1, 0, 0, 0, 0, 0, 0, 900000, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Première lecture écoutée', '', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900003, 0, 0, 0, 900002, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900003, 1, '...Tu as entendu, toi aussi ? Sous la musique, ce battement sourd. Ce n''est pas un défaut du sillon. C''est lui. Le Colosse est sur l''enregistrement.$B$BJe ne comprends pas encore pourquoi. Prends ceci, et va trouver Yunnashh : il saura quoi presser pour nous protéger.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900003, 1, 1, 'Les cylindres, $N. Chaque minute qui passe, la cire oublie un peu plus.', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900003, 900003);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900003, 900003);

-- Quête 900004 : Le Sillon de Yunnashh
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900004, 2, 18, 15, 10, 0, 0, 0, 5, 3240, 8, 900110, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Le Sillon de Yunnashh', 'Récoltez 6 Résines d''Éclair Bleu sur les arbres foudroyés des Vergers Mourants et prenez 5 Fragments d''Obsidienne aux cultistes et aux épouvantails.', 'Tu sens ça ? L''air grésille. Les arbres des Vergers ont été frappés tant de fois qu''ils saignent une résine bleue. Une résine qui garde l''éclair... et la mémoire de l''éclair.$B$BNoctavéda grave, Liratsu écoute. Moi, je presse. Il me faut six mesures de Résine d''Éclair Bleu, sur les arbres foudroyés, et cinq Fragments d''Obsidienne. Les cultistes de l''Orage Silencieux en portent sur eux : ils croient que ça les rend sourds au Colosse. Les épouvantails en ont avalé aussi, va savoir pourquoi.$B$BAvec ça, je te presse un disque de protection. Pas un talisman de foire. Un vrai sillon.', '', 'Retournez voir Yunnashh au Sanctuaire.', 0, 0, 0, 0, 0, 0, 0, 0, 900001, 6, 900002, 5, 0, 0, 0, 0, 0, 0, 0, 0, '', '', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900004, 0, 0, 0, 900003, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900004, 1, 'Écoute... Non, pas avec les oreilles. Avec les dents. Tu sens la vibration ? Ce disque chante sur la même fréquence que les veines du géant, mais à l''envers. Quand il frappe, le disque répond.$B$BGarde-le près du cœur. Et ne le raye pas.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900004, 1, 1, 'La résine refroidit vite, et l''obsidienne n''aime pas attendre non plus.', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900004, 900004);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900004, 900004);

-- Quête 900005 : Fréquence Pirate dans l'Orage
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900005, 2, 22, 17, 10, 0, 0, 0, 5, 4840, 8, 0, 0, 0, 0, 0, 0, 0, 0, 900111, 1, 900116, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Fréquence Pirate dans l''Orage', 'Activez les trois Balises Relais autour du bourg pour intercepter le signal du Colosse.', 'J''ai un problème, $N. Un bon problème, peut-être. Depuis que Yunnashh a pressé ton disque, je capte une deuxième fréquence, cachée sous le grondement du Colosse. Une fréquence pirate.$B$BJ''ai besoin de relais. Trois balises : une dans les Vergers Mourants, une sur le Chemin des Lanternes, une au bord du Lavoir Noir. Active-les, et je pourrai trianguler le signal.$B$BReste dans la lumière tant que tu peux. Et si tu entends ta propre voix dans le vent... ne lui réponds pas.', '', 'Retournez voir Liratsu à la Tour du Veilleur.', -900030, 1, -900031, 1, -900032, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Balise des Vergers activée', 'Balise du Chemin des Lanternes activée', 'Balise du Lavoir Noir activée', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900005, 0, 0, 0, 900004, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900005, 1, 'Ça y est. Écoute... Ce n''est pas une voix. C''est une mélodie. Brisée, rayée, incomplète, mais c''est une mélodie.$B$BLe Colosse ne vient pas pour nous écraser, $N. Il vient vers elle. Elle l''attire comme une lanterne attire les phalènes.$B$BIl faut que Noctavéda entende ça. Tout de suite.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900005, 1, 1, 'Le signal grésille encore. Il me manque des relais.', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900002, 900005);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900002, 900005);

-- Quête 900006 : La Lecture Interdite
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900006, 2, 26, 20, 10, 0, 0, 0, 6, 6760, 8, 0, 0, 0, 0, 0, 0, 0, 0, 900112, 1, 900113, 1, 900114, 1, 900115, 1, 0, 0, 0, 0, 0, 'La Lecture Interdite', 'Protégez le Sanctuaire pendant la Lecture Interdite : détruisez 8 Ombres Électriques et restez jusqu''à la fin du rituel. Parlez ensuite à Yunnashh.', 'La mélodie de Liratsu... je la connais. Elle est gravée sur un disque que nous n''avons jamais osé lire. Les anciens de Reads Records l''appelaient la Lecture Interdite.$B$BSi je la lis, le Colosse saura exactement où nous sommes. Ses ombres électriques viendront frapper aux fenêtres. Mais si je ne la lis pas, nous ne saurons jamais ce qu''il cherche.$B$BYunnashh tiendra la porte. Toi, tu tiendras les fenêtres. Dès que tu acceptes, je commence la lecture.$B$B(Si la lecture est interrompue, abandonnez la quête et reprenez-la auprès de Noctavéda.)', '', 'Parlez à Yunnashh au Sanctuaire.', 900109, 8, 900300, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 'Lecture Interdite menée à son terme', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900006, 0, 0, 0, 900005, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900006, 1, 'Tu as entendu la fin ? « ...et le géant chantera quand les trois disques seront réunis. » Trois disques maîtres. Cendre, Brume, Orage. Noctavéda croyait que ce n''était qu''une légende du label.$B$BIls existent. Et le Colosse les cherche aussi.$B$BPrends ça. Tu as gagné le droit de porter les couleurs des Sillons Sombres.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900006, 1, 1, 'Les vitres tiennent encore ? Bien. Elles en ont vu d''autres.', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900003, 900006);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900004, 900006);

-- Quête 900007 : Veines de Mousse et de Foudre
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900007, 2, 38, 33, 10, 0, 0, 0, 5, 14440, 8, 0, 0, 0, 0, 0, 0, 0, 0, 900120, 1, 900121, 1, 900122, 1, 900123, 1, 0, 0, 0, 0, 0, 'Veines de Mousse et de Foudre', 'Prenez 5 Cires Noires Résonnantes aux Golems de Cire Noire et 5 Fils de Sillon aux Spectres Acoustiques du Cloître des Sillons.', 'Le disque te protège. Maintenant, il te faut quelque chose qui frappe.$B$BLa peau du Colosse, c''est de la mousse, de la pierre et de la foudre emmêlées. Aucune lame ordinaire n''y entre. Mais au Cloître des Sillons, là où l''on pressait les premiers Disques d''Obsidienne, la cire noire a absorbé des siècles de fréquences. Les golems qui gardent les ruines en sont faits. Et les spectres acoustiques filent encore du sillon dans leurs voix.$B$BRapporte-moi 5 Cires Noires Résonnantes et 5 Fils de Sillon. J''accorderai une arme sur la vibration du géant.', '', 'Retournez voir Yunnashh au Sanctuaire.', 0, 0, 0, 0, 0, 0, 0, 0, 900003, 5, 900004, 5, 0, 0, 0, 0, 0, 0, 0, 0, '', '', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900007, 0, 0, 0, 900006, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900007, 1, 'Tends le bras. Non, ne regarde pas l''éclair, regarde la lame. Tu vois les veines bleues ? Elles battent au même rythme que celles du Colosse.$B$BQuand tu frapperas, il sentira enfin quelque chose.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900007, 1, 1, 'La forge est chaude, l''eau d''orage est tirée. Il ne manque que toi.', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900004, 900007);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900004, 900007);

-- Quête 900008 : L'Écho de Liratsu
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900008, 2, 47, 43, 41, 0, 0, 0, 5, 22090, 8, 0, 0, 0, 0, 0, 0, 0, 0, 900130, 1, 900131, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'L''Écho de Liratsu', 'Retrouvez les trois éclaireurs perdus dans la Faille des Éclairs Bleus et éliminez 6 Aberrations de Mousse-Foudre.', 'J''ai envoyé trois éclaireurs vers la Faille des Éclairs Bleus. Ils devaient suivre le faisceau violet de la tour, poser l''oreille au sol et me rapporter le pouls du géant. Le faisceau, je le tiens encore. Eux... je ne les entends plus.$B$BVa dans la Faille. Suis la lumière violette. Trouve Halric, Vesna et Tobben, et ramène-les dans le faisceau. Les aberrations de mousse rôdent autour d''eux : fais-leur comprendre que la nuit a encore des gardiens.', '', 'Retournez voir Liratsu à la Tour du Veilleur.', 900010, 1, 900011, 1, 900012, 1, 900107, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Éclaireur Halric secouru', 'Éclaireuse Vesna secourue', 'Éclaireur Tobben secouru', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900008, 0, 0, 0, 900007, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900008, 1, 'Ils sont rentrés. Tous les trois. Tobben n''arrête pas de répéter que le sol chantait sous ses pieds... la même mélodie brisée.$B$BMerci. Prends ce faisceau : c''est un éclat de la tour. Tant que tu le portes, je saurai où tu es. Et toi, tu sauras que quelqu''un veille.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900008, 1, 1, 'Je tiens le faisceau, $N. Je le tiendrai toute la nuit s''il le faut.', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900002, 900008);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900002, 900008);

-- Quête 900009 : Le Dernier Enregistrement de Noctavéda
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900009, 2, 54, 45, 41, 0, 0, 0, 6, 29160, 8, 0, 0, 0, 0, 0, 0, 0, 0, 900132, 1, 900133, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Le Dernier Enregistrement de Noctavéda', 'Réunissez le Disque de Cendre, le Disque de Brume et le Disque d''Orage, puis rapportez-les à l''Archiviste Noctavéda.', 'Trois disques maîtres. Cendre, Brume, Orage. Le dernier enregistrement des fondateurs de Reads Records, coupé en trois pour que personne ne puisse l''écouter seul.$B$BLe Disque de Cendre est resté au Cloître, entre les mains d''un gardien qui a oublié ce qu''il gardait. Le Disque de Brume dort dans le reliquaire du Cloître. Le Disque d''Orage... l''avant-garde du Colosse l''a arraché aux pieds du géant, dans la Faille.$B$BRéunis-les. Je te promets que, cette fois, nous lirons jusqu''au bout.', '', 'Retournez voir l''Archiviste Noctavéda au Sanctuaire.', 0, 0, 0, 0, 0, 0, 0, 0, 900005, 1, 900006, 1, 900007, 1, 0, 0, 0, 0, 0, 0, '', '', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900009, 0, 0, 0, 900008, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900009, 1, 'Les trois sillons s''emboîtent. Écoute... C''est la mélodie brisée, entière. Ce n''est pas une arme, $N. C''est une berceuse. Le Colosse a été endormi par elle, il y a des siècles, et il veut l''entendre une dernière fois. Pour se rendormir, ou pour tout écraser. Je ne sais pas.$B$BMonte à la tour. Liratsu, Yunnashh et moi allons y lire le disque entier. Et tu seras là quand il viendra l''écouter.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900009, 1, 1, 'Je n''ai jamais aussi peu dormi. Et je n''ai jamais aussi bien entendu.', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900003, 900009);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900003, 900009);

-- Quête 900010 : Celui qui Regarde le Bourg
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900010, 2, 80, 78, 41, 62, 5, 0, 8, 64000, 72, 0, 0, 0, 0, 0, 0, 0, 0, 900140, 1, 900141, 1, 900142, 1, 900143, 1, 0, 0, 0, 0, 0, 'Celui qui Regarde le Bourg', 'Brisez les deux Phalanges du Colosse et vainquez Vael''Korr, le Colosse aux Veines d''Orage, au fond de la Faille.', 'Liratsu : « Il arrive. Je n''ai plus besoin du récepteur pour l''entendre : il fait trembler les carreaux. »$B$BNoctavéda : « Nous allons lire le disque entier, depuis la tour. La berceuse va l''attirer jusqu''aux falaises. Ses phalanges s''y agripperont pour regarder le bourg, comme il l''a toujours fait. »$B$BYunnashh : « Et c''est là que tu frappes. Brise ses phalanges, puis frappe les veines. Rassemble les tiens, $N : seul, personne ne tient face à Vael''Korr. »$B$BQuand tout sera fini, reviens vers une fenêtre jaune. Nous serons là.', '', 'Retournez auprès de Liratsu, Noctavéda ou Yunnashh, au bourg.', 900200, 1, 900201, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Vael''Korr vaincu', 'Phalange du Colosse brisée', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900010, 0, 0, 0, 900009, 0, 0, 0);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900010, 1, 'Liratsu : « Le signal... il s''est tu. Pour la première fois depuis des années, je n''entends que la pluie. »$B$BNoctavéda : « La berceuse a été lue jusqu''au bout. Il dort, ou il est parti. Les archives ne le disent pas encore. »$B$BYunnashh : « Elles le diront. On gravera cette nuit sur un sillon neuf, et ton nom sera dedans. »$B$BChoisis, Vigile de l''Orage. Les fenêtres jaunes brillent pour toi ce soir.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900010, 1, 1, 'Liratsu : « ...ici la Vigile des Ondes. Je capte encore son pouls. Il n''est pas fini. »', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900002, 900010);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900003, 900010);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900004, 900010);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900002, 900010);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900003, 900010);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900004, 900010);

-- Quête 900011 : Contrat de la Vigile : les Vergers
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900011, 2, 22, 17, 10, 0, 0, 0, 4, 4840, 4104, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Contrat de la Vigile : les Vergers', 'Tuez 10 Loups de Statique et 6 Épouvantails Animés dans les Vergers Mourants.', 'Les loups ont recommencé à hurler sous les éclairs, et les épouvantails ont encore changé de place. La Garde paie bien ceux qui gardent le chemin ouvert.$B$BDix loups, six épouvantails. Reviens avant la relève.', '', 'Retournez voir le Veilleur Mareck.', 900100, 10, 900101, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '', '', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900011, 0, 0, 0, 900003, 0, 0, 1);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900011, 1, 'Bien. La relève passera sans lanterne de rechange, ce soir. Voilà ta paie.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900011, 1, 1, 'Le chemin est dégagé ?', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900001, 900011);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900001, 900011);

-- Quête 900012 : Contrat de la Vigile : le Cloître
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900012, 2, 40, 33, 10, 0, 0, 0, 4, 16000, 4104, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Contrat de la Vigile : le Cloître', 'Tuez 8 Spectres Acoustiques et 5 Gardiens Corrompus du Cloître.', 'Le Cloître des Sillons chante encore la nuit. Les spectres descendent jusqu''au chemin et les gardiens corrompus ont repris leurs rondes.$B$BHuit spectres, cinq gardiens. Et ne reste pas pour écouter.', '', 'Retournez voir le Veilleur Mareck.', 900103, 8, 900105, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '', '', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900012, 0, 0, 0, 900006, 0, 0, 1);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900012, 1, 'Ça passera. Ça passe toujours, au chaud. Voilà ta paie.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900012, 1, 1, 'Tu as encore leurs voix dans la tête ?', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900001, 900012);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900001, 900012);

-- Quête 900013 : Contrat de la Vigile : la Faille
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`, `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `RequiredNpcOrGo2`, `RequiredNpcOrGoCount2`, `RequiredNpcOrGo3`, `RequiredNpcOrGoCount3`, `RequiredNpcOrGo4`, `RequiredNpcOrGoCount4`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `RequiredItemId3`, `RequiredItemCount3`, `RequiredItemId4`, `RequiredItemCount4`, `RequiredItemId5`, `RequiredItemCount5`, `RequiredItemId6`, `RequiredItemCount6`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`, `VerifiedBuild`) VALUES (900013, 2, 54, 47, 41, 0, 0, 0, 4, 29160, 4104, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Contrat de la Vigile : la Faille', 'Tuez 8 Élémentaires d''Orage Primordial et 5 Avant-gardes du Colosse.', 'L''avant-garde du Colosse avance d''une pierre chaque nuit, et les élémentaires d''orage la précèdent.$B$BHuit élémentaires, cinq avant-gardes. Repousse-les dans la Faille.', '', 'Retournez voir le Veilleur Mareck.', 900106, 8, 900108, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '', '', '', '', 0);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `SpecialFlags`) VALUES (900013, 0, 0, 0, 900008, 0, 0, 1);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `RewardText`, `VerifiedBuild`) VALUES (900013, 1, 'D''une pierre. C''est tout ce qu''on demande. Voilà ta paie.', 0);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES (900013, 1, 1, 'La Faille a reculé ?', 0);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (900001, 900013);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (900001, 900013);


-- ----- Placements (creature, gameobject) -----
SET @g := (SELECT COALESCE(MAX(`guid`), 0) FROM `creature`);
-- Veilleur Mareck
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900001, 0, 1, 1, 1, ROUND(@a_bourg_x + -30, 3), ROUND(@a_bourg_y + 10, 3), ROUND(@a_bourg_z + 0, 3), 0.3, 180, 0, 0);
-- Liratsu
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900002, 0, 1, 1, 1, ROUND(@a_tour_x + 2, 3), ROUND(@a_tour_y + 2, 3), ROUND(@a_tour_z + 0, 3), 3.6, 180, 0, 0);
-- Onde
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900007, 0, 1, 1, 0, ROUND(@a_tour_x + 3.2, 3), ROUND(@a_tour_y + 0.8, 3), ROUND(@a_tour_z + 1.5, 3), 3.6, 180, 2, 1);
-- Archiviste Noctavéda
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900003, 0, 1, 1, 1, ROUND(@a_sanctuaire_x + 2, 3), ROUND(@a_sanctuaire_y + -1.5, 3), ROUND(@a_sanctuaire_z + 0, 3), 2.4, 180, 0, 0);
-- Yunnashh
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900004, 0, 1, 1, 1, ROUND(@a_sanctuaire_x + -2, 3), ROUND(@a_sanctuaire_y + 2, 3), ROUND(@a_sanctuaire_z + 0, 3), 5.5, 180, 0, 0);
-- Oswin Paratonnerre
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900005, 0, 1, 1, 1, ROUND(@a_forge_x + 1.5, 3), ROUND(@a_forge_y + 1.5, 3), ROUND(@a_forge_z + 0, 3), 3.9, 180, 0, 0);
-- Hesla
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900006, 0, 1, 1, 1, ROUND(@a_auberge_x + 1.5, 3), ROUND(@a_auberge_y + 1.5, 3), ROUND(@a_auberge_z + 0, 3), 3.9, 180, 0, 0);
-- Éclaireur Halric
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900010, 0, 1, 1, 1, ROUND(@a_faille_x + 18, 3), ROUND(@a_faille_y + 10, 3), ROUND(@a_faille_z + 0, 3), 2, 60, 0, 0);
-- Éclaireuse Vesna
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900011, 0, 1, 1, 1, ROUND(@a_faille_x + -14, 3), ROUND(@a_faille_y + 20, 3), ROUND(@a_faille_z + 0, 3), 4, 60, 0, 0);
-- Éclaireur Tobben
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900012, 0, 1, 1, 1, ROUND(@a_faille_x + 22, 3), ROUND(@a_faille_y + -16, 3), ROUND(@a_faille_z + 0, 3), 1, 60, 0, 0);
-- Vael'Korr
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900200, 0, 1, 1, 0, ROUND(@a_colosse_x + 0, 3), ROUND(@a_colosse_y + 0, 3), ROUND(@a_colosse_z + 0, 3), 3.14, 14400, 0, 0);
-- Phalange Gauche du Colosse
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900201, 0, 1, 1, 0, ROUND(@a_colosse_x + 10, 3), ROUND(@a_colosse_y + 14, 3), ROUND(@a_colosse_z + 0, 3), 3.14, 14400, 0, 0);
-- Phalange Droite du Colosse
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900202, 0, 1, 1, 0, ROUND(@a_colosse_x + 10, 3), ROUND(@a_colosse_y + -14, 3), ROUND(@a_colosse_z + 0, 3), 3.14, 14400, 0, 0);
-- Vael'Korr
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900290, 0, 1, 1, 0, ROUND(@a_mistmantle_x + 45, 3), ROUND(@a_mistmantle_y + -35, 3), ROUND(@a_mistmantle_z + 0, 3), 2.2, 60, 0, 0);
-- Loup de Statique x8 (vergers)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_vergers_x + 20.83, 3), ROUND(@a_vergers_y + -5.03, 3), ROUND(@a_vergers_z + 1, 3), 0.794, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_vergers_x + 32.5, 3), ROUND(@a_vergers_y + 19.27, 3), ROUND(@a_vergers_z + 1, 3), 1.555, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_vergers_x + 11.35, 3), ROUND(@a_vergers_y + 43.52, 3), ROUND(@a_vergers_z + 1, 3), 4.033, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_vergers_x + -29.18, 3), ROUND(@a_vergers_y + 8.85, 3), ROUND(@a_vergers_z + 1, 3), 3.11, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_vergers_x + 9.56, 3), ROUND(@a_vergers_y + -17.26, 3), ROUND(@a_vergers_z + 1, 3), 0.563, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_vergers_x + 21.61, 3), ROUND(@a_vergers_y + 2.73, 3), ROUND(@a_vergers_z + 1, 3), 1.676, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_vergers_x + 23.46, 3), ROUND(@a_vergers_y + -16.59, 3), ROUND(@a_vergers_z + 1, 3), 2.382, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_vergers_x + -0.8, 3), ROUND(@a_vergers_y + 15.15, 3), ROUND(@a_vergers_z + 1, 3), 6.23, 120, 6, 1);
-- Épouvantail Animé x6 (vergers)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900101, 0, 1, 1, 0, ROUND(@a_vergers_x + -9.04, 3), ROUND(@a_vergers_y + 9.45, 3), ROUND(@a_vergers_z + 1, 3), 0.87, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900101, 0, 1, 1, 0, ROUND(@a_vergers_x + 47.21, 3), ROUND(@a_vergers_y + -8.49, 3), ROUND(@a_vergers_z + 1, 3), 3.159, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900101, 0, 1, 1, 0, ROUND(@a_vergers_x + 43.13, 3), ROUND(@a_vergers_y + 8.43, 3), ROUND(@a_vergers_z + 1, 3), 3.483, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900101, 0, 1, 1, 0, ROUND(@a_vergers_x + 40.38, 3), ROUND(@a_vergers_y + -2.02, 3), ROUND(@a_vergers_z + 1, 3), 2.381, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900101, 0, 1, 1, 0, ROUND(@a_vergers_x + -22.04, 3), ROUND(@a_vergers_y + -0.04, 3), ROUND(@a_vergers_z + 1, 3), 4.556, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900101, 0, 1, 1, 0, ROUND(@a_vergers_x + 11.19, 3), ROUND(@a_vergers_y + 5.81, 3), ROUND(@a_vergers_z + 1, 3), 0.697, 120, 6, 1);
-- Cultiste de l'Orage Silencieux x8 (vergers)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900102, 0, 1, 1, 0, ROUND(@a_vergers_x + -40.68, 3), ROUND(@a_vergers_y + 24.7, 3), ROUND(@a_vergers_z + 1, 3), 3.632, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900102, 0, 1, 1, 0, ROUND(@a_vergers_x + -2.08, 3), ROUND(@a_vergers_y + -8.83, 3), ROUND(@a_vergers_z + 1, 3), 5.175, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900102, 0, 1, 1, 0, ROUND(@a_vergers_x + 9.45, 3), ROUND(@a_vergers_y + 40.74, 3), ROUND(@a_vergers_z + 1, 3), 3.271, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900102, 0, 1, 1, 0, ROUND(@a_vergers_x + -10, 3), ROUND(@a_vergers_y + 35.76, 3), ROUND(@a_vergers_z + 1, 3), 5.987, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900102, 0, 1, 1, 0, ROUND(@a_vergers_x + 33.17, 3), ROUND(@a_vergers_y + 22.41, 3), ROUND(@a_vergers_z + 1, 3), 5.405, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900102, 0, 1, 1, 0, ROUND(@a_vergers_x + -35.72, 3), ROUND(@a_vergers_y + 33.67, 3), ROUND(@a_vergers_z + 1, 3), 1.782, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900102, 0, 1, 1, 0, ROUND(@a_vergers_x + -45.62, 3), ROUND(@a_vergers_y + 19.91, 3), ROUND(@a_vergers_z + 1, 3), 4.309, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900102, 0, 1, 1, 0, ROUND(@a_vergers_x + 14.56, 3), ROUND(@a_vergers_y + 37.15, 3), ROUND(@a_vergers_z + 1, 3), 4.824, 120, 6, 1);
-- Loup de Statique x4 (bourg)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_bourg_x + -137.51, 3), ROUND(@a_bourg_y + 77.07, 3), ROUND(@a_bourg_z + 1, 3), 5.807, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_bourg_x + -118.88, 3), ROUND(@a_bourg_y + 96.05, 3), ROUND(@a_bourg_z + 1, 3), 3.216, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_bourg_x + -120.77, 3), ROUND(@a_bourg_y + 66.7, 3), ROUND(@a_bourg_z + 1, 3), 0.591, 120, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900100, 0, 1, 1, 0, ROUND(@a_bourg_x + -115.72, 3), ROUND(@a_bourg_y + 87.94, 3), ROUND(@a_bourg_z + 1, 3), 5.087, 120, 6, 1);
-- Ombre Électrique x5 (bourg)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900109, 0, 1, 1, 0, ROUND(@a_bourg_x + -4.54, 3), ROUND(@a_bourg_y + -101.91, 3), ROUND(@a_bourg_z + 1, 3), 4.187, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900109, 0, 1, 1, 0, ROUND(@a_bourg_x + 4.52, 3), ROUND(@a_bourg_y + -94.69, 3), ROUND(@a_bourg_z + 1, 3), 2.355, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900109, 0, 1, 1, 0, ROUND(@a_bourg_x + 2.33, 3), ROUND(@a_bourg_y + -100.84, 3), ROUND(@a_bourg_z + 1, 3), 4.339, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900109, 0, 1, 1, 0, ROUND(@a_bourg_x + 5.97, 3), ROUND(@a_bourg_y + -87.28, 3), ROUND(@a_bourg_z + 1, 3), 2.765, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900109, 0, 1, 1, 0, ROUND(@a_bourg_x + -5.75, 3), ROUND(@a_bourg_y + -91.07, 3), ROUND(@a_bourg_z + 1, 3), 5.293, 180, 6, 1);
-- Spectre Acoustique x8 (cloitre)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900103, 0, 1, 1, 0, ROUND(@a_cloitre_x + -8.05, 3), ROUND(@a_cloitre_y + -18.7, 3), ROUND(@a_cloitre_z + 1, 3), 4.298, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900103, 0, 1, 1, 0, ROUND(@a_cloitre_x + 14.49, 3), ROUND(@a_cloitre_y + 33.9, 3), ROUND(@a_cloitre_z + 1, 3), 1.449, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900103, 0, 1, 1, 0, ROUND(@a_cloitre_x + 2.38, 3), ROUND(@a_cloitre_y + 15.16, 3), ROUND(@a_cloitre_z + 1, 3), 4.612, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900103, 0, 1, 1, 0, ROUND(@a_cloitre_x + -14.16, 3), ROUND(@a_cloitre_y + -2.82, 3), ROUND(@a_cloitre_z + 1, 3), 1.344, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900103, 0, 1, 1, 0, ROUND(@a_cloitre_x + -19.74, 3), ROUND(@a_cloitre_y + 9.05, 3), ROUND(@a_cloitre_z + 1, 3), 5.263, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900103, 0, 1, 1, 0, ROUND(@a_cloitre_x + 31.07, 3), ROUND(@a_cloitre_y + 2.83, 3), ROUND(@a_cloitre_z + 1, 3), 1.733, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900103, 0, 1, 1, 0, ROUND(@a_cloitre_x + 10.58, 3), ROUND(@a_cloitre_y + -11.08, 3), ROUND(@a_cloitre_z + 1, 3), 5.088, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900103, 0, 1, 1, 0, ROUND(@a_cloitre_x + 16.58, 3), ROUND(@a_cloitre_y + -31.86, 3), ROUND(@a_cloitre_z + 1, 3), 4.679, 150, 6, 1);
-- Golem de Cire Noire x6 (cloitre)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900104, 0, 1, 1, 0, ROUND(@a_cloitre_x + 4.64, 3), ROUND(@a_cloitre_y + -2.94, 3), ROUND(@a_cloitre_z + 1, 3), 4.097, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900104, 0, 1, 1, 0, ROUND(@a_cloitre_x + 3.51, 3), ROUND(@a_cloitre_y + 41.64, 3), ROUND(@a_cloitre_z + 1, 3), 1.607, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900104, 0, 1, 1, 0, ROUND(@a_cloitre_x + -8.31, 3), ROUND(@a_cloitre_y + -17.16, 3), ROUND(@a_cloitre_z + 1, 3), 1.904, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900104, 0, 1, 1, 0, ROUND(@a_cloitre_x + -15.06, 3), ROUND(@a_cloitre_y + 25.5, 3), ROUND(@a_cloitre_z + 1, 3), 4.885, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900104, 0, 1, 1, 0, ROUND(@a_cloitre_x + 10.01, 3), ROUND(@a_cloitre_y + 19.87, 3), ROUND(@a_cloitre_z + 1, 3), 5.664, 150, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900104, 0, 1, 1, 0, ROUND(@a_cloitre_x + 6.63, 3), ROUND(@a_cloitre_y + 28.9, 3), ROUND(@a_cloitre_z + 1, 3), 5.053, 150, 6, 1);
-- Gardien Corrompu du Cloître x5 (cloitre)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900105, 0, 1, 1, 0, ROUND(@a_cloitre_x + 21.4, 3), ROUND(@a_cloitre_y + -5.84, 3), ROUND(@a_cloitre_z + 1, 3), 4.624, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900105, 0, 1, 1, 0, ROUND(@a_cloitre_x + 3.88, 3), ROUND(@a_cloitre_y + -9.02, 3), ROUND(@a_cloitre_z + 1, 3), 0.106, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900105, 0, 1, 1, 0, ROUND(@a_cloitre_x + -19.76, 3), ROUND(@a_cloitre_y + -33.56, 3), ROUND(@a_cloitre_z + 1, 3), 5.387, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900105, 0, 1, 1, 0, ROUND(@a_cloitre_x + -6.06, 3), ROUND(@a_cloitre_y + 21.93, 3), ROUND(@a_cloitre_z + 1, 3), 2.124, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900105, 0, 1, 1, 0, ROUND(@a_cloitre_x + -12.82, 3), ROUND(@a_cloitre_y + 16.78, 3), ROUND(@a_cloitre_z + 1, 3), 1.654, 180, 6, 1);
-- Élémentaire d'Orage Primordial x8 (faille)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900106, 0, 1, 1, 0, ROUND(@a_faille_x + -26.85, 3), ROUND(@a_faille_y + 3.31, 3), ROUND(@a_faille_z + 1, 3), 2.62, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900106, 0, 1, 1, 0, ROUND(@a_faille_x + -25.35, 3), ROUND(@a_faille_y + 16.19, 3), ROUND(@a_faille_z + 1, 3), 4.132, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900106, 0, 1, 1, 0, ROUND(@a_faille_x + -15.14, 3), ROUND(@a_faille_y + -17.17, 3), ROUND(@a_faille_z + 1, 3), 0.064, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900106, 0, 1, 1, 0, ROUND(@a_faille_x + -12.6, 3), ROUND(@a_faille_y + 21.28, 3), ROUND(@a_faille_z + 1, 3), 0.892, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900106, 0, 1, 1, 0, ROUND(@a_faille_x + -14.31, 3), ROUND(@a_faille_y + 36.07, 3), ROUND(@a_faille_z + 1, 3), 4.959, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900106, 0, 1, 1, 0, ROUND(@a_faille_x + -0.97, 3), ROUND(@a_faille_y + 43.99, 3), ROUND(@a_faille_z + 1, 3), 5.614, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900106, 0, 1, 1, 0, ROUND(@a_faille_x + -20.05, 3), ROUND(@a_faille_y + -35.12, 3), ROUND(@a_faille_z + 1, 3), 0.172, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900106, 0, 1, 1, 0, ROUND(@a_faille_x + -21.27, 3), ROUND(@a_faille_y + -21.74, 3), ROUND(@a_faille_z + 1, 3), 1.861, 180, 6, 1);
-- Aberration de Mousse-Foudre x8 (faille)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900107, 0, 1, 1, 0, ROUND(@a_faille_x + 21.34, 3), ROUND(@a_faille_y + -40.47, 3), ROUND(@a_faille_z + 1, 3), 6.035, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900107, 0, 1, 1, 0, ROUND(@a_faille_x + 12.45, 3), ROUND(@a_faille_y + -34.09, 3), ROUND(@a_faille_z + 1, 3), 4.425, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900107, 0, 1, 1, 0, ROUND(@a_faille_x + 38.17, 3), ROUND(@a_faille_y + 13.36, 3), ROUND(@a_faille_z + 1, 3), 0.169, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900107, 0, 1, 1, 0, ROUND(@a_faille_x + -12.61, 3), ROUND(@a_faille_y + -10.23, 3), ROUND(@a_faille_z + 1, 3), 1.995, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900107, 0, 1, 1, 0, ROUND(@a_faille_x + 48.97, 3), ROUND(@a_faille_y + -23.98, 3), ROUND(@a_faille_z + 1, 3), 2.523, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900107, 0, 1, 1, 0, ROUND(@a_faille_x + 51.58, 3), ROUND(@a_faille_y + 7.13, 3), ROUND(@a_faille_z + 1, 3), 5.106, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900107, 0, 1, 1, 0, ROUND(@a_faille_x + 34.55, 3), ROUND(@a_faille_y + 24.2, 3), ROUND(@a_faille_z + 1, 3), 4.433, 180, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900107, 0, 1, 1, 0, ROUND(@a_faille_x + 42.32, 3), ROUND(@a_faille_y + -19.35, 3), ROUND(@a_faille_z + 1, 3), 1.32, 180, 6, 1);
-- Avant-garde du Colosse x6 (faille)
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900108, 0, 1, 1, 0, ROUND(@a_faille_x + -29, 3), ROUND(@a_faille_y + -14.46, 3), ROUND(@a_faille_z + 1, 3), 2.102, 300, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900108, 0, 1, 1, 0, ROUND(@a_faille_x + -37.76, 3), ROUND(@a_faille_y + 1.17, 3), ROUND(@a_faille_z + 1, 3), 3.104, 300, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900108, 0, 1, 1, 0, ROUND(@a_faille_x + -46.76, 3), ROUND(@a_faille_y + 7.17, 3), ROUND(@a_faille_z + 1, 3), 1.662, 300, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900108, 0, 1, 1, 0, ROUND(@a_faille_x + 3.63, 3), ROUND(@a_faille_y + -26.48, 3), ROUND(@a_faille_z + 1, 3), 5.932, 300, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900108, 0, 1, 1, 0, ROUND(@a_faille_x + -18.47, 3), ROUND(@a_faille_y + 19.31, 3), ROUND(@a_faille_z + 1, 3), 4.617, 300, 6, 1);
SET @g := @g + 1;
INSERT INTO `creature` (`guid`, `id1`, `map`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES (@g, 900108, 0, 1, 1, 0, ROUND(@a_faille_x + -10.96, 3), ROUND(@a_faille_y + 28.97, 3), ROUND(@a_faille_z + 1, 3), 4.258, 300, 6, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900010, 0, 1, 1, ROUND(@a_bourg_x + 35, 3), ROUND(@a_bourg_y + 0, 3), ROUND(@a_bourg_z + 0, 3), 0, 0, 0, 0, 1, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900011, 0, 1, 1, ROUND(@a_bourg_x + -25, 3), ROUND(@a_bourg_y + -30, 3), ROUND(@a_bourg_z + 0, 3), 0, 0, 0, 0, 1, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900012, 0, 1, 1, ROUND(@a_bourg_x + 5, 3), ROUND(@a_bourg_y + -45, 3), ROUND(@a_bourg_z + 0, 3), 0, 0, 0, 0, 1, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900020, 0, 1, 1, ROUND(@a_tour_x + 3, 3), ROUND(@a_tour_y + -1.5, 3), ROUND(@a_tour_z + 0, 3), 3.6, 0, 0, 0.9738, -0.2272, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900021, 0, 1, 1, ROUND(@a_tour_x + -1.5, 3), ROUND(@a_tour_y + 3, 3), ROUND(@a_tour_z + 0, 3), 3.6, 0, 0, 0.9738, -0.2272, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900026, 0, 1, 1, ROUND(@a_sanctuaire_x + 3, 3), ROUND(@a_sanctuaire_y + 1, 3), ROUND(@a_sanctuaire_z + 0, 3), 2.4, 0, 0, 0.932, 0.3624, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900025, 0, 1, 1, ROUND(@a_sanctuaire_x + 4, 3), ROUND(@a_sanctuaire_y + 3, 3), ROUND(@a_sanctuaire_z + 0, 3), 1, 0, 0, 0.4794, 0.8776, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900025, 0, 1, 1, ROUND(@a_sanctuaire_x + -3, 3), ROUND(@a_sanctuaire_y + 4, 3), ROUND(@a_sanctuaire_z + 0, 3), 2, 0, 0, 0.8415, 0.5403, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900025, 0, 1, 1, ROUND(@a_sanctuaire_x + -4, 3), ROUND(@a_sanctuaire_y + -3, 3), ROUND(@a_sanctuaire_z + 0, 3), 4, 0, 0, 0.9093, -0.4161, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900025, 0, 1, 1, ROUND(@a_sanctuaire_x + 3, 3), ROUND(@a_sanctuaire_y + -4, 3), ROUND(@a_sanctuaire_z + 0, 3), 5, 0, 0, 0.5985, -0.8011, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900025, 0, 1, 1, ROUND(@a_sanctuaire_x + 0, 3), ROUND(@a_sanctuaire_y + 5, 3), ROUND(@a_sanctuaire_z + 0, 3), 0.5, 0, 0, 0.2474, 0.9689, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900030, 0, 1, 1, ROUND(@a_vergers_x + 8, 3), ROUND(@a_vergers_y + 8, 3), ROUND(@a_vergers_z + 0, 3), 0, 0, 0, 0, 1, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900031, 0, 1, 1, ROUND(@a_bourg_x + -125, 3), ROUND(@a_bourg_y + 82, 3), ROUND(@a_bourg_z + 8, 3), 0, 0, 0, 0, 1, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900032, 0, 1, 1, ROUND(@a_bourg_x + -70, 3), ROUND(@a_bourg_y + -60, 3), ROUND(@a_bourg_z + 0, 3), 0, 0, 0, 0, 1, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900050, 0, 1, 1, ROUND(@a_cloitre_x + 4, 3), ROUND(@a_cloitre_y + 4, 3), ROUND(@a_cloitre_z + 0, 3), 0, 0, 0, 0, 1, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900040, 0, 1, 1, ROUND(@a_vergers_x + 7.16, 3), ROUND(@a_vergers_y + -32.13, 3), ROUND(@a_vergers_z + 0, 3), 3.27, 0, 0, 0.9979, -0.0642, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900040, 0, 1, 1, ROUND(@a_vergers_x + -22.44, 3), ROUND(@a_vergers_y + 17.74, 3), ROUND(@a_vergers_z + 0, 3), 6.263, 0, 0, 0.0101, -0.9999, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900040, 0, 1, 1, ROUND(@a_vergers_x + 12.84, 3), ROUND(@a_vergers_y + 17.27, 3), ROUND(@a_vergers_z + 0, 3), 1.64, 0, 0, 0.7311, 0.6822, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900040, 0, 1, 1, ROUND(@a_vergers_x + -9.54, 3), ROUND(@a_vergers_y + 18.05, 3), ROUND(@a_vergers_z + 0, 3), 1.683, 0, 0, 0.7456, 0.6663, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900040, 0, 1, 1, ROUND(@a_vergers_x + -5.99, 3), ROUND(@a_vergers_y + 11.67, 3), ROUND(@a_vergers_z + 0, 3), 1.954, 0, 0, 0.8288, 0.5595, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900040, 0, 1, 1, ROUND(@a_vergers_x + 9.03, 3), ROUND(@a_vergers_y + 28.8, 3), ROUND(@a_vergers_z + 0, 3), 0.445, 0, 0, 0.2207, 0.9753, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900040, 0, 1, 1, ROUND(@a_vergers_x + -17.37, 3), ROUND(@a_vergers_y + -4.74, 3), ROUND(@a_vergers_z + 0, 3), 2.441, 0, 0, 0.9393, 0.3432, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900040, 0, 1, 1, ROUND(@a_vergers_x + 20.89, 3), ROUND(@a_vergers_y + 15.05, 3), ROUND(@a_vergers_z + 0, 3), 4.574, 0, 0, 0.7543, -0.6565, 60, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900060, 0, 1, 1, ROUND(@a_bourg_x + -8.16, 3), ROUND(@a_bourg_y + -19.28, 3), ROUND(@a_bourg_z + 0, 3), 4.816, 0, 0, 0.6695, -0.7428, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900060, 0, 1, 1, ROUND(@a_bourg_x + -1.29, 3), ROUND(@a_bourg_y + 20.88, 3), ROUND(@a_bourg_z + 0, 3), 3.994, 0, 0, 0.9105, -0.4134, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900060, 0, 1, 1, ROUND(@a_bourg_x + 14.53, 3), ROUND(@a_bourg_y + -15.06, 3), ROUND(@a_bourg_z + 0, 3), 3.6, 0, 0, 0.9738, -0.2272, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900060, 0, 1, 1, ROUND(@a_bourg_x + -7.69, 3), ROUND(@a_bourg_y + 4.78, 3), ROUND(@a_bourg_z + 0, 3), 6.244, 0, 0, 0.0196, -0.9998, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900060, 0, 1, 1, ROUND(@a_bourg_x + -20.37, 3), ROUND(@a_bourg_y + 6.7, 3), ROUND(@a_bourg_z + 0, 3), 1.311, 0, 0, 0.6096, 0.7927, 30, 100, 1);
INSERT INTO `gameobject` (`id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES (900060, 0, 1, 1, ROUND(@a_bourg_x + 10.4, 3), ROUND(@a_bourg_y + -6.73, 3), ROUND(@a_bourg_z + 0, 3), 2.108, 0, 0, 0.8694, 0.4941, 30, 100, 1);

-- ----- Téléports MJ et météo -----
INSERT INTO `game_tele` (`id`, `position_x`, `position_y`, `position_z`, `orientation`, `map`, `name`) VALUES (900001, ROUND(@a_bourg_x + 0, 3), ROUND(@a_bourg_y + 0, 3), ROUND(@a_bourg_z + 0, 3) + 1, @a_bourg_o, 0, 'MvBourg');
INSERT INTO `game_tele` (`id`, `position_x`, `position_y`, `position_z`, `orientation`, `map`, `name`) VALUES (900002, ROUND(@a_tour_x + 3, 3), ROUND(@a_tour_y + 0, 3), ROUND(@a_tour_z + 0, 3) + 1, @a_tour_o, 0, 'MvTour');
INSERT INTO `game_tele` (`id`, `position_x`, `position_y`, `position_z`, `orientation`, `map`, `name`) VALUES (900003, ROUND(@a_sanctuaire_x + 3, 3), ROUND(@a_sanctuaire_y + 0, 3), ROUND(@a_sanctuaire_z + 0, 3) + 1, @a_sanctuaire_o, 0, 'MvSanctuaire');
INSERT INTO `game_tele` (`id`, `position_x`, `position_y`, `position_z`, `orientation`, `map`, `name`) VALUES (900004, ROUND(@a_vergers_x + 0, 3), ROUND(@a_vergers_y + 0, 3), ROUND(@a_vergers_z + 0, 3) + 1, @a_vergers_o, 0, 'MvVergers');
INSERT INTO `game_tele` (`id`, `position_x`, `position_y`, `position_z`, `orientation`, `map`, `name`) VALUES (900005, ROUND(@a_cloitre_x + 0, 3), ROUND(@a_cloitre_y + 0, 3), ROUND(@a_cloitre_z + 0, 3) + 1, @a_cloitre_o, 0, 'MvCloitre');
INSERT INTO `game_tele` (`id`, `position_x`, `position_y`, `position_z`, `orientation`, `map`, `name`) VALUES (900006, ROUND(@a_faille_x + 0, 3), ROUND(@a_faille_y + 0, 3), ROUND(@a_faille_z + 0, 3) + 1, @a_faille_o, 0, 'MvFaille');
INSERT INTO `game_tele` (`id`, `position_x`, `position_y`, `position_z`, `orientation`, `map`, `name`) VALUES (900007, ROUND(@a_colosse_x + -40, 3), ROUND(@a_colosse_y + 0, 3), ROUND(@a_colosse_z + 0, 3) + 1, @a_colosse_o, 0, 'MvColosse');
REPLACE INTO `game_weather` (`zone`, `spring_rain_chance`, `spring_snow_chance`, `spring_storm_chance`, `summer_rain_chance`, `summer_snow_chance`, `summer_storm_chance`, `fall_rain_chance`, `fall_snow_chance`, `fall_storm_chance`, `winter_rain_chance`, `winter_snow_chance`, `winter_storm_chance`, `ScriptName`) VALUES (10, 75, 0, 0, 75, 0, 0, 75, 0, 0, 75, 0, 0, '');
REPLACE INTO `game_weather` (`zone`, `spring_rain_chance`, `spring_snow_chance`, `spring_storm_chance`, `summer_rain_chance`, `summer_snow_chance`, `summer_storm_chance`, `fall_rain_chance`, `fall_snow_chance`, `fall_storm_chance`, `winter_rain_chance`, `winter_snow_chance`, `winter_storm_chance`, `ScriptName`) VALUES (41, 75, 0, 0, 75, 0, 0, 75, 0, 0, 75, 0, 0, '');

-- ----- Version installée -----
REPLACE INTO `morrowveil_meta` (`k`, `v`) VALUES ('version', '1.0.0'), ('cap', '80'), ('installed', NOW());
COMMIT;

-- ----- Rapport -----
SELECT CONCAT('[', kind, '] ', ref, ' : ', detail) FROM mv_report ORDER BY id;
SELECT CONCAT('PNJ et monstres places : ', COUNT(*)) FROM `creature` WHERE `id1` BETWEEN 900000 AND 909999;
SELECT CONCAT('Objets de jeu places : ', COUNT(*)) FROM `gameobject` WHERE `id` BETWEEN 900000 AND 909999;
SELECT CONCAT('Quetes : ', COUNT(*), ' | Objets : ', (SELECT COUNT(*) FROM `item_template` WHERE `entry` BETWEEN 900000 AND 909999)) FROM `quest_template` WHERE `ID` BETWEEN 900000 AND 909999;
DROP TEMPORARY TABLE IF EXISTS mv_report;
