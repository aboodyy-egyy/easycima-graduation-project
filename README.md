# EasyCima | ايزي سيما

EasyCima is an Arabic RTL movies platform and Cinema Party booking app built with Python and Flask.

## Features

- Browse and search movies, actors, categories, and genres
- View movie details, cast, ratings, reviews, and trailers
- Register and manage a personal watchlist
- Write and reply to reviews
- Create Cinema Party seat bookings and cancel reservations
- Admin dashboard for movies, actors, categories, members, parties, and reviews
- Light and dark themes

## Tech Stack

- Python 3
- Flask
- SQLite
- HTML5, CSS3, JavaScript
- Bootstrap

## Run Locally

```powershell
cd "FRONT AND BACK END"
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe app.py
```

Open http://127.0.0.1:5000

Default admin account:

- Email: `admin@gmail.com`
- Password: `12345`

Change the default credentials and set a strong `SECRET_KEY` before public deployment.

## Documentation

- [Project documentation](EasyCima_Project_Documentation.md)
- [Run guide](FRONT%20AND%20BACK%20END/HOW_TO_RUN.txt)
- [SQLite schema and queries](FRONT%20AND%20BACK%20END/EasyCima_SQLite_Schema.sql)

## Project Scope

This academic project currently covers movies and Cinema Party events. It does not include TV series or episodes.
