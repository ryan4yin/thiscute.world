---
name: blog-image-workflow
description:
  Adds, replaces, edits, and verifies images in this Hugo blog's posts: finding photos in
  content/history or Downloads, converting to WebP under 1 MB, cropping, redacting, seamless
  collages, figure shortcodes with location captions, and reference plus Hugo build checks. Use
  when a post needs photos added, reordered, cropped, redacted, or collaged, or when image
  references and the Hugo build need verifying.
---

# Blog Image Workflow

Images live in `static/images/now-<year>/` and are referenced from Markdown with the DoIt
theme's figure shortcode:

```markdown
{{<figure src="/images/now-2026/photo.webp" title="caption" width="80%">}}
```

## 1. Find and confirm candidates

- `content/history/<year>/index.md` often carries the same picture with a title; grep it
  for the caption or date, then grep the post to avoid adding the same image twice.
- Call `read_image` on the file before inserting it; the caption must describe what is
  visible.
- History dates are capture dates and can differ from the trip date in the post. Position
  and caption follow the actual event.
- Add only images the user asked for; do not add ones they rejected.

## 2. Prepare the file

- Convert: `magick in.jpg -quality 85 -define webp:method=6 out.webp`, staying under 1 MB.
  `method=6` costs encode time and saves about 4% size.
- Crop: `magick in.jpg -crop WxH+X+Y +repage -quality 85 out.webp`, then `read_image` and
  adjust the offset until no useful content is cut.
- Redact (barcode, tracking number, address): keep the composition and cover only the
  sensitive area with a light rectangle; the user prefers this over cropping. Suffix the
  file `-redacted`.
- Collage: `magick a.jpg b.jpg c.jpg +append -strip -quality 82 out.webp`. No border or
  gap between panels — a border reads as a white edge. Keep 3 screenshots per collage
  unless the user says otherwise; skip near-duplicates. Order is the user's choice, left
  to right.
- Never crop or overlay unless asked.
- When the content changes, rename the output so browsers refetch it; grep for the old
  name and delete the old file only if it is unreferenced and the agent created it.
- The summary cover is `content/posts/<year>/Q4/<year>-summary/featured-image.webp`, a
  compressed copy of the cover photo.

## 3. Insert

- Put the figure under the timeline entry or section it belongs to, in time order with the
  other figures there.
- Caption from the wording the user gave, adding location when a trip spans several
  places: `济州岛，好大一只 Hello Kitty`, `无锡，天依演唱会进场了`.
- Width: `50%` portrait, `80%` landscape, `100%` wide collages and screenshots.
  Consecutive figures get no blank line between them; keep one blank line around the
  group.
- The user edits the post during a session. Re-read the target lines before every patch
  and keep their sentences.

## 4. Verify

1. Every figure source resolves under `static/`:

   ```bash
   POST=content/posts/2026/Q4/2026-summary/index.md python3 - <<'PY'
   import os, pathlib, re, sys
   root = pathlib.Path('.')
   text = (root / os.environ['POST']).read_text()
   srcs = re.findall(r'<figure src="([^"]+)"', text)
   missing = [s for s in srcs if not (root/'static'/s.lstrip('/')).exists()]
   print(f'figure_refs={len(srcs)} missing={len(missing)}')
   for s in missing:
       print('MISSING', s)
   sys.exit(bool(missing))
   PY
   ```

2. Build drafts into a temp directory and check the rendered page:

   ```bash
   hugo --buildDrafts --quiet --destination /tmp/dsh-summary-build
   # page: /tmp/dsh-summary-build/posts/<basename>/index.html
   ```

   Confirm the new filename and caption appear in that HTML.

3. The local preview server on `127.0.0.1:1313` may be down. Do not start a replacement
   server; the build check suffices.

## 5. Report

Say what changed and where, and stop: committing, pushing, and deploying happen only on
request.

## Comparing two years of travel

Count the destinations named in each year's 旅行 section or travel timeline, deduplicated.
Exclude the hometown and the place the user lived or worked. Leave out places whose year
is unconfirmed (for example 武功山). Compare distinct destinations and flight counts;
repeat trips to one city count once.
