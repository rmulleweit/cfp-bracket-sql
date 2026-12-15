-- =====================================================
-- College Football Playoff Bracket Prediction (SQL)
-- Ryan Ulleweit, December 2026
-- Data: CollegeFootballData.com, 2026 regular season
-- =====================================================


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


-- -----------------------------------------------------
-- 3. Team stats: record, scoring, and average margin
-- -----------------------------------------------------

-- Top 25 teams by average scoring margin
SELECT team,
       COUNT(*) AS games,
       SUM(CASE WHEN points_for > points_against THEN 1 ELSE 0 END) AS wins,
       ROUND(AVG(points_for), 1) AS ppg,
       ROUND(AVG(points_against), 1) AS opp_ppg,
       ROUND(AVG(points_for - points_against), 1) AS avg_margin
FROM team_games
GROUP BY team
ORDER BY avg_margin DESC
LIMIT 25;

-- Save team stats as a reusable view
CREATE VIEW team_stats AS
SELECT team,
       COUNT(*) AS games,
       SUM(CASE WHEN points_for > points_against THEN 1 ELSE 0 END) AS wins,
       ROUND(AVG(points_for), 1) AS ppg,
       ROUND(AVG(points_against), 1) AS opp_ppg,
       ROUND(AVG(points_for - points_against), 1) AS avg_margin
FROM team_games
GROUP BY team;

-- -----------------------------------------------------
-- 4. Strength of schedule (average opponent margin)
-- -----------------------------------------------------

CREATE VIEW team_sos AS
SELECT tg.team,
       ROUND(AVG(opp.avg_margin), 1) AS sos
FROM team_games AS tg
JOIN team_stats AS opp
  ON tg.opponent = opp.team
GROUP BY tg.team;


-- -----------------------------------------------------
-- 5. Final ratings: average margin + strength of schedule
-- -----------------------------------------------------

CREATE VIEW team_ratings AS
SELECT s.team,
       s.wins,
       s.games,
       s.avg_margin,
       o.sos,
       ROUND(s.avg_margin + o.sos, 1) AS rating
FROM team_stats AS s
JOIN team_sos AS o
  ON s.team = o.team;

-- Top 25 teams by rating
SELECT *
FROM team_ratings
ORDER BY rating DESC
LIMIT 25;

-- Count how many teams were rated (138)
SELECT COUNT(*) FROM team_ratings;


-- -----------------------------------------------------
-- 6. 2026-27 CFP bracket (official seeds)
-- -----------------------------------------------------

CREATE TABLE bracket (
    seed INTEGER,
    team TEXT
);

INSERT INTO bracket (seed, team) VALUES
    (1, 'Georgia'),
    (2, 'Utah'),
    (3, 'Notre Dame'),
    (4, 'Wake Forest'),
    (5, 'Texas'),
    (6, 'Tennessee'),
    (7, 'Miami'),
    (8, 'BYU'),
    (9, 'Indiana'),
    (10, 'Texas Tech'),
    (11, 'Iowa'),
    (12, 'Boise State');


-- -----------------------------------------------------
-- 7. First-round predictions
--    Higher seed hosts (+2.5 home field)
--    First-round seeds always add up to 17
-- -----------------------------------------------------

SELECT hi.seed AS home_seed,
       hi.team AS home_team,
       lo.seed AS away_seed,
       lo.team AS away_team,
       ROUND(ABS(rh.rating - rl.rating + 2.5), 1) AS win_margin,
       CASE WHEN rh.rating - rl.rating + 2.5 > 0
            THEN hi.team ELSE lo.team END AS predicted_winner,
       CASE WHEN rh.rating - rl.rating + 2.5 > 0
            THEN ''
            ELSE 'UPSET' END AS upset
FROM bracket AS hi
JOIN bracket AS lo
  ON hi.seed + lo.seed = 17
JOIN team_ratings AS rh ON rh.team = hi.team
JOIN team_ratings AS rl ON rl.team = lo.team
WHERE hi.seed BETWEEN 5 AND 8
ORDER BY hi.seed;


-- -----------------------------------------------------
-- 8. Ratings for the 12 playoff teams (used for the bar chart)
-- -----------------------------------------------------

SELECT b.seed,
       b.team,
       r.rating
FROM bracket AS b
JOIN team_ratings AS r
  ON r.team = b.team
ORDER BY r.rating DESC;
