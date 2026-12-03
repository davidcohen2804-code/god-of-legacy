"""Build the game and copy everything it needs to run into ../public/minesweeper (served by GitHub Pages).
After this: commit and push to main — the live site updates by itself in a couple of minutes."""
import os, shutil, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); os.chdir(here)
subprocess.run([sys.executable, 'build.py'], check=True)
dst = os.path.join(here, '..', 'public', 'minesweeper'); os.makedirs(dst, exist_ok=True)
for f in ('index.html', 'sw.js', 'manifest.webmanifest', 'privacy.html', 'terms.html'): shutil.copy2(f, os.path.join(dst, f))
for d in ('img', 'audio', 'fonts', 'icons'): shutil.copytree(d, os.path.join(dst, d), dirs_exist_ok=True, ignore=shutil.ignore_patterns('*.json'))
print('published to public/minesweeper')
