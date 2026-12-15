-- -----------------------------------------------------
-- 1. Explore the data
-- -----------------------------------------------------

-- See every column name and type in the games table
PRAGMA table_info(games);

-- Preview the key columns
SELECT Week, HomeTeam, HomePoints, AwayTeam, AwayPoints
FROM games
LIMIT 10;

-- All of Miami's games in week order
SELECT Week, HomeTeam, HomePoints, AwayTeam, AwayPoints
FROM games
WHERE HomeTeam = 'Miami' OR AwayTeam = 'Miami'
ORDER BY Week;

-- Count games that have been played
SELECT COUNT(*)
FROM games
WHERE Completed = 'true';

-- Top 10 home scores (shows FCS blowouts inflating results)
SELECT Week, HomeTeam, HomePoints, AwayTeam, AwayPoints
FROM games
ORDER BY HomePoints DESC
LIMIT 10;

-- Check classification labels for home and away teams
SELECT DISTINCT HomeClassification
FROM games;

SELECT DISTINCT AwayClassification
FROM games;

-- Count completed FBS vs FBS games
SELECT COUNT(*)
FROM games
WHERE Completed = 'true'
  AND AwayClassification = 'fbs';
