DROP DATABASE IF EXISTS campusx;
CREATE DATABASE campusx;
USE campusx;

select * from flights;
ALTER TABLE flights
ADD COLUMN departure DATETIME,
ADD COLUMN duration_mins INT,
ADD COLUMN arrival DATETIME;

-- DEPARTURE DATETIME
SET SQL_SAFE_UPDATES = 0;
UPDATE flights
SET departure = STR_TO_DATE(
    CONCAT(date_of_journey,' ',dep_time),
    '%Y-%m-%d %H:%i:%s'
);
SET SQL_SAFE_UPDATES = 1;

-- DURATION IN MINUTES
SET SQL_SAFE_UPDATES = 0;

UPDATE flights
SET duration_mins =
REPLACE(SUBSTRING_INDEX(duration,' ',1),'h','')*60 +
CASE
    WHEN SUBSTRING_INDEX(duration,' ',-1)=SUBSTRING_INDEX(duration,' ',1)
    THEN 0
    ELSE REPLACE(SUBSTRING_INDEX(duration,' ',-1),'m','')
END;
SET SQL_SAFE_UPDATES = 1;

-- ARRIVAL DATETIME
SET SQL_SAFE_UPDATES = 0;

UPDATE flights
SET arrival = DATE_ADD(
    departure,
    INTERVAL duration_mins MINUTE
);
SET SQL_SAFE_UPDATES = 1;

-- QUESTIONS

-- 1. Find the month with most number of flights

SELECT MONTHNAME(date_of_journey) AS month_name,
COUNT(*) AS total_flights
FROM flights
GROUP BY MONTH(date_of_journey),MONTHNAME(date_of_journey)
ORDER BY total_flights DESC
LIMIT 1;


-- 2. Which week day has most costly flights

SELECT DAYNAME(date_of_journey) AS weekday,
AVG(price) AS avg_price
FROM flights
GROUP BY DAYNAME(date_of_journey)
ORDER BY avg_price DESC
LIMIT 1;


-- 3. Find number of Indigo flights every month

SELECT MONTHNAME(date_of_journey) AS month_name,
COUNT(*) AS total_flights
FROM flights
WHERE airline='Indigo'
GROUP BY MONTH(date_of_journey),MONTHNAME(date_of_journey)
ORDER BY MONTH(date_of_journey);


-- 4. Find list of all flights that depart between 10AM and 2PM from Delhi to Banglore

SELECT *
FROM flights
WHERE source='Delhi'
AND destination='Banglore'
AND dep_time BETWEEN '10:00:00' AND '14:00:00';


-- 5. Find the number of flights departing on weekends from Bangalore

SELECT COUNT(*) AS total_flights
FROM flights
WHERE source='Banglore'
AND DAYNAME(date_of_journey) IN ('Saturday','Sunday');


-- 6. Calculate the arrival time for all flights

SELECT airline,
dep_time,
TIME(arrival) AS arrival_time
FROM flights;


-- 7. Calculate the arrival date for all flights

SELECT airline,
DATE(arrival) AS arrival_date
FROM flights;


-- 8. Find the number of flights which travel on multiple dates

SELECT COUNT(*) AS total_flights
FROM flights
WHERE DATE(departure) <> DATE(arrival);


-- 9. Calculate average duration of flights between all city pairs

SELECT source,
destination,
TIME_FORMAT(SEC_TO_TIME(AVG(duration_mins)*60),'%kh %im') AS avg_duration
FROM flights
GROUP BY source,destination;


-- 10. Find all flights which departed before midnight but arrived after midnight having only 0 stops

SELECT *
FROM flights
WHERE total_stops='non-stop'
AND DATE(departure) < DATE(arrival);


-- 11. Find quarter wise number of flights for each airline

SELECT airline,
QUARTER(departure) AS quarter_no,
COUNT(*) AS total_flights
FROM flights
GROUP BY airline,QUARTER(departure);


-- 12. Average time duration for flights that have 1 stop vs more than 1 stops

WITH temp AS
(
SELECT *,
CASE
WHEN total_stops='non-stop' THEN 'non-stop'
ELSE 'with-stop'
END AS flight_type
FROM flights
)

SELECT flight_type,
TIME_FORMAT(SEC_TO_TIME(AVG(duration_mins)*60),'%kh %im') AS avg_duration,
AVG(price) AS avg_price
FROM temp
GROUP BY flight_type;


-- 13. Find all Air India flights between 1 Mar 2019 and 10 Mar 2019 originating from Delhi

SELECT *
FROM flights
WHERE airline='Air India'
AND source='Delhi'
AND DATE(departure) BETWEEN '2019-03-01' AND '2019-03-10';


-- 14. Find the longest flight of each airline

SELECT airline,
TIME_FORMAT(SEC_TO_TIME(MAX(duration_mins)*60),'%kh %im') AS longest_duration
FROM flights
GROUP BY airline;


-- 15. Find all pairs of cities having average duration greater than 3 hours

SELECT source,
destination,
TIME_FORMAT(SEC_TO_TIME(AVG(duration_mins)*60),'%kh %im') AS avg_duration
FROM flights
GROUP BY source,destination
HAVING AVG(duration_mins) > 180;


-- 16. Weekday vs Time Grid showing frequency of flights from Banglore to Delhi

SELECT
DAYNAME(departure) AS weekday,

SUM(CASE WHEN HOUR(departure) BETWEEN 0 AND 5 THEN 1 ELSE 0 END) AS '12AM-6AM',
SUM(CASE WHEN HOUR(departure) BETWEEN 6 AND 11 THEN 1 ELSE 0 END) AS '6AM-12PM',
SUM(CASE WHEN HOUR(departure) BETWEEN 12 AND 17 THEN 1 ELSE 0 END) AS '12PM-6PM',
SUM(CASE WHEN HOUR(departure) BETWEEN 18 AND 23 THEN 1 ELSE 0 END) AS '6PM-12AM'

FROM flights
WHERE source='Banglore'
AND destination='Delhi'

GROUP BY DAYOFWEEK(departure),DAYNAME(departure)
ORDER BY DAYOFWEEK(departure);


-- 17. Weekday vs Time Grid showing average flight price from Banglore to Delhi

SELECT
DAYNAME(departure) AS weekday,

AVG(CASE WHEN HOUR(departure) BETWEEN 0 AND 5 THEN price END) AS '12AM-6AM',
AVG(CASE WHEN HOUR(departure) BETWEEN 6 AND 11 THEN price END) AS '6AM-12PM',
AVG(CASE WHEN HOUR(departure) BETWEEN 12 AND 17 THEN price END) AS '12PM-6PM',
AVG(CASE WHEN HOUR(departure) BETWEEN 18 AND 23 THEN price END) AS '6PM-12AM'

FROM flights
WHERE source='Banglore'
AND destination='Delhi'

GROUP BY DAYOFWEEK(departure),DAYNAME(departure)
ORDER BY DAYOFWEEK(departure);