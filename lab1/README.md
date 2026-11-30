# Lab 1

Variant 3. Information system "Software on the faculty network".

It stores users, computers, licenses, software, distributions, installations and usage logs (7 tables). Every table can be viewed, added to and edited from a console menu. There is also a statistics menu: software popularity, launches per month, expired installations and installed software by computer.

## Running

Start MySQL in Docker:

```
docker run --name lab1-mysql -e MYSQL_ROOT_PASSWORD=root -e MYSQL_DATABASE=faculty_software -p 3306:3306 -d mysql:8.4
```

Load the schema and test data:

```
docker cp schema.sql lab1-mysql:/schema.sql
docker exec lab1-mysql sh -c "mysql -uroot -proot < /schema.sql"
```

Run the program:

```
cabal run
```