# Transfermarkt Football Database

A relational MySQL database project built from the public [Transfermarkt](https://www.transfermarkt.com/) football dataset. The project creates a fully structured schema (`transfermarkt_db`) covering players, clubs, competitions, national teams, match results, in-game events, squad lineups, transfer history, and market valuations. It includes shell scripts to automate CSV ingestion in the correct dependency order, and utility scripts that were used during development to inspect and validate the raw CSV data.

---

## Schema

The database contains **12 tables** defined in `crea_taules.sql`. Relationships between tables are logical (shared key columns); no explicit `FOREIGN KEY` constraints are declared in the DDL.

| Table               | Description                                        | Key columns                                                                                                                  |
| ------------------- | -------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `countries`         | Master list of countries                           | `country_id`, `country_name`, `confederation`                                                                                |
| `competitions`      | Football leagues and cups                          | `competition_id`, `country_id`, `type`, `sub_type`                                                                           |
| `national_teams`    | International national teams                       | `national_team_id`, `country_id`, `total_market_value`, `fifa_ranking`                                                       |
| `clubs`             | Professional football clubs                        | `club_id`, `domestic_competition_id`, `stadium_name`, `total_market_value`                                                   |
| `players`           | Player profiles                                    | `player_id`, `current_club_id`, `current_national_team_id`, `position`, `market_value_in_eur`, `highest_market_value_in_eur` |
| `games`             | Match records                                      | `game_id`, `competition_id`, `home_club_id`, `away_club_id`, `home_club_goals`, `away_club_goals`, `attendance`              |
| `club_games`        | Per-club view of each match                        | `game_id`, `club_id`, `opponent_id`, `hosting`, `is_win`                                                                     |
| `appearances`       | Player statistics per match                        | `appearance_id`, `game_id`, `player_id`, `goals`, `assists`, `minutes_played`, `yellow_cards`, `red_cards`                   |
| `game_events`       | In-game events (goals, cards, substitutions, etc.) | `game_event_id`, `game_id`, `minute`, `type`, `player_id`, `player_in_id`, `player_assist_id`                                |
| `game_lineups`      | Starting and substitute lineups                    | `game_lineups_id`, `game_id`, `player_id`, `club_id`, `position`, `number`, `team_captain`                                   |
| `player_valuations` | Market value history over time                     | `player_id`, `date`, `market_value_in_eur`, `current_club_id`                                                                |
| `transfers`         | Transfer records between clubs                     | `player_id`, `transfer_date`, `from_club_id`, `to_club_id`, `transfer_fee`, `market_value_in_eur`                            |

### Logical relationships

- `competitions.country_id` → `countries`
- `national_teams.country_id` → `countries`
- `clubs.domestic_competition_id` → `competitions`
- `players.current_club_id` → `clubs`; `players.current_national_team_id` → `national_teams`
- `games.competition_id` → `competitions`; `games.home_club_id` / `away_club_id` → `clubs`
- `club_games.game_id` → `games`; `club_games.club_id` → `clubs`
- `appearances`, `game_events`, `game_lineups` → `games` and `players`
- `player_valuations.player_id` → `players`
- `transfers.player_id` → `players`; `transfers.from_club_id` / `to_club_id` → `clubs`

---

## Data files

> **Note:** Because of GitHub's per-file size limits, the dataset CSV files and the full SQL dump are **not** included in this repository — they are excluded via [`.gitignore`](./.gitignore). To populate the database you must obtain the source data separately.

Download the public **Transfermarkt** football dataset (for example, the _player-scores_ dataset on [Kaggle](https://www.kaggle.com/datasets/davidcariboo/player-scores)) and place the following CSV files (one per table) in the project root:

```
countries.csv  competitions.csv  national_teams.csv  clubs.csv
players.csv    games.csv         club_games.csv      appearances.csv
game_events.csv  game_lineups.csv  player_valuations.csv  transfers.csv
```

(The project was originally built with a full SQL dump, `copia_transfermarkt_completa.sql`, which is likewise excluded from the repository due to its size.)

---

## Setup and usage

### Requirements

- MySQL 8.x (or MariaDB compatible)
- Bash (Linux / macOS / WSL on Windows)
- The MySQL server must allow local file loading (`local_infile`)

### 1. Create the schema

Run the DDL script to create the `transfermarkt_db` database and all 12 tables:

```bash
mysql -u root -p < crea_taules.sql
```

This script also executes `SET GLOBAL local_infile = 1;` so that the CSV import step works correctly. No manual server configuration is needed if you run this step first.

### 2. Import the CSV data

Run the import script to load all 12 CSV files into the database:

```bash
bash importar_definitiu.sh
```

The script:

- Prompts for the MySQL root password once at startup.
- Calls `mysqlimport --local` for each CSV file, using comma as the field delimiter and `"` as the optional quote character, skipping the header row.
- Processes files in dependency order (master tables first, then dependent tables): `countries` → `competitions` → `national_teams` → `clubs` → `players` → `games` → `club_games` → `appearances` → `game_events` → `game_lineups` → `player_valuations` → `transfers`.
- Reports success or failure for each file and skips any file not found in the current directory.

> The CSV files must be in the **same directory** from which you run the script.

### Alternative: restore from the full SQL dump

If you have the full SQL dump (`copia_transfermarkt_completa.sql` — not included in this repository, see above), you can restore the entire database directly:

```bash
mysql -u root -p < copia_transfermarkt_completa.sql
```

---

## Developer utility scripts

### `attr.sh` — Column type inference

Iterates over every CSV file in the folder. For each file it reads the header row and the first data row, then infers a likely SQL data type for each column (DATE, INT, DECIMAL, or VARCHAR) based on the format of the sample value. Prints a colour-coded summary to the terminal showing each column name, its inferred type, and the example value. Useful for cross-checking column types against the schema during development.

```bash
bash attr.sh
```

### `analitzar_deps.sh` — Dependency analysis

Reads the header row of every CSV file and scans for column names that follow Transfermarkt's foreign-key naming patterns (`country_id`, `competition_id`, `club_id`, `player_id`). For each file it reports which master tables it references, effectively reconstructing the import dependency graph. Tables with no detected foreign-key columns are flagged as master tables. The script ends by reminding you to import master tables before dependent ones.

```bash
bash analitzar_deps.sh
```

---

## Authors

Adrià Suárez Batllori ([@HadriX5](https://github.com/HadriX5)).
