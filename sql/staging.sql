-- Step 3: Create staging tables.
-- Columns match the original CSV files and use flexible data types.
-- Raw data is loaded first; cleaning is performed in staging_to_final.sql.

-- WARNING:
-- This script drops the existing staging schema and all its objects.
-- Any data currently stored in staging will be permanently deleted.
-- Run this script only when preparing a fresh data import.
DROP SCHEMA IF EXISTS staging CASCADE;
CREATE SCHEMA staging;

CREATE TABLE staging.movies  (movie_id INT,  title TEXT, genres TEXT);
CREATE TABLE staging.ratings (user_id  INT,  movie_id INT, rating NUMERIC, ts BIGINT);
CREATE TABLE staging.tags    (user_id  INT,  movie_id INT, tag TEXT,       ts BIGINT);
CREATE TABLE staging.links   (movie_id INT,  imdb_id TEXT, tmdb_id TEXT);
