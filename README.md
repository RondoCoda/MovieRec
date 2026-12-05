# MovieRec — Movie Rating and Recommendation Platform

**DSC5003 Group Project | Track 1**

## 1. Overview

MovieRec is a movie rating and recommendation platform built with React, FastAPI and PostgreSQL. Users can browse and search movies, filter by genre, submit ratings, and receive recommendations based on movie genres and their rating history.

The project uses the MovieLens dataset and combines database design, backend development, frontend implementation and query performance analysis.

## 2. Features

- **Movie Browsing:** Browse popular movies and explore movies by genre.
- **Movie Search:** Search movies by title and filter by genre.
- **Movie Details:** View movie information, genres and rating statistics.
- **Movie Rating:** Submit and update ratings using a half-star scale (0.5–5.0).
- **Rating History:** View previously submitted ratings.
- **Movie Similarity:** Find movies with similar genres.
- **Personalized Recommendations:** Get movie suggestions based on highly rated movies.
- **User Switching:** Switch between existing MovieLens user IDs.

## 3. Technology Stack

| Component | Technology |
|---|---|
| Frontend | React, TypeScript, Vite |
| Backend | Python, FastAPI |
| Database | PostgreSQL 18 |
| Database Driver | psycopg2 |
| Data Processing | Python, pandas |
| Performance Analysis | PostgreSQL, Python, matplotlib |

## 4. Project Structure

```text
MovieRec/
├── backend/       FastAPI application and tests
├── frontend/      React frontend
├── sql/           Database schema and SQL queries
├── scripts/       Data loading and sampling
├── bench/         Database performance experiments
├── docs/          Project documentation and ER diagram
├── requirements.txt
├── pytest.ini
└── README.md
```

## 5. Recommendation Methods

The platform implements three recommendation approaches.

**Popular Movies — Bayesian Average**

Movies are ranked using a Bayesian Average score:

$$
Score = \frac{vR + mC}{v + m}
$$

This considers both average ratings and the number of ratings, reducing the influence of movies with very few ratings. The minimum rating count parameter \(m\) is set to 50.

**Movie Similarity — Genre-based Jaccard Similarity**

Movie similarity is calculated from genre sets:

$$
J(A,B) = \frac{|A \cap B|}{|A \cup B|}
$$

The system calculates and stores the top 50 similar movies for each requested source movie. Subsequent requests reuse the cached results.

**Personalized Recommendations**

The system selects up to three movies rated 4.0 or higher by a user as seed movies. Similar movies are ranked using a rating-weighted similarity score:

$$
Score(j) = \sum_i Rating(i) \times J(i,j)
$$

Movies already rated by the user are excluded from the recommendations.

## 6. Database Design

The PostgreSQL database contains nine main tables:

- `users`
- `movies`
- `genres`
- `movie_genres`
- `ratings`
- `tags`
- `movie_tags`
- `links`
- `watch_history`

The design uses primary keys, foreign keys, constraints and indexes to maintain data consistency and support application queries.

Movie genres and tags are stored separately and connected through relationship tables rather than being kept as multi-valued fields.

See `sql/schema.sql` and `docs/er-diagram.png` for the database design.

## 7. Backend and Frontend

The backend provides REST APIs for:

- Health checks and genre retrieval
- Movie browsing, searching and filtering
- Movie details and rating statistics
- User information and rating history
- Creating and updating movie ratings
- Popular, similar and personalized recommendations

The frontend contains five main pages:

| Page | Main Function |
|---|---|
| Home | Popular movies and genre browsing |
| Search | Search and filter movies |
| Movie Detail | Movie information, ratings and similar movies |
| My Ratings | Personal rating history |
| For You | Personalized recommendations |

FastAPI automatically generates API documentation at `/docs`.

## 8. Getting Started

### Requirements

- PostgreSQL 18
- Python 3.10+
- Node.js and npm

### 1. Prepare the dataset

Download `ml-latest-small` from [GroupLens MovieLens](https://grouplens.org/datasets/movielens/) and extract it into:

```text
data/raw/ml-latest-small/
```

The dataset is not included in this repository.

### 2. Create and load the database

From the project root:

```bash
createdb movierec_dev

export PGHOST=localhost
export PGPORT=5432
export PGUSER=postgres
export PGDATABASE=movierec_dev

pip install -r requirements.txt

python scripts/load.py data/raw/ml-latest-small --schema sql/schema.sql
```

Set `PGPASSWORD` if required by your local PostgreSQL configuration.

### 3. Apply indexes and recommendation SQL

```bash
psql -v ON_ERROR_STOP=1 -f sql/recommended_indexes.sql

psql -v ON_ERROR_STOP=1 -f sql/recommendations.sql
```

### 4. Start the backend

From the project root:

```bash
python -m uvicorn app.main:app --app-dir backend --reload --host 127.0.0.1 --port 8000
```

API documentation:

http://127.0.0.1:8000/docs

### 5. Start the frontend

Open another terminal:

```bash
cd frontend
npm install
npm run dev
```

Open the application at:

http://localhost:5173

Make sure the frontend is configured with `VITE_USE_MOCK=false` to use the backend APIs rather than mock data.

## 9. Database Performance Experiments

In addition to the application, the project evaluates PostgreSQL query performance under different index configurations and dataset sizes.

The experiments cover:

- Movie title search
- User rating history
- Top movies within a genre
- Rating queries over time ranges

Different indexing strategies are compared, including B-tree, GIN with `pg_trgm`, BRIN and composite indexes.

The benchmark scripts are available in `bench/`.

For more details, see the scripts and configurations in `bench/configs/` and `bench/queries/`.

## 10. Dataset Reference

Harper, F. M., and Konstan, J. A. (2015). *The MovieLens Datasets: History and Context.* ACM Transactions on Interactive Intelligent Systems, 5(4).

Dataset: https://grouplens.org/datasets/movielens/
