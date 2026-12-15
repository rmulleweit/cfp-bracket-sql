-- -----------------------------------------------------
-- 2. Build a team-by-game view
--    One row per team per game, FBS opponents only
-- -----------------------------------------------------

CREATE VIEW team_games AS
SELECT Week,
       HomeTeam   AS team,
       AwayTeam   AS opponent,
       HomePoints AS points_for,
       AwayPoints AS points_against
FROM games
WHERE Completed = 'true' AND AwayClassification = 'fbs'

UNION ALL

SELECT Week,
       AwayTeam,
       HomeTeam,
       AwayPoints,
       HomePoints
FROM games
WHERE Completed = 'true' AND AwayClassification = 'fbs';

-- Test the view with Miami
SELECT *
FROM team_games
WHERE team = 'Miami';
