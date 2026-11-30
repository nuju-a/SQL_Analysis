SELECT
    *
FROM
    md_water_services.employee
;
DROP TABLE employee_copy;
-- This begins the tutorial part of the Maji_Ndogo Pt 2 Analysis
-- i create a copy the table am primarily working with 
CREATE TABLE
    employee_copy AS
SELECT
    *
FROM
    md_water_services.employee
;
-- my analysis begins from this point on the copy table
SELECT
    CONCAT(
        LOWER(REPLACE(employee_name,' ','.')),
        '@',
        'ndogowater.gov'
    ) AS email
    FROM
        md_water_services.employee_copy
    ;
    -- the table had null values as email, the above gives provides these with 
    -- company format and below we update the entire email column
    
    UPDATE 
        employee_copy
    SET email = CONCAT(
        LOWER(REPLACE(employee_name,' ','.')),
        '@',
        'ndogowater.gov'
    ),
  phone_number = RTRIM(LTRIM(phone_number))
    ;
-- turning SQL SAFE MODE OFF FOR THE ABOVE TO WORK
SET SQL_SAFE_UPDATES = 0; 
-- we notice the phone number contains an extra string using 
-- length to cofirm,the we apply trim
SELECT
   LENGTH(RTRIM(LTRIM(phone_number)))AS phone_lenght
FROM 
    md_water_services.employee_copy
;
-- running a function to find out how many works live in each town
SELECT
    town_name,
    COUNT(*) AS employee_count
FROM
    md_water_services.employee_copy
    
GROUP BY
    town_name
ORDER BY
    employee_count DESC
;
-- finding top3 employee with highest visit

SELECT
    COUNT(*)visit_count,
    assigned_employee_id
FROM 
    md_water_services.visits
GROUP BY
  assigned_employee_id
ORDER BY
    visit_count DESC
LIMIT 3
;
-- Looking up the top 3 employee info
SELECT
    COUNT(*) AS visit_count,
    mdv.assigned_employee_id,
    mde.employee_name,
    mde.phone_number,
    mde.email,
    mde.address
FROM 
    md_water_services.visits AS mdv
INNER JOIN
    md_water_services.employee_copy AS mde
ON
    mde.assigned_employee_id = mdv.assigned_employee_id
GROUP BY
    mdv.assigned_employee_id,
    mde.employee_name,
    mde.phone_number,
    mde.email,
    mde.address
ORDER BY
    visit_count ASC
-- LIMIT 3
;

-- querying count for number of records per town
SELECT
     town_name,
     COUNT(*) AS records_per_town
FROM
    md_water_services.location
GROUP BY
    town_name
;    
-- QUERY count for number of records per province
SELECT
    province_name,
    COUNT(*) AS records_per_province
FROM
    md_water_services.location
GROUP BY
    province_name
;
-- Query with both result using window function
SELECT
    province_name,
    town_name,
    COUNT(*)  AS records_per_town
FROM
    md_water_services.location
GROUP BY
    province_name,
    town_name
ORDER BY
    province_name,
    records_per_town DESC
;

-- Query for number sources for each location type
SELECT
    location_type,
    COUNT(*) AS number_source
FROM
    md_water_services.location
GROUP BY
    location_type 
;
SELECT
    *
FROM
    md_water_services.visits
;
-- How many people in total were surved in our water_source table
SELECT
    SUM(number_of_people_served) AS total_people
FROM
    md_water_services.water_source
;

-- How many wells, taps and river there are
SELECT
    type_of_water_source,
    COUNT(*) AS number_served
FROM
    md_water_services.water_source
GROUP BY
    type_of_water_source
;
-- Average number of people served by each source
SELECT
    type_of_water_source,
    COUNT(*) AS number_served,
    ROUND(AVG(number_of_people_served),0)  AS avg_served
FROM
    md_water_services.water_source
GROUP BY
    type_of_water_source
ORDER BY
    avg_served
