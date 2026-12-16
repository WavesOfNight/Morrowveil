-- Morrowveil : désinstallation complète (acore_world). Fichier GÉNÉRÉ.
-- Les progressions de quêtes des personnages (acore_characters) ne sont pas modifiées.
SET NAMES utf8mb4;
START TRANSACTION;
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
REPLACE INTO `game_weather` (`zone`, `spring_rain_chance`, `spring_snow_chance`, `spring_storm_chance`, `summer_rain_chance`, `summer_snow_chance`, `summer_storm_chance`, `fall_rain_chance`, `fall_snow_chance`, `fall_storm_chance`, `winter_rain_chance`, `winter_snow_chance`, `winter_storm_chance`, `ScriptName`) VALUES (10, 15, 0, 0, 15, 0, 0, 20, 0, 0, 15, 0, 0, '');
REPLACE INTO `game_weather` (`zone`, `spring_rain_chance`, `spring_snow_chance`, `spring_storm_chance`, `summer_rain_chance`, `summer_snow_chance`, `summer_storm_chance`, `fall_rain_chance`, `fall_snow_chance`, `fall_storm_chance`, `winter_rain_chance`, `winter_snow_chance`, `winter_storm_chance`, `ScriptName`) VALUES (41, 15, 0, 0, 5, 0, 0, 15, 0, 0, 15, 0, 0, '');
COMMIT;
DROP TABLE IF EXISTS `morrowveil_meta`;
DROP TABLE IF EXISTS `mv_voix`;   -- codes de la voix de proximité (créée par le script Lua)
SELECT 'Morrowveil desinstalle.';
