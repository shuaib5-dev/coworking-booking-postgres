# Learning Log

## Day 1: Setup (Dec 9, 2026)

### 1. Installed PostgreSQL 18.7
Installed the server, pgAdmin 4 and command line tools. Skipped Stack Builder.

### 2. Checked the version
```sql
select version();
```
```text
 PostgreSQL 18.7 on x86_64-windows, compiled by msvc-19.44.35230, 64-bit
```

### 3. Checked the date
```sql 
select now();
```
```text
 2026-12-09 13:05:21.112955+05:30
```

### 4. Created the database
```sql 
create database coworking;
```
```text
CREATE DATABASE
```


### 5. View the created databases
```sql
\l
```
```text
                                                            List of databases
   Name    |  Owner   | Encoding | Locale Provider |      Collate       |       Ctype        | Locale | ICU Rules |   Access privileges
-----------+----------+----------+-----------------+--------------------+--------------------+--------+-----------+-----------------------
 coworking | postgres | UTF8     | libc            | English_India.1252 | English_India.1252 |        |           |
 postgres  | postgres | UTF8     | libc            | English_India.1252 | English_India.1252 |        |           |
 template0 | postgres | UTF8     | libc            | English_India.1252 | English_India.1252 |        |           | =c/postgres          +
           |          |          |                 |                    |                    |        |           | postgres=CTc/postgres
 template1 | postgres | UTF8     | libc            | English_India.1252 | English_India.1252 |        |           | =c/postgres          +
           |          |          |                 |                    |                    |        |           | postgres=CTc/postgres
```

### 6.Connected to database
```sql
\c coworking
```
```text
You are now connected to database "coworking" as user "postgres".
```

### 7.Created extension 
```sql
create extension if not exists btree_gist;
```
```text
CREATE EXTENSION
```

#### 8.Verified extension
```sql
\dx
```
```text
                                    List of installed extensions
    Name    | Version | Default version |   Schema   |                  Description
------------+---------+-----------------+------------+-----------------------------------------------
 btree_gist | 1.8     | 1.8             | public     | support for indexing common datatypes in GiST
 plpgsql    | 1.0     | 1.0             | pg_catalog | PL/pgSQL procedural language
```

## Notes
```text
I learned what is btree_gist:
btree_gist is an official PostgreSQL extension that allows standard scalar data types (like integers, text, and timestamps) to be used inside GiST (Generalized Search Tree) indexes
``