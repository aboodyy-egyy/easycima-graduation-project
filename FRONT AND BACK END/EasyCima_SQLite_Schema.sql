-- EasyCima (إيزي سيما)
-- SQLite schema copied from the application SCHEMA in app.py.
-- On first startup, app.py creates this schema and seeds the sample content.
-- This file is safe to run against an existing database because it uses
-- CREATE TABLE IF NOT EXISTS and does not delete or replace application data.

PRAGMA foreign_keys = ON;

BEGIN;

CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE COLLATE NOCASE,
    password_hash TEXT NOT NULL,
    is_admin INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    icon TEXT NOT NULL DEFAULT 'fa-film',
    description TEXT,
    created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS films (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    original_title TEXT,
    category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL,
    genre TEXT NOT NULL,
    year INTEGER NOT NULL,
    duration_min INTEGER NOT NULL,
    summary TEXT NOT NULL,
    poster TEXT,
    trailer_url TEXT,
    watch_url TEXT,
    views INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS actors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    nationality TEXT,
    birth_year INTEGER,
    bio TEXT,
    photo TEXT,
    created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS film_actors (
    film_id INTEGER NOT NULL REFERENCES films(id) ON DELETE CASCADE,
    actor_id INTEGER NOT NULL REFERENCES actors(id) ON DELETE CASCADE,
    role_name TEXT,
    PRIMARY KEY (film_id, actor_id)
);

CREATE TABLE IF NOT EXISTS reviews (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    film_id INTEGER NOT NULL REFERENCES films(id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    body TEXT NOT NULL,
    created_at TEXT NOT NULL,
    UNIQUE (film_id, user_id)
);

CREATE TABLE IF NOT EXISTS replies (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    review_id INTEGER NOT NULL REFERENCES reviews(id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    body TEXT NOT NULL,
    created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS watchlist (
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    film_id INTEGER NOT NULL REFERENCES films(id) ON DELETE CASCADE,
    added_at TEXT NOT NULL,
    PRIMARY KEY (user_id, film_id)
);

CREATE TABLE IF NOT EXISTS parties (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    film_id INTEGER NOT NULL REFERENCES films(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    hall TEXT NOT NULL,
    starts_at TEXT NOT NULL,
    seat_rows INTEGER NOT NULL DEFAULT 6,
    seats_per_row INTEGER NOT NULL DEFAULT 10,
    note TEXT,
    created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS party_seats (
    party_id INTEGER NOT NULL REFERENCES parties(id) ON DELETE CASCADE,
    seat TEXT NOT NULL,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    booked_at TEXT NOT NULL,
    PRIMARY KEY (party_id, seat)
);

COMMIT;

-- Real application queries (same tables, joins, and aggregates used by app.py)

-- Film cards/details: category name and average member rating.
SELECT f.*, c.name AS category_name, c.icon AS category_icon,
       ROUND(AVG(r.rating), 1) AS avg_rating, COUNT(r.id) AS reviews_count
FROM films f
LEFT JOIN categories c ON c.id = f.category_id
LEFT JOIN reviews r ON r.film_id = f.id
GROUP BY f.id
ORDER BY f.id DESC;

-- A film's credited cast and role names.
SELECT a.*, fa.role_name
FROM film_actors fa
JOIN actors a ON a.id = fa.actor_id
WHERE fa.film_id = ?
ORDER BY a.name;

-- Reviews with the member and film they belong to.
SELECT r.*, u.name, f.title AS film_title
FROM reviews r
JOIN users u ON u.id = r.user_id
JOIN films f ON f.id = r.film_id
ORDER BY r.id DESC;

-- Parties with their film and seat occupancy.
SELECT p.*, f.title AS film_title, f.poster, f.genre, f.duration_min,
       f.id AS film_id,
       (SELECT COUNT(*) FROM party_seats s WHERE s.party_id = p.id) AS booked,
       p.seat_rows * p.seats_per_row AS capacity
FROM parties p
JOIN films f ON f.id = p.film_id;

-- Number of films in each category, including empty categories.
SELECT c.*, COUNT(f.id) AS films_count
FROM categories c
LEFT JOIN films f ON f.category_id = c.id
GROUP BY c.id
ORDER BY c.id;

-- Members' bookings with the film and party details.
SELECT p.*, GROUP_CONCAT(ps.seat, '، ') AS my_seats,
       COUNT(ps.seat) AS my_count, f.title AS film_title
FROM parties p
JOIN party_seats ps ON ps.party_id = p.id
JOIN films f ON f.id = p.film_id
WHERE ps.user_id = ?
GROUP BY p.id
ORDER BY p.starts_at DESC;
