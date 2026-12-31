/*
Project: Delivery Logistics Performance Analytics
Source: Logistics & Delivery Performance Tracker/data/Delivery_Logistics.csv
Source schema: 15 columns verified from the committed CSV header.

Purpose:
  1. Create a SQL Server raw landing table that preserves source values.
  2. Provide post-load validation for row counts, missing values, candidate-key
     duplicates, numeric conversion and the two known corrupted duration fields.

Import with SSIS:
  - Flat File Connection Manager: CSV, comma delimiter, header row enabled,
    text qualifier double quote, UTF-8 encoding.
  - Data Flow: Flat File Source -> OLE DB Destination (fast load).
  - Map the 15 source columns in header order to stg.DeliveryLogisticsRaw.
  - Land every column as NVARCHAR first. This intentionally preserves the
    timestamp-like values found in delivery_time_hours and expected_time_hours.
  - Run the validation queries below after the load.

Important source observations:
  - delivery_id is not unique in the first inspected source rows (250.99 appears
    more than once with different partners). Do not use it as a primary key
    without further investigation.
  - delivery_time_hours and expected_time_hours contain values formatted like
    1970-01-01 00:00:00.000000008 in the committed CSV. The README says these
    fields were corrupted on import and excluded from dashboard analysis.
  - No date field is present in the 15-column source header.
  - This script does not claim that SSIS has been executed.
*/

IF DB_ID(N'DeliveryLogisticsPortfolio') IS NULL
    CREATE DATABASE DeliveryLogisticsPortfolio;
GO

USE DeliveryLogisticsPortfolio;
GO

IF SCHEMA_ID(N'stg') IS NULL
    EXEC(N'CREATE SCHEMA stg');
GO

IF OBJECT_ID(N'stg.DeliveryLogisticsRaw', N'U') IS NULL
BEGIN
    CREATE TABLE stg.DeliveryLogisticsRaw
    (
        delivery_id          NVARCHAR(100) NULL,
        delivery_partner     NVARCHAR(200) NULL,
        package_type         NVARCHAR(200) NULL,
        vehicle_type         NVARCHAR(100) NULL,
        delivery_mode        NVARCHAR(100) NULL,
        region               NVARCHAR(100) NULL,
        weather_condition    NVARCHAR(100) NULL,
        distance_km          NVARCHAR(100) NULL,
        package_weight_kg    NVARCHAR(100) NULL,
        delivery_time_hours  NVARCHAR(100) NULL,
        expected_time_hours  NVARCHAR(100) NULL,
        delayed              NVARCHAR(20) NULL,
        delivery_status      NVARCHAR(100) NULL,
        delivery_rating      NVARCHAR(100) NULL,
        delivery_cost        NVARCHAR(100) NULL
    );
END;
GO

/* 1. Load profile and candidate-key profile */
SELECT
    COUNT_BIG(*) AS LoadedRows,
    COUNT_BIG(DISTINCT NULLIF(LTRIM(RTRIM(delivery_id)), N'')) AS DistinctDeliveryIds,
    SUM(CASE WHEN NULLIF(LTRIM(RTRIM(delivery_id)), N'') IS NULL THEN 1 ELSE 0 END) AS MissingDeliveryIds
FROM stg.DeliveryLogisticsRaw;
GO

/* 2. Duplicate delivery_id values. Treat this as a diagnostic, not proof of bad data. */
SELECT
    LTRIM(RTRIM(delivery_id)) AS delivery_id,
    COUNT_BIG(*) AS RowsForId,
    COUNT(DISTINCT NULLIF(LTRIM(RTRIM(delivery_partner)), N'')) AS PartnerCount
FROM stg.DeliveryLogisticsRaw
WHERE NULLIF(LTRIM(RTRIM(delivery_id)), N'') IS NOT NULL
GROUP BY LTRIM(RTRIM(delivery_id))
HAVING COUNT_BIG(*) > 1
ORDER BY RowsForId DESC, delivery_id;
GO

