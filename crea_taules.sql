CREATE DATABASE IF NOT EXISTS transfermarkt_db;
USE transfermarkt_db;

-- Desactivem la revisió de claus foranes temporalment per si hem de sobreescriure
SET FOREIGN_KEY_CHECKS = 0;

-- Esborrem per començar nets
DROP TABLE IF EXISTS appearances, club_games, clubs, competitions, countries, game_events, game_lineups, games, national_teams, players, player_valuations, transfers;

-- 1. PAÏSOS
CREATE TABLE countries (
    country_id INT PRIMARY KEY,
    country_name VARCHAR(255),
    country_code VARCHAR(100),
    confederation VARCHAR(100),
    total_clubs INT,
    total_players INT,
    average_age DECIMAL(5,2),
    url VARCHAR(500)
);

-- 2. COMPETICIONS
CREATE TABLE competitions (
    competition_id VARCHAR(50) PRIMARY KEY,
    competition_code VARCHAR(255),
    name VARCHAR(255),
    sub_type VARCHAR(100),
    type VARCHAR(100),
    country_id INT,
    country_name VARCHAR(255),
    domestic_league_code VARCHAR(50),
    confederation VARCHAR(100),
    total_clubs INT,
    url VARCHAR(500)
);

-- 3. SELECCIONS NACIONALS
CREATE TABLE national_teams (
    national_team_id INT PRIMARY KEY,
    name VARCHAR(255),
    team_code VARCHAR(255),
    country_id INT,
    country_name VARCHAR(255),
    country_code VARCHAR(50),
    confederation VARCHAR(100),
    team_image_url VARCHAR(500),
    squad_size INT,
    average_age DECIMAL(5,2),
    foreigners_number INT,
    foreigners_percentage DECIMAL(5,2),
    total_market_value BIGINT,
    coach_name VARCHAR(255),
    fifa_ranking INT,
    last_season INT,
    url VARCHAR(500)
);

-- 4. CLUBS
CREATE TABLE clubs (
    club_id INT PRIMARY KEY,
    club_code VARCHAR(255),
    name VARCHAR(255),
    domestic_competition_id VARCHAR(50),
    total_market_value BIGINT,
    squad_size INT,
    average_age DECIMAL(5,2),
    foreigners_number INT,
    foreigners_percentage DECIMAL(5,2),
    national_team_players INT,
    stadium_name VARCHAR(255),
    stadium_seats INT,
    net_transfer_record VARCHAR(100),
    coach_name VARCHAR(255),
    last_season INT,
    filename VARCHAR(500),
    url VARCHAR(500)
);

-- 5. JUGADORS
CREATE TABLE players (
    player_id INT PRIMARY KEY,
    first_name VARCHAR(255),
    last_name VARCHAR(255),
    name VARCHAR(255),
    last_season INT,
    current_club_id INT,
    player_code VARCHAR(255),
    country_of_birth VARCHAR(255),
    city_of_birth VARCHAR(255),
    country_of_citizenship VARCHAR(255),
    date_of_birth DATETIME,
    sub_position VARCHAR(100),
    position VARCHAR(100),
    foot VARCHAR(50),
    height_in_cm INT,
    contract_expiration_date DATETIME,
    agent_name VARCHAR(255),
    image_url VARCHAR(500),
    international_caps INT,
    international_goals INT,
    current_national_team_id INT,
    url VARCHAR(500),
    current_club_domestic_competition_id VARCHAR(50),
    current_club_name VARCHAR(255),
    market_value_in_eur BIGINT,
    highest_market_value_in_eur BIGINT
);

-- 6. PARTITS (GAMES)
CREATE TABLE games (
    game_id INT PRIMARY KEY,
    competition_id VARCHAR(50),
    season INT,
    round VARCHAR(100),
    date DATE,
    home_club_id INT,
    away_club_id INT,
    home_club_goals INT,
    away_club_goals INT,
    home_club_position INT,
    away_club_position INT,
    home_club_manager_name VARCHAR(255),
    away_club_manager_name VARCHAR(255),
    stadium VARCHAR(255),
    attendance INT,
    referee VARCHAR(255),
    url VARCHAR(500),
    home_club_formation VARCHAR(100),
    away_club_formation VARCHAR(100),
    home_club_name VARCHAR(255),
    away_club_name VARCHAR(255),
    aggregate VARCHAR(50),
    competition_type VARCHAR(100)
);

-- 7. CLUB GAMES
CREATE TABLE club_games (
    game_id INT,
    club_id INT,
    own_goals INT,
    own_position INT,
    own_manager_name VARCHAR(255),
    opponent_id INT,
    opponent_goals INT,
    opponent_position INT,
    opponent_manager_name VARCHAR(255),
    hosting VARCHAR(50),
    is_win INT
);

-- 8. APPEARANCES (Aparicions)
CREATE TABLE appearances (
    appearance_id VARCHAR(100) PRIMARY KEY,
    game_id INT,
    player_id INT,
    player_club_id INT,
    player_current_club_id INT,
    date DATE,
    player_name VARCHAR(255),
    competition_id VARCHAR(50),
    yellow_cards INT,
    red_cards INT,
    goals INT,
    assists INT,
    minutes_played INT
);

-- 9. GAME EVENTS (Esdeveniments dels partits)
CREATE TABLE game_events (
    game_event_id VARCHAR(100) PRIMARY KEY,
    date DATE,
    game_id INT,
    minute INT,
    type VARCHAR(100),
    club_id INT,
    club_name VARCHAR(255),
    player_id INT,
    description VARCHAR(500),
    player_in_id INT,
    player_assist_id INT
);

-- 10. GAME LINEUPS (Alineacions)
CREATE TABLE game_lineups (
    game_lineups_id VARCHAR(100) PRIMARY KEY,
    date DATE,
    game_id INT,
    player_id INT,
    club_id INT,
    player_name VARCHAR(255),
    type VARCHAR(100),
    position VARCHAR(100),
    number INT,
    team_captain INT
);

-- 11. PLAYER VALUATIONS (Valoracions)
CREATE TABLE player_valuations (
    player_id INT,
    date DATE,
    market_value_in_eur BIGINT,
    current_club_name VARCHAR(255),
    current_club_id INT,
    player_club_domestic_competition_id VARCHAR(50)
);

-- 12. TRANSFERS (Traspassos)
CREATE TABLE transfers (
    player_id INT,
    transfer_date DATE,
    transfer_season VARCHAR(50),
    from_club_id INT,
    to_club_id INT,
    from_club_name VARCHAR(255),
    to_club_name VARCHAR(255),
    transfer_fee DECIMAL(20,2),
    market_value_in_eur DECIMAL(20,2),
    player_name VARCHAR(255)
);

-- Tornem a activar les claus i els permisos de càrrega
SET FOREIGN_KEY_CHECKS = 1;
SET GLOBAL local_infile = 1;
