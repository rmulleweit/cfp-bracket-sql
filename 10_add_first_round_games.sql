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
