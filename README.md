# Oslo City Bike (Bysykkel) Usage Analysis, October 2026
An analysis of Oslo City Bike trips to understand when, where, and how people use the service, and how weather affects ridership. The project starts with exploratory analysis in Python (pandas, matplotlib), then adds daily weather data and examines demand patterns from an urban mobility perspective. Key questions were also repeated in PostgreSQL to demonstrate SQL skills.

## Questions
1. When is the service busiest (hour and weekday)?
2. Do weekdays and weekends look different?
3. Which stations are the most popular?
4. How long is a typical trip?
5. How does weather (temperature and rain) affect daily ridership?
6. Do the morning and evening peaks change on rainy days?

## Data
- Source for bike data: [Oslo City Bike open data](https://oslobysykkel.no/en/open-data)
- Licence: https://data.norge.no/nlod/no/2.0#_2_lisens
- Source for weather data: [Frost API (Norwegian Meteorological Institute)](https://frost.met.no/index.html)
- Period: 1 October 00:00 to 31 October 23:56, Oslo time
- Size: 114,348 trips, 13 columns
- Timestamps were in UTC, so I converted them to Europe/Oslo (clocks changed on 25 October).

## Process
The raw weekday totals suggested Friday was the busiest day. October 2026 has five Thursdays, Fridays, and Saturdays but only four of every other day, so I compared average trips per day instead. After the adjustment, weekday use was fairly steady (about 4,014 to 4,478 trips a day, with Wednesday slightly ahead), and the real difference was between weekdays and the weekend.
Weather data came from the Frost API (Norwegian Meteorological Institute), using the Blindern station (SN18700) in Oslo. I pulled daily mean temperature and daily precipitation for October 2026. The weather data was joined to the trips on date. 31 October had no complete weather records, so those 2,689 trips were dropped. The final analysis uses 111,659 trips from 1–30 October.

## Cleaning and decisions
- Timestamps mixed formats (with and without fractional seconds), so I parsed them with `format='ISO8601'`.
- I created the columns `hour`, `weekday`, and `duration_min`.
- About 590 values were missing in each of the two station description columns (under 1%). I didn't use those columns.
- **Short trips:** 96 trips under 1 minute (0.084%), all between different docks.
- **Long trips:** 7 trips over 180 minutes (0.006%), all between different docks.
- **Decision:** I kept both groups. Removing the long trips changes the mean by about 0.016 minutes, and removing the short ones by about 0.008. The cause of the short trips is unclear, and the operator may want to look at them.
- **Same-station trips:** 1,217 (about 1.1%). None lasted under 1.5 minutes, and their median duration was 14 minutes against 8.1 for all trips. They look like real round trips, so I kept them.

## Findings

### 1. When is the service busiest?
- Trips peak at 8:00 (12,269) and 16:00 (12,562). The evening peak is wider, with trips staying high from 15:00 to 18:00.
- There were no trips between 2:00 and 4:00, and only 10 at 1:00.
- On average, weekdays have about 4,014 to 4,478 trips a day, Saturday about 2,475, and Sunday about 2,038.

![Trips by hour](trips_by_hour.png)

### 2. Do weekdays and weekends differ?
- At 8:00, a typical weekday has about 543 trips and a weekend day about 37. At 16:00 it's about 496 against 183.
- Weekends have no morning peak, and instead a broad plateau of about 150 to 190 trips an hour around midday.
- At midnight, the weekend is higher (about 156 against 54).
- This is consistent with commuting on weekdays, though the data shows when people ride, not why.

![Weekday vs weekend avg](weekday%20vs%20weekend%20avg.png)

### 3. Which stations are the most popular?
- There are 267 stations, and station names and IDs match one-to-one.
- The top 10 start stations (Ringnes Park first, with 1,485 trips) have about 1,100 to 1,500 trips each and make up about 11.5% of all trips, against about 3.7% if trips were spread evenly.
- The order inside the top 10 is too close to call. The bottom 10 stations have only 19 to 85 trips.

![Top start stations](top_start_stations.png)

### 4. How long is a typical trip?
- The median is about 8.1 minutes, and the middle half of trips last between 5.5 and 11.9 minutes. The mean is about 10.1.

### 5. How does weather affect ridership? 

Daily mean temperature has a moderate positive relationship with the number of trips (correlation ≈ +0.39). Precipitation has a moderate negative relationship (correlation ≈ –0.32).

Weather affects weekends more than weekdays. Rain, in particular, reduces weekend trips more than weekday trips. This fits with leisure trips being more discretionary than regular commuting trips.

![Daily bike trips vs precipitation](trips_vs_prec.png)  ![Daily bike trips vs temperature](trips_vs_temp.png)

### 6. Do the peaks change on rainy days? 

Yes. On days with more than 1 mm of rain, the main peak hours drop by roughly 25–41%:

- 08:00 falls by about 41%
- 16:00 falls by about 29%

The classic double-peak shape (morning and evening) is still visible on rainy days, but both peaks are lower. The morning peak is the most sensitive to rain.

![Average hourly trips on dry vs rainy days](hourly_dry_vs_rainy.png)
### SQL analysis (PostgreSQL) cross-check

I loaded the cleaned trip data and the daily weather summary into PostgreSQL and repeated several of the key questions in SQL:

- Total trips and date range
- Trips per day
- Average trip duration by hour
- Top 10 start stations
- Trips on rainy vs dry days (using a JOIN on date)

The SQL results matched the pandas analysis (67,047 trips on dry days and 44,612 on rainy days). This was a useful check that the findings are consistent across tools.

## Limitations
- One month of data, so no seasonal effects.
- Weekend weather correlations are based on only 8 days.
- The data shows when people ride, not why.
- Station capacity and bike availability were not included.
- Weather was taken from a single central station (Blindern) and applied to all trips city-wide.

## Next steps
- Add more months and weather data.
- Build a model that predicts hourly trips.

## How to run
1. Download the bike data from the link above.
2. Get a free client ID from the Frost API (link above) and put it where the notebook says `YOUR_CLIENT_ID`.
3. Install the packages: `pip install pandas matplotlib` (pandas 2.x is needed).
4. Open the notebook in Jupyter and run all cells.
5. Run the SQL queries in PostgreSQL.
