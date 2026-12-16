-- Morrowveil : copie des textes vers les tables *_locale (frFR). OPTIONNEL. Fichier GÉNÉRÉ.
-- Les textes de base sont déjà en français : ces lignes ne servent que si tu veux garder
-- des tables *_locale complètes (outils, traductions futures).
SET NAMES utf8mb4;
START TRANSACTION;
DELETE FROM `creature_template_locale` WHERE `entry` BETWEEN 900000 AND 909999 AND `locale` = 'frFR';
INSERT INTO `creature_template_locale` (`entry`, `locale`, `Name`, `Title`) SELECT `entry`, 'frFR', `name`, `subname` FROM `creature_template` WHERE `entry` BETWEEN 900000 AND 909999;
DELETE FROM `quest_template_locale` WHERE `ID` BETWEEN 900000 AND 909999 AND `locale` = 'frFR';
INSERT INTO `quest_template_locale` (`ID`, `locale`, `Title`, `Details`, `Objectives`, `EndText`, `CompletedText`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4`) SELECT `ID`, 'frFR', `LogTitle`, `QuestDescription`, `LogDescription`, `AreaDescription`, `QuestCompletionLog`, `ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4` FROM `quest_template` WHERE `ID` BETWEEN 900000 AND 909999;
DELETE FROM `quest_offer_reward_locale` WHERE `ID` BETWEEN 900000 AND 909999 AND `locale` = 'frFR';
INSERT INTO `quest_offer_reward_locale` (`ID`, `locale`, `RewardText`) SELECT `ID`, 'frFR', `RewardText` FROM `quest_offer_reward` WHERE `ID` BETWEEN 900000 AND 909999;
DELETE FROM `quest_request_items_locale` WHERE `ID` BETWEEN 900000 AND 909999 AND `locale` = 'frFR';
INSERT INTO `quest_request_items_locale` (`ID`, `locale`, `CompletionText`) SELECT `ID`, 'frFR', `CompletionText` FROM `quest_request_items` WHERE `ID` BETWEEN 900000 AND 909999;
DELETE FROM `item_template_locale` WHERE `ID` BETWEEN 900000 AND 909999 AND `locale` = 'frFR';
INSERT INTO `item_template_locale` (`ID`, `locale`, `Name`, `Description`) SELECT `entry`, 'frFR', `name`, `description` FROM `item_template` WHERE `entry` BETWEEN 900000 AND 909999;
DELETE FROM `gameobject_template_locale` WHERE `entry` BETWEEN 900000 AND 909999 AND `locale` = 'frFR';
INSERT INTO `gameobject_template_locale` (`entry`, `locale`, `name`, `castBarCaption`) SELECT `entry`, 'frFR', `name`, `castBarCaption` FROM `gameobject_template` WHERE `entry` BETWEEN 900000 AND 909999;
COMMIT;
SELECT 'Textes frFR copies dans les tables *_locale.';
