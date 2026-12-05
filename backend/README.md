# Backend (FastAPI)

This backend is built against the **Member B v2 PostgreSQL schema** in `sql/schema.sql`.
It does not create or modify the database schema. Load the dataset and install the
application indexes using the existing project instructions before testing database routes.

## 1. Install dependencies

From the project root:

```bash
python -m pip install -r requirements.txt
```

## 2. Configure PostgreSQL

The backend reads the same environment variables used by the data loader:

| Variable | Default | Meaning |
|---|---|---|
| `PGHOST` | `localhost` | PostgreSQL host |
| `PGPORT` | `5432` | PostgreSQL port |
| `PGUSER` | current OS/database user | Database user |
| `PGPASSWORD` | unset | Database password |
| `PGDATABASE` | `movierec_dev` | Database name |
| `PGCONNECT_TIMEOUT` | `5` | Connection timeout in seconds |
| `CORS_ORIGINS` | localhost ports 3000 and 5173 | Comma-separated frontend origins |

Do not commit database passwords or `.env` files. Set the variables in the terminal
before starting the API. Example (macOS/Linux):

```bash
export PGHOST=localhost
export PGPORT=5432
export PGUSER=postgres
export PGDATABASE=movierec_dev
# Set PGPASSWORD only if your local PostgreSQL setup requires it.
```

PowerShell example:

```powershell
$env:PGHOST = "localhost"
$env:PGPORT = "5432"
$env:PGUSER = "postgres"
$env:PGDATABASE = "movierec_dev"
```

## 3. Start the API

Run from the project root (the folder containing `backend/` and `sql/`):

```bash
python -m uvicorn app.main:app --app-dir backend --reload
```

Then open:

- Swagger UI: <http://127.0.0.1:8000/docs>
- ReDoc: <http://127.0.0.1:8000/redoc>
- Health check: <http://127.0.0.1:8000/api/health>

Keep the terminal running while using these URLs. `127.0.0.1` is the same computer,
not a public website. The health check verifies the database connection too.


## 4. Implemented endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/health` | Check API and database |
| GET | `/api/genres` | List genre IDs and names |
| GET | `/api/movies` | Browse/search/filter by `genre_id` |
| GET | `/api/movies/{movie_id}` | Movie details, genres, rating summary |
| GET | `/api/users/{user_id}` | User ID and activity counts available in schema |
| GET | `/api/users/{user_id}/ratings` | Rating history |
| PUT | `/api/users/{user_id}/ratings/{movie_id}` | Create/update a half-star rating |
| GET | `/api/recommendations/movies/{movie_id}/similar?limit=10` | Top-N movies by Genre-based Jaccard Similarity |
| GET | `/api/recommendations/popular?limit=10` | Popular movies ranked by provisional Bayesian Average |
| GET | `/api/recommendations/users/{user_id}?limit=12` | Personalized recommendations based on user rating history |

The current schema has no username, email, or other profile fields. Therefore the user
endpoint returns `user_id`, rating count, tag count, and watch count; it does not invent
profile information. A user and movie must already exist before a rating can be submitted.

The Popular Movies ranking uses a provisional Bayesian Average formula and is subject to team/TA confirmation.



## 5. Recommendation Methods

### 5.1 Movie Similarity Recommendation

The system uses Genre-based Jaccard Similarity to measure the similarity between two movies based on their genre sets.

The Jaccard similarity score is calculated as:

`J(A, B) = |A intersection B| / |A union B|`

The first request for a source movie calculates and caches its top 50 similar movies in `movie_similarity`. Subsequent requests retrieve the results from the cache.

The SQL function uses an advisory transaction lock to prevent concurrent refreshes for the same source movie.

If a movie's genre assignments change, its similarity results can be refreshed using:

`SELECT refresh_movie_similarity(movie_id, 50);`

### 5.2 Popular Movies Recommendation

The Popular Movies endpoint uses the Bayesian Average formula to rank movies:

`Score = (v * R + m * C) / (v + m)`

Where:
- `v` is the number of ratings for a movie.
- `R` is the movie's average rating.
- `m` is the weighting parameter, set to 50.
- `C` is the global average rating across all movies.

This method considers both the average rating and the number of ratings to reduce the influence of movies with very few ratings.

### 5.3 Personalized Recommendations

The personalized recommendation endpoint uses the user's rating history together with Genre-based Jaccard Similarity.

The system selects up to three movies rated 4.0 or higher by the user as seed movies.

Similar movies are then ranked using a rating-weighted similarity score:

`Score(j) = SUM(rating(i) * J(i, j))`

Movies that the user has already rated are excluded from the recommendation results.

The similarity results are stored in `movie_similarity` and reused through the existing cache mechanism.

## 6. Notes

- All SQL values are passed as bound parameters.
- Genre filtering uses `movie_genres.genre_id`, consistent with Member B's schema and
  the `idx_movie_genres_genre` application index.
- Rating writes use `ON CONFLICT (user_id, movie_id) DO UPDATE`, consistent with the
  ratings composite primary key and half-star database constraint.
- No authentication/authorization layer is included in this coursework scaffold.
