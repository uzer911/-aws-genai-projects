
-- 1. Setup the Schema for the Log Files
DROP TABLE IF EXISTS applications_logs;

CREATE EXTERNAL TABLE applications_logs (
  date_time STRING,      -- Group 1: Matches '2025-07-01 23:38:02'
  location STRING,       -- Group 2: Matches 'EU'
  bytes STRING,          -- Group 3: Matches '1480'
  request_ip STRING,     -- Group 4: Matches '97.61.46.24'
  method STRING,         -- Group 5: Matches 'DELETE'
  host STRING,           -- Group 6: Matches 'olson-campbell.com'
  uri STRING,            -- Group 7: Matches '/static/main.css'
  status STRING,         -- Group 8: Matches '500'
  referrer STRING,       -- Group 9: Matches 'https://...'
  os STRING,             -- Group 10: Matches 'some-data(Windows 11'
  browser STRING,        -- Group 11: Matches 'Chrome 121.0)'
  browser_version STRING -- Group 12: Matches '%20Chrome/121.0'
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
  /* This regex precisely captures 12 groups to match the schema above */
  "input.regex" = "^([^ ]+ [^ ]+) ([^ ]+) ([^ ]+) ([^ ]+) ([^ ]+) ([^ ]+) ([^ ]+) ([^ ]+) ([^ ]+) ([^\\(]+\\([^;]+) ([^%]+) (.+)$"
)
LOCATION 's3://elasticmapreduceserverless/data/';

---
-- 2. Process and Export the Data
-- This version extracts the clean OS name and saves it to S3
INSERT OVERWRITE DIRECTORY 's3://elasticmapreduceserverless/output/os_requests/'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
SELECT
  -- Transform 'some-data(Windows 11' -> 'Windows 11'
  REGEXP_EXTRACT(os, '.*\\((.*)', 1) AS cleaned_os,
  COUNT(*) AS total_count
FROM applications_logs
WHERE date_time BETWEEN '2014-07-05' AND '2025-08-05'
GROUP BY REGEXP_EXTRACT(os, '.*\\((.*)', 1);