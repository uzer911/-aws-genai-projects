Act as a Data Engineer specializing in Big Data. Write a Hive-compatible SQL script to analyze the Google Books 1-gram dataset stored in S3.

 The script should perform the following operations:

Ingestion: Create an external table named ngrams referencing s3://datasets.elasticmapreduce/ngrams/books/20090715/eng-1M/1gram/ using SEQUENCEFILE format and tab delimiters.

Normalization: * Filter for years between 1990 and 2005.

Clean the gram column by converting to lowercase and ensuring it contains only letters/symbols with a minimum length of 3.

Store this in a new table called normalized.

Exploratory Queries: * Find the top 50 most used words overall.

Find the top 50 most used words with more than 10 characters.

Statistical Analysis: * Create a ratios table that calculates the relative popularity (ratio) of each word per year compared to the total word count of that specific year.

Trend Discovery: * Identify the "Breakout Word" of each year (1991–2005) by calculating the highest year-over-year ratio increase (minimum 1,000 occurrences).

Track the specific yearly occurrences of the word 'internet'.

Find the single most popular word for every possible word length.




-- ============================================================
-- Google Books 1-Gram Dataset Analysis
-- Hive-Compatible SQL Script
-- Data Engineer: Big Data Analytics Pipeline
-- Source: s3://datasets.elasticmapreduce/ngrams/books/20090715/eng-1M/1gram/
-- ============================================================


-- ============================================================
-- SECTION 1: INGESTION
-- Create an external table pointing to the S3 SequenceFile data
-- Schema: gram, year, occurrences, pages, books
-- ============================================================

DROP TABLE IF EXISTS ngrams;

CREATE EXTERNAL TABLE ngrams
(gram string, year int, occurrences bigint, pages bigint, books bigint)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS SEQUENCEFILE
LOCATION 's3://datasets.elasticmapreduce/ngrams/books/20090715/eng-1M/1gram/';
-----------------------------------------------------------
DESCRIBE ngrams;
SELECT * FROM ngrams LIMIT 10;
-- ============================================================
-- SECTION 2: NORMALIZATION
-- Filter years 1990–2005, lowercase grams, letters/symbols only,
-- minimum length of 3 characters. Stored as an internal ORC table
-- for optimized downstream querying.
-- ============================================================

DROP TABLE IF EXISTS normalized;

CREATE TABLE normalized
(gram string, year int, occurrences bigint);


INSERT OVERWRITE TABLE normalized
SELECT lower(gram), year, occurrences
FROM ngrams
WHERE year BETWEEN 1990 AND 2005
AND gram REGEXP "^[A-Za-z+\'-]{3,}$";


SELECT * FROM normalized LIMIT 20;

A clean version of the data will now be available in the normalized table.
-- ============================================================
-- SECTION 3: EXPLORATORY QUERIES
-- ============================================================

-- ----------------------------------------------------------
-- 3a. Top 50 most used words overall (1990–2005)
-- ----------------------------------------------------------

-- Display the 50 most-used words
SELECT
  gram,
  sum(occurrences) as total_occurrences
FROM normalized
GROUP BY gram
ORDER BY total_occurrences DESC
LIMIT 50;



-- ----------------------------------------------------------
-- 3b. Top 50 most used words with more than 10 characters
-- ----------------------------------------------------------


-- Display the 50 most-used words longer than 10 characters
SELECT
  gram,
  sum(occurrences) as total_occurrences
FROM normalized
WHERE length(gram) > 10
GROUP BY gram
ORDER BY total_occurrences DESC
LIMIT 50;



-- ============================================================
-- SECTION 4: STATISTICAL ANALYSIS — Relative Popularity Ratios
-- For each word/year, calculate its share of total word
-- occurrences in that year: ratio = word_occurrences / year_total
-- ============================================================

DROP TABLE IF EXISTS ratios;

CREATE TABLE ratios
(gram string, year int, occurrences bigint, ratio double);

-----------------------

INSERT OVERWRITE TABLE ratios
SELECT
  a.gram,
  a.year,
  sum(a.occurrences) AS occurrences,
  sum(a.occurrences) / b.total AS ratio
FROM normalized a
JOIN (SELECT year, sum(occurrences) AS total
      FROM normalized
      GROUP BY year) b ON (a.year = b.year)
GROUP BY a.gram, a.year, b.total;


-- ============================================================
-- SECTION 5: TREND DISCOVERY
-- ============================================================

-- ----------------------------------------------------------
-- 5a. Breakout Word of Each Year (1991–2005)
--     Defined as the word with the highest year-over-year
--     ratio increase, with at least 1,000 occurrences in
--     the current year.
-- ----------------------------------------------------------

-- Words that most increased in popularity each year
SELECT year, gram, occurrences, CONCAT(CAST(increase AS INT), 'x increase') as increase FROM
(
  SELECT
    y2.gram,
    y2.year,
    y2.occurrences,
    y2.ratio / y1.ratio as increase,
    rank() OVER (PARTITION BY y2.year ORDER BY y2.ratio / y1.ratio DESC) AS rank
  FROM ratios y2
  JOIN ratios y1 ON y1.gram = y2.gram and y2.year = y1.year + 1
  WHERE
      y2.year BETWEEN 1991 and 2005
  AND y1.occurrences > 1000
  AND y2.occurrences > 1000
) grams
WHERE rank = 1
ORDER BY year;


-- ----------------------------------------------------------
-- 5b. Yearly occurrences of the word 'internet'
-- ----------------------------------------------------------


-- Occurrences of 'internet' in books by year?
SELECT
  year,
  occurrences
FROM ratios
WHERE gram = 'internet'
ORDER BY year;



-- ----------------------------------------------------------
-- 5c. Most popular word for every possible word length
--     (highest total occurrences across 1990–2005)
-- ----------------------------------------------------------

-- Most popular words of each length
SELECT DISTINCT length, gram
FROM
(
  SELECT length(gram) AS length,
  gram,
  rank() OVER (partition by length(gram) order by occurrences desc) AS rank
  FROM ratios
) x
WHERE rank = 1
ORDER BY length;


-- ============================================================
-- END OF SCRIPT
-- ============================================================
