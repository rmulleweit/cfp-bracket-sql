# 2026-27 College Football Playoff Predictions (SQL)

A SQL model that predicts College Football Playoff games using 2026 FBS regular-season data. (Updated after each round)

![Bracket](bracket_graphic.png)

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

![Query and results](prediction_query_results.png)

### Playoff team ratings

![Playoff team ratings](playoff_team_ratings.png)

**What the rating means:** each team's rating is its average scoring margin plus its strength of schedule. It works out to roughly how many points better the team is than an average FBS team. Georgia's 26.3 means Georgia would be expected to beat an average FBS team by about 26 points.

**How it picks games:** the difference between two ratings is the expected margin on a neutral field, and the home team gets 2.5 more points. For example:

- **Indiana (15.5) vs. BYU (11.2):** Indiana is 4.3 points better, which outweighs BYU's 2.5-point home edge, so the model picks the 9 seed on the road (+1.8).
- **Tennessee (13.6) vs. Iowa (13.7):** the teams are almost even, so home field decides it and Tennessee is picked by 2.4.
- **Utah** is a 2 seed but rated 6th (15.8), so the model sees them as weaker than their seed.

## Tools

SQL (SQLite), DB Browser for SQLite, CollegeFootballData.com, Canva (bracket graphic)

## Files

| File | What it does |
|---|---|
| `01_explore_data.sql` | Explores the games table and filters to FBS vs. FBS games |
| `02_team_games.sql` | Splits each game into one row per team |
| `03_team_stats.sql` | Wins, points per game, and average scoring margin |
| `04_team_sos.sql` | Strength of schedule (average opponent margin) |
| `05_team_ratings.sql` | Rating = average margin + strength of schedule (138 teams) |
| `06_bracket.sql` | The 12-team bracket with official seeds |
| `07_first_round_predictions.sql` | Predicts each first-round game, margin, and upsets |
| `08_playoff_team_ratings.sql` | Ratings for the 12 playoff teams (used for the chart) |
| `cfp_queries.sql` | All queries in one file, in order |
| `cfp_bracket.db` | The SQLite database (open in DB Browser for SQLite) |

I'll update the predictions after each round.
