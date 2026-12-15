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
