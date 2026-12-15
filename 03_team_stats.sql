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
