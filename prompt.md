# Overview

This project is an end-of-year 2025 Year In Review for a WordPress blog.

## Project structure

It will be a static HTML/JS/CSS site, structured like this:
  ├── index.html
  ├── data/
  │   ├── overview.js          // Basic stats
  │   ├── timeline.js          // Calendar/time data
  │   ├── topics.js            // Tags and categories
  |   ├── media-analysis.js    // Images, videos, code snippets, etc.
  │   ├── content-stats.js     // Length, media, etc.
  │   ├── editing.js           // Editing and revisions
  │   └── style-analysis.js    // Punctuation, formatting
  └── assets/
      └── (CSS, images, etc.)

The data was obtained by running MySQL SQL queries against the database that underpins the WordPress blog. These SQL queries are stored in the sql folder for reference, but they will not be run live or dynamically - the data in the data folder is sufficient.

## Visualization plan

### Overview

* Total posts in 2025 - Big number display
* Total words written - Big number display
* Estimated reading hours - How long would it take to read everything I wrote? - Big number display
* Most productive month - Highlight card

### Writing Rhythm

* Calendar heatmap - GitHub-style contribution graph showing posts per day throughout 2025
* Time of day analysis - When do I typically publish? (morning/afternoon/evening/night)
* Day of week distribution - Bar chart showing which days I post most
* Monthly posting volume - Line or bar chart showing posts per month

### What I Wrote About

* Tag cloud - Visual word cloud of my most-used tags (sized by frequency)
* Category breakdown - Pie or donut chart showing distribution across categories
* Top 10 tags - Horizontal bar chart of most frequent tags

### Content Length

* Post length distribution - Histogram showing short/medium/long posts
* Average words per post - Over time (line chart)
* Reading time estimates - Distribution of 5-min vs 10-min vs longer reads
* Title length analysis - Do I write short punchy titles or longer descriptive ones?

### Media

* Media type breakdown - Bar chart: posts with images, YouTube embeds, other videos, no media
* Images per post - Distribution (posts with 0, 1, 2-5, 6-10, 10+ images)
* Code inclusion rate - Percentage of posts containing code blocks
* Rich media posts - Posts combining multiple media types

### Writing Style

* Punctuation personality - Bar chart: posts with exclamation marks, question marks, emojis, quotes
* Tone indicators - Posts with lists (ul/ol tags), posts with blockquotes, posts with emphasis (strong/em)
* Link behavior - Average external links per post, posts with no links vs link-heavy posts
* Formatting habits - Use of headings (h2, h3, etc.), use of horizontal rules

### Editing

* Average revisions per post - Big number display
* Total revisions - Big number display
* Posts with edits - Big number display
* Most edited posts - List of the most edited posts

### Highlights

* Longest post of the year - Card with title and word count
* Shortest post - Card with title and word count
* Most image-rich post - Title and image count
* Most code-heavy post - Title and code block count

### Fun Stats

* Total characters typed (including spaces)
* Most common first word in titles
* Question post ratio - How many titles end with "?"
* Average words per post

## Design approach

* Clean, modern aesthetic - Think Spotify Wrapped meets Medium stats
* Smooth scroll sections - Each visualization category is a full section
* Responsive cards - Works on mobile and desktop
* Animations - Subtle entrance animations as you scroll