;
-- Total number of people served by each water source type and its percentage
-- with rank
SELECT
    type_of_water_source,
    SUM(number_of_people_served) AS total_number_served,
    ROUND(((SUM(number_of_people_served)/27628140) * 100),0) AS percentage,
    RANK() OVER (ORDER BY SUM(number_of_people_served) DESC) AS ranking
FROM
    md_water_services.water_source
WHERE
    type_of_water_source != 'tap_in_home'
GROUP BY
    type_of_water_source
ORDER BY
    total_number_served DESC,
    percentage
;
-- Ranking by source id.
SELECT
   source_id,
   type_of_water_source,
  number_of_people_served,
   DENSE_RANK() OVER (PARTITION BY type_of_water_source
   ORDER BY number_of_people_served  DESC) AS ranking
FROM
    md_water_services.water_source
WHERE
    type_of_water_source != 'tap_in_home'
GROUP BY
    source_id,
    type_of_water_source

ORDER BY
    type_of_water_source ASC,
    ranking ASC
;
-- Analyzing the visit column
-- differnce in days of survey
SELECT
    MIN(time_of_record) AS least_date,
    MAX(time_of_record) AS max_record,
    DATEDIFF(MAX(time_of_record),MIN(time_of_record)) AS difference_in_days
FROM
    md_water_services.visits
;
-- average queue time
SELECT
   ROUND((AVG(time_in_queue)),0) AS averagetime_in_queue
FROM
    md_water_services.visits
WHERE
    time_in_queue > 0
;
-- aggregating data by day
SELECT
    DAYNAME(time_of_record) AS days_of_the_week,
    ROUND((AVG(time_in_queue)),0) AS averagetime_in_queue
FROM
    md_water_services.visits
WHERE
    time_in_queue > 0
GROUP BY
   DAYNAME(time_of_record)
;
-- actual time for water collection
SELECT
    TIME_FORMAT(TIME(time_of_record), '%H:00') AS hour_of_day,
    ROUND((AVG(time_in_queue)),0) AS averagetime_in_queue
FROM
    md_water_services.visits
WHERE
    time_in_queue > 0
GROUP BY
   TIME_FORMAT(TIME(time_of_record), '%H:00')
ORDER BY
   hour_of_day ASC
; 
-- Format DIRECTLY giving in tutorial but completed by me.
SELECT
TIME_FORMAT(TIME(time_of_record), '%H:00') AS hour_of_day,
-- Sunday
ROUND(AVG(
CASE
WHEN DAYNAME(time_of_record) = 'Sunday' THEN time_in_queue
ELSE NULL
END
),0) AS Sunday,
-- Monday
ROUND(AVG(
CASE
WHEN DAYNAME(time_of_record) = 'Monday' THEN time_in_queue
ELSE NULL
END
),0) AS Monday,

-- Tuesday
ROUND(AVG(
CASE
WHEN DAYNAME(time_of_record) = 'Tuesday' THEN time_in_queue
ELSE NULL
END
),0) AS Tuesday,

-- Wednesday
ROUND(AVG(
CASE
WHEN DAYNAME(time_of_record) = 'Wednesday' THEN time_in_queue
ELSE NULL
END
),0) AS Wednesday,

-- Thursday
ROUND(AVG(
CASE
WHEN DAYNAME(time_of_record) = 'Thursday' THEN time_in_queue
ELSE NULL
END
),0) AS Thursday,

-- Friday
ROUND(AVG(
CASE
WHEN DAYNAME(time_of_record) = 'Friday' THEN time_in_queue
ELSE NULL
END
),0) AS Friday,

-- Saturday
ROUND(AVG(
CASE
WHEN DAYNAME(time_of_record) = 'Saturday' THEN time_in_queue
ELSE NULL
END
),0) AS Saturday

FROM
visits
WHERE
time_in_queue != 0 -- this excludes other sources with 0 queue times
GROUP BY
hour_of_day
ORDER BY
hour_of_day
;   