import os
import math
import requests
from flask import Flask, jsonify, request
from flask_cors import CORS
from dotenv import load_dotenv
import firebase_admin
from firebase_admin import credentials, firestore

# ─── Setup ────────────────────────────────────────────────────────────────────
load_dotenv()
app = Flask(__name__)
CORS(app)

TMDB_API_KEY = os.getenv("TMDB_API_KEY", "2eada864fe4017e90363d55a38cf6421")
TMDB_BASE = "https://api.themoviedb.org/3"

# ─── Firebase Admin SDK (optional: for server-side Firestore access) ──────────
# Uncomment and add your service account JSON to enable Firestore access
# cred = credentials.Certificate("serviceAccountKey.json")
# firebase_admin.initialize_app(cred)
# db = firestore.client()

# ─── Helper: TMDB Tamil Movies ────────────────────────────────────────────────
def fetch_tamil_movies(sort_by="vote_average.desc", vote_count=200, page=1):
    url = (
        f"{TMDB_BASE}/discover/movie"
        f"?api_key={TMDB_API_KEY}"
        f"&with_original_language=ta"
        f"&sort_by={sort_by}"
        f"&vote_count.gte={vote_count}"
        f"&page={page}"
        f"&region=IN"
    )
    resp = requests.get(url, timeout=10)
    if resp.status_code == 200:
        return resp.json().get("results", [])
    return []

def weighted_rating(movie, C, m):
    """Bayesian weighted rating (IMDB formula): WR = (v/(v+m))*R + (m/(v+m))*C"""
    v = movie.get("vote_count", 0)
    R = movie.get("vote_average", 0)
    return (v / (v + m)) * R + (m / (v + m)) * C

# ─── Route: Top 250 Tamil Movies ──────────────────────────────────────────────
@app.route("/api/top-tamil-movies", methods=["GET"])
def top_tamil_movies():
    """Returns top Tamil movies ranked by Bayesian weighted rating."""
    try:
        all_movies = []
        for page in range(1, 6):
            movies = fetch_tamil_movies(page=page)
            all_movies.extend(movies)

        if not all_movies:
            return jsonify({"error": "No data from TMDB"}), 502

        # Calculate mean vote count threshold
        vote_counts = [m.get("vote_count", 0) for m in all_movies]
        m = sorted(vote_counts)[len(vote_counts) // 2]  # median as threshold
        C = sum(m2.get("vote_average", 0) for m2 in all_movies) / len(all_movies)

        # Score and sort
        scored = []
        for movie in all_movies:
            score = weighted_rating(movie, C, m)
            scored.append({
                "id": movie.get("id"),
                "title": movie.get("title"),
                "poster_path": movie.get("poster_path"),
                "backdrop_path": movie.get("backdrop_path"),
                "vote_average": movie.get("vote_average"),
                "vote_count": movie.get("vote_count"),
                "release_date": movie.get("release_date"),
                "overview": movie.get("overview"),
                "weighted_score": round(score, 3),
            })

        scored.sort(key=lambda x: x["weighted_score"], reverse=True)
        return jsonify(scored[:250])

    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ─── Route: Trending Tamil Movies ─────────────────────────────────────────────
@app.route("/api/trending-tamil", methods=["GET"])
def trending_tamil():
    """Returns currently trending Tamil movies."""
    try:
        movies = fetch_tamil_movies(sort_by="popularity.desc", vote_count=10)
        return jsonify(movies[:20])
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ─── Route: New Releases ──────────────────────────────────────────────────────
@app.route("/api/new-releases", methods=["GET"])
def new_releases():
    """Returns Tamil movies released this year."""
    from datetime import datetime
    year = datetime.now().year
    try:
        url = (
            f"{TMDB_BASE}/discover/movie"
            f"?api_key={TMDB_API_KEY}"
            f"&with_original_language=ta"
            f"&primary_release_year={year}"
            f"&sort_by=release_date.desc"
            f"&region=IN"
        )
        resp = requests.get(url, timeout=10)
        movies = resp.json().get("results", []) if resp.status_code == 200 else []
        return jsonify(movies[:20])
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ─── Route: Search Tamil Movies ───────────────────────────────────────────────
@app.route("/api/search", methods=["GET"])
def search_movies():
    """Search Tamil movies by title."""
    query = request.args.get("q", "")
    if not query:
        return jsonify({"error": "Missing query param 'q'"}), 400
    try:
        url = (
            f"{TMDB_BASE}/search/movie"
            f"?api_key={TMDB_API_KEY}"
            f"&query={requests.utils.quote(query)}"
            f"&with_original_language=ta"
        )
        resp = requests.get(url, timeout=10)
        movies = resp.json().get("results", []) if resp.status_code == 200 else []
        return jsonify(movies)
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ─── Route: Movie Details ─────────────────────────────────────────────────────
@app.route("/api/movie/<int:movie_id>", methods=["GET"])
def movie_details(movie_id):
    """Returns full movie details including credits and videos."""
    try:
        url = (
            f"{TMDB_BASE}/movie/{movie_id}"
            f"?api_key={TMDB_API_KEY}"
            f"&append_to_response=credits,videos"
        )
        resp = requests.get(url, timeout=10)
        if resp.status_code == 200:
            return jsonify(resp.json())
        return jsonify({"error": "Movie not found"}), 404
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ─── Health Check ─────────────────────────────────────────────────────────────
@app.route("/", methods=["GET"])
def health():
    return jsonify({"status": "Thirai Backend is running 🎬", "version": "2.0"})


if __name__ == "__main__":
    port = int(os.getenv("PORT", 5000))
    print(f"🎬 Thirai Backend running on http://localhost:{port}")
    app.run(host="0.0.0.0", port=port, debug=True)
