#!/bin/bash
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"

# Function to screenshot an HTML file
screenshot() {
  local file=$1
  local name=$(basename "$file" .html)
  
  # Desktop screenshot
  python3 -c "
import subprocess, sys
result = subprocess.run([
    'npx', '--yes', 'puppeteer-screenshot',
    'file://' + '$DIR' + '/' + '$file',
    '$name-desktop-full.png',
    '--width', '1440',
    '--height', '900',
    '--delay', '3000'
], capture_output=True, text=True, timeout=30)
print(result.stdout)
if result.returncode != 0:
    print('STDERR:', result.stderr, file=sys.stderr)
" 2>/dev/null || echo "   Screenshot failed for $name (puppeteer not available)"
}

echo " Taking screenshots..."
for f in test-*.html; do
  echo "   $f"
  screenshot "$f" &
done
wait
echo " Done!"
