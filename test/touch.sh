# TOUCH=1 takes the tables as built: a stale fingerprint is rewritten from
# the table itself, a fresh one is touched, and a missing table is built
mkdir -p in models && printf 'id\n1\n' > in/x.csv && export DIR=in
echo "from read_csv(getenv('DIR') || '/x.csv')" > models/d.sql
echo "select id % 2 as k, id from read_csv(getenv('DIR') || '/x.csv')" > models/p@k.sql
echo "select count(*) as n from d" > models/e.sql
n() { q "select count(*) from read_parquet('$1')"; }

t "build" "tables/d.parquet tables/e.parquet tables/p" all
printf 'id\n1\n2\n' > in/x.csv
t "stale tables restamped, the rest touched" "tables/d.parquet tables/p" all TOUCH=1
is "the rows as built" "$(n tables/d.parquet) $(n 'tables/p/*/data.parquet')" "1 1"
is "one file a partition" "$(cd tables/p && find . -type f | xargs)" "./k=1/data.parquet"
t "no-op" "" all
rm tables/e.parquet
t "a missing table built" "tables/e.parquet" all TOUCH=1
printf 'id\n1\n2\n3\n' > in/x.csv
t "without TOUCH, a change rebuilds" "tables/d.parquet tables/e.parquet tables/p" all
is "the rows anew" "$(n tables/d.parquet)" "3"
