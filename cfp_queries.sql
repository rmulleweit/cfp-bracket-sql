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

-- -----------------------------------------------------
-- 9. First-round results: how did the picks do?
-- -----------------------------------------------------

CREATE TABLE first_round_results (
    home_team   TEXT,
    home_points INTEGER,
    away_team   TEXT,
    away_points INTEGER
);

INSERT INTO first_round_results (home_team, home_points, away_team, away_points) VALUES
    ('BYU', 31, 'Indiana', 21),
    ('Tennessee', 24, 'Iowa', 25),
    ('Texas', 44, 'Boise State', 18),
    ('Miami', 35, 'Texas Tech', 33);

-- Compare each prediction to what actually happened
SELECT f.home_team,
       f.away_team,
       ROUND(rh.rating - ra.rating + 2.5, 1) AS predicted_margin,
       f.home_points - f.away_points AS actual_margin,
       CASE WHEN (rh.rating - ra.rating + 2.5 > 0) = (f.home_points > f.away_points)
            THEN 'Correct' ELSE 'Miss' END AS result
FROM first_round_results AS f
JOIN team_ratings AS rh ON rh.team = f.home_team
JOIN team_ratings AS ra ON ra.team = f.away_team;

-- -----------------------------------------------------
-- 10. Add first-round playoff games to the ratings
--     Every view builds on games, so all ratings update automatically
-- -----------------------------------------------------

-- Clear any playoff games first so this step can be rerun safely
DELETE FROM games WHERE SeasonType = 'postseason';

INSERT INTO games (Season, Week, SeasonType, Completed, NeutralSite,
                   HomeTeam, HomeClassification, HomePoints,
                   AwayTeam, AwayClassification, AwayPoints)
VALUES
    (2026, 1, 'postseason', 'true', 'false', 'BYU', 'fbs', 31, 'Indiana', 'fbs', 21),
    (2026, 1, 'postseason', 'true', 'false', 'Tennessee', 'fbs', 24, 'Iowa', 'fbs', 25),
    (2026, 1, 'postseason', 'true', 'false', 'Texas', 'fbs', 44, 'Boise State', 'fbs', 18),
    (2026, 1, 'postseason', 'true', 'false', 'Miami', 'fbs', 35, 'Texas Tech', 'fbs', 33);

-- Check that exactly 4 playoff games were added
SELECT COUNT(*) FROM games WHERE SeasonType = 'postseason';

-- Updated ratings for the 8 teams still alive
SELECT b.seed, b.team, r.rating
FROM bracket AS b
JOIN team_ratings AS r ON r.team = b.team
WHERE b.team NOT IN (
    SELECT CASE WHEN home_points > away_points THEN away_team ELSE home_team END
    FROM first_round_results
)
ORDER BY r.rating DESC;

-- -----------------------------------------------------
-- 11. Quarterfinal predictions
--     Neutral site (no home field)
--     Top seeds play the first-round winner where seeds add up to 9
-- -----------------------------------------------------

SELECT top.seed AS top_seed,
       top.team AS top_team,
       CASE WHEN f.home_points > f.away_points
            THEN f.home_team ELSE f.away_team END AS opponent,
       ROUND(ABS(rt.rating - ro.rating), 1) AS win_margin,
       CASE WHEN rt.rating > ro.rating
            THEN top.team
            ELSE ro.team END AS predicted_winner,
       CASE WHEN rt.rating > ro.rating
            THEN ''
            ELSE 'UPSET' END AS upset
FROM bracket AS top
JOIN bracket AS host
  ON top.seed + host.seed = 9
JOIN first_round_results AS f
  ON f.home_team = host.team
JOIN team_ratings AS rt
  ON rt.team = top.team
JOIN team_ratings AS ro
  ON ro.team = CASE WHEN f.home_points > f.away_points
                    THEN f.home_team ELSE f.away_team END
WHERE top.seed BETWEEN 1 AND 4
ORDER BY top.seed;
