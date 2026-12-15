# 2026-27 College Football Playoff Predictions (SQL)

A SQL model that predicts College Football Playoff games using 2026 FBS regular-season data. (I will update the predictions after each round)

![Bracket](bracket.png)

## How it works
1. **team_games**: one row per team per game (FBS vs. FBS only)
2. **team_stats**: wins, points per game, and average scoring margin
3. **team_sos**: strength of schedule, the average margin of each team's opponents
4. **team_ratings**: rating = average margin + strength of schedule
5. **Prediction**: higher seed's rating - lower seed's rating + 2.5 (home field)

## First-round picks
| Matchup | Pick | Margin |
|---|---|---|
| 12 Boise State at 5 Texas | Texas | 10.7 |
| 11 Iowa at 6 Tennessee | Tennessee | 2.4 |
| 10 Texas Tech at 7 Miami | Miami | 10.5 |
| 9 Indiana at 8 BYU | Indiana | 1.8 (UPSET) |

![Query and results](query_results.png)

## Tools
SQL (SQLite), DB Browser for SQLite, CollegeFootballData.com

## Files
- `cfp_queries.sql`: all queries, commented step by step
- `cfp_bracket.db`: the SQLite database

I'll update the predictions after each round.
