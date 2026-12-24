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
