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
