# Shared helpers. Written for bash 3.2 (macOS default).

# fm <file> <key>: print a frontmatter value, ignoring nesting and trailing comments.
fm() {
  awk -v k="$2" '
    /^---$/ { if (folding) exit; n++; next }
    folding { if (/^[ \t]/) { sub(/^[ \t]+/, ""); v = v (v == "" ? "" : " ") $0; next } exit }
    n == 1 {
      sub(/^[ \t]+/, "")
      if (index($0, k ": ") == 1) {
        v = substr($0, length(k) + 3)
        sub(/[ \t]+#.*/, "", v)
        gsub(/^["\047]|["\047]$/, "", v)
        if (v ~ /^[>|]-?$/) { v = ""; folding = 1; next }  # multi-line YAML value
        exit
      }
    }
    END { if (v != "") print v }' "$1"
}

# Pinned GitHub tree URL: https://github.com/<owner>/<repo>/tree/<sha>/<path>
GITHUB_TREE='^https://github\.com/([^/]+/[^/]+)/tree/([^/]+)/(.+)$'

# clone_once <repo> <dir>: blobless clone, so only files we read get downloaded.
clone_once() {
  [ -d "$2" ] || git clone -q --filter=blob:none --no-checkout "https://github.com/$1" "$2"
}

# Our provenance keys under metadata. Kept out of upstream merges so they never conflict.
OUR_KEYS='^  (origin|author|source|changes|date|domains|tags):( |$)'

# take_metadata <skill.md> <keys-out>: move our keys out of the frontmatter,
# dropping the metadata block if nothing else is left in it.
take_metadata() {
  awk -v out="$2" -v re="$OUR_KEYS" '
    n == 1 && $0 ~ re { print > out; next }
    n == 1 && /^metadata:[ \t]*$/ { pending = 1; next }
    pending { if (/^  /) print "metadata:"; pending = 0 }
    /^---$/ { n++ }
    { print }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}

# put_metadata <skill.md> <keys-in>: add keys under the metadata block, creating it if needed.
put_metadata() {
  awk -v kf="$2" '
    function keys() { while ((getline l < kf) > 0) print l }
    /^---$/ { n++ }
    n == 1 && /^metadata:[ \t]*$/ { print; keys(); done = 1; next }
    n == 2 && !done { print "metadata:"; keys(); done = 1 }
    { print }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}
