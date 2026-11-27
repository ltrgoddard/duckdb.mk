# tables/SCHEMA.md: each model's source, reads and columns, then the queries
# in CONTEXT, oldest first; made again when a model or the plan changes
mkdir -p models/g && echo "select 1 as id, 'x' as name" > models/a.sql
echo "from a" > models/g/b.sql && touch -t 202001010000 models/a.sql
t "a schema builds its models" \
  "tables/a.parquet tables/g/b.parquet tables/SCHEMA.md" tables/SCHEMA.md
is "a model" "$(grep -A1 '^`g.b`' tables/SCHEMA.md)" \
  '`g.b`, from `models/g/b.sql`, reads `main.a`:
id INTEGER, name VARCHAR'
echo "from g.b" > models/c.sql
t "a new model" "tables/c.parquet tables/SCHEMA.md" tables/SCHEMA.md
is "oldest query first" \
  "$(grep -o '^`models/.*`:' tables/SCHEMA.md | tr -d '`' | xargs)" \
  "models/a.sql: models/g/b.sql: models/c.sql:"
t "no-op" "" tables/SCHEMA.md
touch tables/plan.mk
t "no queries" "tables/SCHEMA.md" tables/SCHEMA.md CONTEXT=
is "tables only" "$(grep -c '^## ' tables/SCHEMA.md)" "1"