/* 3. Blank/null counts for each source column */
SELECT v.ColumnName, SUM(v.BlankOrNullFlag) AS BlankOrNullRows
FROM stg.DeliveryLogisticsRaw AS r
CROSS APPLY (VALUES
    (N'delivery_id', CASE WHEN NULLIF(LTRIM(RTRIM(r.delivery_id)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'delivery_partner', CASE WHEN NULLIF(LTRIM(RTRIM(r.delivery_partner)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'package_type', CASE WHEN NULLIF(LTRIM(RTRIM(r.package_type)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'vehicle_type', CASE WHEN NULLIF(LTRIM(RTRIM(r.vehicle_type)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'delivery_mode', CASE WHEN NULLIF(LTRIM(RTRIM(r.delivery_mode)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'region', CASE WHEN NULLIF(LTRIM(RTRIM(r.region)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'weather_condition', CASE WHEN NULLIF(LTRIM(RTRIM(r.weather_condition)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'distance_km', CASE WHEN NULLIF(LTRIM(RTRIM(r.distance_km)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'package_weight_kg', CASE WHEN NULLIF(LTRIM(RTRIM(r.package_weight_kg)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'delivery_time_hours', CASE WHEN NULLIF(LTRIM(RTRIM(r.delivery_time_hours)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'expected_time_hours', CASE WHEN NULLIF(LTRIM(RTRIM(r.expected_time_hours)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'delayed', CASE WHEN NULLIF(LTRIM(RTRIM(r.delayed)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'delivery_status', CASE WHEN NULLIF(LTRIM(RTRIM(r.delivery_status)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'delivery_rating', CASE WHEN NULLIF(LTRIM(RTRIM(r.delivery_rating)), N'') IS NULL THEN 1 ELSE 0 END),
    (N'delivery_cost', CASE WHEN NULLIF(LTRIM(RTRIM(r.delivery_cost)), N'') IS NULL THEN 1 ELSE 0 END)
) AS v(ColumnName, BlankOrNullFlag)
GROUP BY v.ColumnName
HAVING SUM(v.BlankOrNullFlag) > 0
ORDER BY v.ColumnName;
GO

/* 4. Numeric conversion exceptions for fields expected to be numeric */
SELECT *
FROM stg.DeliveryLogisticsRaw
WHERE
    (NULLIF(LTRIM(RTRIM(distance_km)), N'') IS NOT NULL
        AND TRY_CONVERT(DECIMAL(18, 3), distance_km) IS NULL)
 OR (NULLIF(LTRIM(RTRIM(package_weight_kg)), N'') IS NOT NULL
        AND TRY_CONVERT(DECIMAL(18, 3), package_weight_kg) IS NULL)
 OR (NULLIF(LTRIM(RTRIM(delivery_rating)), N'') IS NOT NULL
        AND TRY_CONVERT(DECIMAL(9, 2), delivery_rating) IS NULL)
 OR (NULLIF(LTRIM(RTRIM(delivery_cost)), N'') IS NOT NULL
        AND TRY_CONVERT(DECIMAL(18, 4), delivery_cost) IS NULL);
GO

/* 5. Inspect the two duration columns without coercing their malformed values */
SELECT
    delivery_time_hours,
    COUNT_BIG(*) AS RowsWithValue
FROM stg.DeliveryLogisticsRaw
GROUP BY delivery_time_hours
ORDER BY RowsWithValue DESC;
GO

SELECT
    expected_time_hours,
    COUNT_BIG(*) AS RowsWithValue
FROM stg.DeliveryLogisticsRaw
GROUP BY expected_time_hours
ORDER BY RowsWithValue DESC;
GO

/* 6. Domain checks for categorical flags and statuses */
SELECT delayed, COUNT_BIG(*) AS RowsForValue
FROM stg.DeliveryLogisticsRaw
GROUP BY delayed
ORDER BY delayed;

SELECT delivery_status, COUNT_BIG(*) AS RowsForValue
FROM stg.DeliveryLogisticsRaw
GROUP BY delivery_status
ORDER BY delivery_status;
GO
