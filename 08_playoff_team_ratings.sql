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
