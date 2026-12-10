"""
Hacker News Front Page Scraper
Fetches the top stories (title, URL, points) from https://news.ycombinator.com

The HN front page is server-rendered HTML with no XHR/API calls.
No authentication or cookies are required — it is fully public.
"""

import re
import requests
from bs4 import BeautifulSoup
from typing import Optional


# ---------------------------------------------------------------------------
# Session setup
# ---------------------------------------------------------------------------

SESSION = requests.Session()
SESSION.headers.update(
    {
        "User-Agent": (
            "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
            "(KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
        ),
        "Accept": (
            "text/html,application/xhtml+xml,application/xml;"
            "q=0.9,image/avif,image/webp,*/*;q=0.8"
        ),
        "Accept-Language": "en-US,en;q=0.9",
    }
)

HN_BASE_URL = "https://news.ycombinator.com"


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _parse_points(score_text: Optional[str]) -> Optional[int]:
    """Extract the integer point value from a string like '288 points'."""
    if not score_text:
        return None
    m = re.search(r"(\d+)", score_text)
    return int(m.group(1)) if m else None


# ---------------------------------------------------------------------------
# API
# ---------------------------------------------------------------------------

def get_top_stories(page: int = 1) -> list[dict]:
    """Fetch top stories from the Hacker News front page.

    Args:
        page: Page number to fetch (1-based). Each page has up to 30 stories.

    Returns:
        A list of dicts, each with keys:
            - rank     (int)           : position on the page (1-30)
            - id       (int)           : HN item ID
            - title    (str)           : story headline
            - url      (str)           : external link, or HN item URL for text posts
            - points   (int | None)    : upvote score (None for job listings)
    """
    params = {} if page == 1 else {"p": page}
    resp = SESSION.get(HN_BASE_URL + "/news", params=params, timeout=15)
    resp.raise_for_status()

    soup = BeautifulSoup(resp.text, "html.parser")
    stories = []

    # Each submission occupies two <tr> rows:
    #   1. class="athing submission"  — rank + title
    #   2. following sibling          — score / meta
    for row in soup.select("tr.athing.submission"):
        item_id = int(row.get("id", 0))

        # Rank
        rank_el = row.select_one("span.rank")
        rank_text = rank_el.get_text(strip=True).rstrip(".") if rank_el else "0"
        rank = int(rank_text) if rank_text.isdigit() else 0

        # Title + URL
        title_el = row.select_one("span.titleline > a")
        if not title_el:
            continue
        title = title_el.get_text(strip=True)
        raw_url = title_el.get("href", "")
        # Internal links (Ask HN, Show HN with no external URL) are relative
        if raw_url.startswith("item?"):
            url = f"{HN_BASE_URL}/{raw_url}"
        else:
            url = raw_url

        # Points — in the *next* sibling row
        subtext_row = row.find_next_sibling("tr")
        points: Optional[int] = None
        if subtext_row:
            score_el = subtext_row.select_one("span.score")
            points = _parse_points(score_el.get_text() if score_el else None)

        stories.append(
            {
                "rank": rank,
                "id": item_id,
                "title": title,
                "url": url,
                "points": points,
            }
        )

    return stories


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main() -> None:
    print("Fetching Hacker News front page…\n")
    stories = get_top_stories(page=1)

    if not stories:
        print("No stories found — the page structure may have changed.")
        return

    print(f"{'#':>3}  {'Points':>7}  Title")
    print("-" * 80)
    for s in stories:
        pts = str(s["points"]) if s["points"] is not None else "—"
        print(f"{s['rank']:>3}  {pts:>7}  {s['title']}")
        print(f"          {s['url']}")
        print()


if __name__ == "__main__":
    main()
