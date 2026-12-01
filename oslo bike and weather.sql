SELECT *
FROM bike_trips
LIMIT 10;

-- Total trips and date range
SELECT 
    COUNT(*) AS total_trips,
    MIN(date) AS first_day,
    MAX(date) AS last_day
FROM bike_trips;

-- Total trips per day
SELECT
    date,
    COUNT (*) AS total_trips
FROM bike_trips
GROUP BY date
ORDER BY date;

-- Average trip duration by hour
SELECT 
hour,
AVG (duration_min) AS avg_duration_min
FROM bike_trips
GROUP BY hour
ORDER BY hour;

--Top 10 start stations
SELECT
start_station_name,
COUNT (*) AS trips
FROM bike_trips
GROUP BY start_station_name
ORDER BY trips DESC
LIMIT 10;

-- Trips on rainy vs dry days (using a JOIN on date)
SELECT 
    is_rainy,
    COUNT(*) AS trips
FROM bike_trips
JOIN daily_weather
    ON bike_trips.date = daily_weather.date
GROUP BY is_rainy;

