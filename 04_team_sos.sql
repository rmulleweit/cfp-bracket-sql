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
