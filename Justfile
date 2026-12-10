set shell := ["nu", "-c"]

# List all the just commands
default:
    @just --list

serve:
  hugo server --buildDrafts --disableFastRender

new name:
  hugo new posts/{{name}}/index.md

# Move posts into year/quarter folders and regenerate data/posts_count.json (--stats-only skips the move)
process-posts *args:
  python3 process_posts.py {{args}}

reset-theme:
  git submodule foreach --recursive git clean -fxd
  git submodule foreach --recursive git reset --hard HEAD
  git submodule update --init
