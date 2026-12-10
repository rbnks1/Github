# Hacker News Front Page Scraper

Fetches the top 30 stories (title, URL, points) from [news.ycombinator.com](https://news.ycombinator.com).

## Overview

| Property | Detail |
|---|---|
| Target | `https://news.ycombinator.com/news` |
| Method | HTTP GET — server-rendered HTML, parsed with BeautifulSoup |
| Auth | None — fully public endpoint |
| Cookies | None required |
| Rate limit | None documented; be respectful (1 req / few seconds) |

## Installation

```bash
pip install requests beautifulsoup4
```

## Usage

### Run directly

```bash
python api_client.py
```

Prints a ranked table of the 30 front-page stories to stdout.

### Import as a module

```python
from api_client import get_top_stories

stories = get_top_stories(page=1)   # page 2, 3 … for deeper pages
for s in stories:
    print(s["rank"], s["points"], s["title"])
    print(" ", s["url"])
```

Each item in the returned list is a dict:

| Key | Type | Description |
|---|---|---|
| `rank` | `int` | Position on the page (1–30) |
| `id` | `int` | HN item ID |
| `title` | `str` | Story headline |
| `url` | `str` | External article URL (HN item URL for text-only posts) |
| `points` | `int \| None` | Upvote score (`None` for job listings, which have no score) |

## Notes

- **No XHR / JSON API** — HN's front page is 100% server-rendered HTML. All story data is extracted from the DOM with CSS selectors.
- **Job listings** have no score and appear with `points: None`.
- **Pagination** — pass `page=2`, `page=3`, etc. to `get_top_stories()` to fetch older stories. HN uses `?p=N` internally.
- The official [HN Firebase API](https://github.com/HackerNews/API) (`hacker-news.firebaseio.com`) is an alternative; it returns clean JSON but requires ~31 HTTP calls per page (1 for IDs + 30 individual item fetches), making HTML scraping simpler and faster for a full page.
