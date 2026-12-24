# 2026-27 College Football Playoff Predictions (SQL)

A SQL model that predicts College Football Playoff games using 2026 FBS regular-season data. (Updated after each round)

## Quarterfinal picks (neutral site)

![Quarterfinal bracket](quarterfinal_bracket.png)

After the first round, the four playoff games were added to the data, so every rating updated automatically through the chain of views. Quarterfinals are at neutral sites, so there is no home-field adjustment.

| Matchup | Pick | Margin |
|---|---|---|
| 8 BYU vs. 1 Georgia | Georgia | 14.2 |
| 7 Miami vs. 2 Utah | Miami | 5.1 (lower seed) |
| 11 Iowa vs. 3 Notre Dame | Notre Dame | 10.2 |
| 5 Texas vs. 4 Wake Forest | Wake Forest | 0.7 |

![Quarterfinal query and results](quarterfinal_query_results.png)

## How it works
1. **team_games**: one row per team per game (FBS vs. FBS only)
2. **team_stats**: wins, points per game, and average scoring margin
3. **team_sos**: strength of schedule, the average margin of each team's opponents
4. **team_ratings**: rating = average margin + strength of schedule
5. **Prediction**: higher seed's rating - lower seed's rating + 2.5 (home field)

## First-round results: 2 of 4 correct
| Matchup | Pick | Predicted margin | Final | Result |
|---|---|---|---|---|
| 12 Boise State at 5 Texas | Texas | 10.7 | Texas 44, Boise State 18 | ✅ Correct |
| 11 Iowa at 6 Tennessee | Tennessee | 2.4 | Iowa 25, Tennessee 24 | ❌ Miss |
| 10 Texas Tech at 7 Miami | Miami | 10.5 | Miami 35, Texas Tech 33 (2OT) | ✅ Correct |
| 9 Indiana at 8 BYU | Indiana | 1.8 (UPSET) | BYU 31, Indiana 21 | ❌ Miss |

The two misses were the two closest picks (under 3 points), which the model treats as near coin flips. Both confident picks (10+ points) were correct.

### First-round predictions
![First-round bracket](bracket_graphic.png)

![Query and results](prediction_query_results.png)

### Playoff team ratings

![Playoff team ratings](playoff_team_ratings.png)

**What the rating means:** each team's rating is its average scoring margin plus its strength of schedule. It works out to roughly how many points better the team is than an average FBS team. Georgia's 26.3 means Georgia would be expected to beat an average FBS team by about 26 points.

**How it picks games:** the difference between two ratings is the expected margin on a neutral field, and the home team gets 2.5 more points. For example:

- **Indiana (15.5) vs. BYU (11.2):** Indiana is 4.3 points better, which outweighs BYU's 2.5-point home edge, so the model picks the 9 seed on the road (+1.8).
- **Tennessee (13.6) vs. Iowa (13.7):** the teams are almost even, so home field decides it and Tennessee is picked by 2.4.
- **Utah** is a 2 seed but rated 6th (15.8), so the model sees them as weaker than their seed.

## How the predictions work

Each game is predicted with one formula:

**Predicted margin = home team rating − road team rating + 2.5**

1. **Look up both ratings.** A rating is a team's average scoring margin plus its strength of schedule, so it estimates how many points better the team is than an average FBS team.
2. **Subtract.** The difference between two ratings is how much one team should beat the other on a neutral field.
3. **Add home field.** In the first round the higher seed hosts, so the home team gets +2.5 points, a common estimate of home-field advantage in college football.
4. **Pick the winner.** If the result is positive, the home team is picked. If it's negative, the road team is picked and the game is marked as an UPSET.
5. **Report the margin.** The absolute value of the result is the projected margin of victory, so it always shows how much the winner should win by.

**Worked example: 9 Indiana at 8 BYU**
- BYU (home): 11.2
- Indiana (road): 15.5
- 11.2 − 15.5 + 2.5 = **−1.8** → negative, so Indiana is picked by 1.8 (UPSET)

**After the first round,** the quarterfinals, semifinals, and title game are played at neutral sites, so the 2.5 home-field points are dropped and the margin is just the rating difference.

**What the margin means:** it's the average expected result, not an exact score. A pick under 3 points is close to a coin flip; a pick over 10 points is a confident one.

**What the model doesn't include:** injuries, opt-outs, weather, coaching changes, or betting lines. It only knows game results: the regular season plus each completed playoff round.

## Why SQL instead of Python or R

- **The data is already a table.** Game results are rows and columns, and the whole model is filtering, joining, and averaging those rows, which is exactly what SQL is built for.
- **Each step is easy to check.** Building the model as a chain of views (`team_games` → `team_stats` → `team_sos` → `team_ratings`) means anyone can open any step and see exactly how a number was calculated.
- **Anyone can rerun it.** The full project is one SQLite file plus the query files. Open `cfp_bracket.db` in DB Browser for SQLite and the results reproduce with no setup or packages.
- **It's how teams store data.** Front offices keep game and player data in SQL databases, so querying and transforming data in SQL is a core skill for baseball and sports analytics roles.
- **The math is simple on purpose.** The ratings only need averages and subtraction, so SQL handles everything without a statistics library.

**How Python or R could build on this:** the SQL handles all of the data work, so it could serve as the base for more advanced tools later, like simulating the bracket thousands of times to estimate each team's chances of winning the title.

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
| `09_first_round_results.sql` | Records first-round scores and checks each pick |
| `10_add_first_round_games.sql` | Adds playoff games to the data so ratings update |
| `11_quarterfinal_predictions.sql` | Predicts each quarterfinal at a neutral site |
| `cfp_queries.sql` | All queries in one file, in order |
| `cfp_bracket.db` | The SQLite database (open in DB Browser for SQLite) |

I'll update the predictions after each round.
