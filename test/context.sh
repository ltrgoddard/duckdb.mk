# make context: AGENTS.md is kept to its marker line, then each model's
# source, reads and columns, and the queries in CONTEXT, oldest first
mkdir -p models/g && echo "select 1 as id, 'x' as name" > models/a.sql
echo "from a" > models/g/b.sql && touch -t 202001010000 models/a.sql
printf '# Project\n\nNotes.\n' > AGENTS.md
t "build" "tables/a.parquet tables/g/b.parquet"
echo "from g.b" > models/c.sql
$MAKE -s context >/dev/null
is "the notes stay" "$(head -3 AGENTS.md)" "$(printf '# Project\n\nNotes.')"
is "a model" "$(grep -A1 '^`g.b`' AGENTS.md)" '`g.b`, from `models/g/b.sql`, reads `main.a`:
id INTEGER, name VARCHAR'
is "a model not built" "$(grep -A1 '^`main.c`' AGENTS.md | tail -1)" "not built"
is "oldest query first" "$(grep -o '^`models/.*`:' AGENTS.md | tr -d '`' | xargs)" \
  "models/a.sql: models/g/b.sql: models/c.sql:"
a=$(cat AGENTS.md); $MAKE -s context >/dev/null
is "the same twice" "$(cat AGENTS.md)" "$a"
$MAKE -s context CONTEXT= >/dev/null
is "no queries" "$(grep -c '^## ' AGENTS.md)" "1"
