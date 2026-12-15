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
