/* return data matching this description, including identifying and cleaning all invalid values. You must match all column names and description criteria. Your output should be a DataFrame named 'clean_branch_data'.*/

WITH cleaned_rooms AS (
    SELECT
        id,
        CASE 
            WHEN UPPER(TRIM(location)) IN ('EMEA', 'NA', 'LATAM', 'APAC') THEN UPPER(TRIM(location))
            ELSE 'Unknown'
        END AS location,
        CASE 
            WHEN TRIM(total_rooms::TEXT) ~ '^[0-9]+$' AND TRIM(total_rooms::TEXT)::INT BETWEEN 1 AND 400 THEN TRIM(total_rooms::TEXT)::INT
            ELSE 100
        END AS total_rooms,
        staff_count,
        CASE 
            WHEN TRIM(opening_date::TEXT) ~ '^[0-9]+$' AND TRIM(opening_date::TEXT)::INT BETWEEN 2000 AND 2023 THEN TRIM(opening_date::TEXT)::INT
            ELSE 2023
        END AS opening_date,
        CASE 
            WHEN LOWER(TRIM(target_guests)) LIKE 'b%' THEN 'Business'
            ELSE 'Leisure'
        END AS target_guests
    FROM branch
)
SELECT
    id,
    location,
    total_rooms,
    CASE 
        WHEN staff_count IS NULL OR TRIM(staff_count::TEXT) !~ '^[0-9]+$' OR TRIM(staff_count::TEXT)::INT <= 0 THEN ROUND(total_rooms * 1.5)::INT
        ELSE TRIM(staff_count::TEXT)::INT
    END AS staff_count,
    opening_date,
    target_guests
FROM cleaned_rooms;


/*Calculate the average and maximum duration for each branch and service.
Your output should be a DataFrame named 'average_time_service'
It should include the columns service_id, branch_id, avg_time_taken and max_time_taken
Values should be rounded to two decimal places where appropriate.*/

SELECT service_id, branch_id, ROUND(AVG(time_taken)::NUMERIC,2) AS avg_time_taken,
ROUND(MAX(time_taken)::NUMERIC,2) AS max_time_taken
FROM request 
GROUP BY service_id, branch_id;


/*return the description of the service, the id and location of the branch, the id of the request as request_id and the rating for the services and locations of interest to the management team.
Your output should be a DataFrame named 'target_hotels'.*/

SELECT
    TRIM(s.description) AS description,
    b.id,
    UPPER(TRIM(b.location)) AS location,
    r.id AS request_id,
    r.rating
FROM request AS r
INNER JOIN service AS s 
    ON r.service_id::TEXT = s.id::TEXT
INNER JOIN branch AS b 
    ON r.branch_id::TEXT = b.id::TEXT
WHERE INITCAP(TRIM(s.description)) IN ('Meal', 'Laundry')
  AND UPPER(TRIM(b.location)) IN ('EMEA', 'LATAM');


  /*get service and branch information where the average rating for the branch and service combination is lower than 4.5 - the target set by management.
Your output should be a DataFrame named 'average_rating'
It should return the service_id and branch_id, and the average rating (avg_rating)
Values should be rounded to 2 decimal places where appropriate.*/

select service_id, branch_id, ROUND(AVG(rating)::NUMERIC, 2) as avg_rating
from request 
group by service_id, branch_id
having avg(rating)<4.5;