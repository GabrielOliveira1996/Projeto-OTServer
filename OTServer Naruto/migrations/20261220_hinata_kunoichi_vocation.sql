-- Run once with the server stopped and after backing up the database.
-- Do not run this migration more than once.
START TRANSACTION;

UPDATE `players`
SET `vocation` = `vocation` + 1
WHERE `vocation` BETWEEN 42 AND 102;

-- These storages hold vocation IDs to restore after temporary forms.
UPDATE `player_storage`
SET `value` = CAST(`value` AS SIGNED) + 1
WHERE `key` BETWEEN 8152 AND 8165
  AND CAST(`value` AS SIGNED) BETWEEN 42 AND 102;

COMMIT;
