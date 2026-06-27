CREATE TABLE fact_bookings (
    booking_date DATE,
    booking_time TIME,
    booking_id VARCHAR(50),
    booking_status VARCHAR(50),
    customer_id VARCHAR(50),
    vehicle_type VARCHAR(50),
    pickup_location VARCHAR(100),
    drop_location VARCHAR(100),
    avg_vtat DECIMAL(15,10),
    avg_ctat DECIMAL(15,10),
    cancelled_rides_customer INT,
    reason_cancelling_customer VARCHAR(255),
    cancelled_rides_driver INT,
    driver_cancellation_reason VARCHAR(255),
    incomplete_rides INT,
    incomplete_rides_reason VARCHAR(255),
    booking_value DECIMAL(10,2),
    ride_distance DECIMAL(10,2),
    driver_ratings DECIMAL(15,10),
    customer_rating DECIMAL(15,10),
    payment_method VARCHAR(50),
    booking_month VARCHAR(20),
    day_of_week VARCHAR(20),
    hour_of_day INT
);

COPY fact_bookings 
FROM 'C:/Users/Public/Projects/Uber/Data/NCR_RIDE_CLEAN.csv' 
WITH (FORMAT CSV, HEADER true, DELIMITER ',');

SELECT COUNT(*) AS total_rows FROM fact_bookings;

-- Q1. DISTRIBUTION OF BOOKING STATUS
SELECT 
    booking_status,
    COUNT(booking_id) AS total_bookings,
    ROUND(
        COUNT(booking_id) * 100.0 / SUM(COUNT(booking_id)) OVER(), 
        2
    ) AS percentage
FROM fact_bookings
GROUP BY booking_status
ORDER BY total_bookings DESC;

-- Q2. DRIVER CANCELLATION REASON
SELECT 
    driver_cancellation_reason, 
    COUNT(*) AS total_cancellations
FROM fact_bookings
WHERE booking_status IN ('Cancelled by Driver', 'Cancelled By Driver')
GROUP BY driver_cancellation_reason

-- Q3. CUSTOMER CANCELLATION REASON
SELECT 
    reason_cancelling_customer, 
    COUNT(*) AS total_cancellations
FROM fact_bookings
WHERE booking_status IN ('Cancelled by Customer', 'Cancelled By Customer')
GROUP BY reason_cancelling_customer
ORDER BY total_cancellations DESC;

-- Q4. BUSY HOURS (HIGHEST DEMAND)
SELECT 
    day_of_week,
    hour_of_day,
    COUNT(booking_id) AS total_completed_rides,
    SUM(booking_value) AS total_revenue,
    ROUND(AVG(booking_value), 2) AS avg_ticket_size
FROM fact_bookings
WHERE booking_status = 'Completed'
GROUP BY day_of_week, hour_of_day
ORDER BY total_revenue DESC
LIMIT 10;

-- Q5. REVENUE DISTRIBUTION ACROSS VEHICLES
SELECT 
    vehicle_type,
    COUNT(booking_id) AS total_rides,
    SUM(booking_value) AS total_revenue,
    ROUND(AVG(ride_distance), 2) AS avg_distance,
    ROUND(
        SUM(booking_value) / NULLIF(SUM(ride_distance), 0), 
        2
    ) AS revenue_per_km
FROM fact_bookings
WHERE booking_status = 'Completed'
GROUP BY vehicle_type
ORDER BY total_revenue DESC;

-- Q6. WHAT ARE THE TOP 5 FREQUENTLY COMPLETED ROUTES
SELECT 
    pickup_location,
    drop_location,
    COUNT(booking_id) AS total_completed_rides,
    ROUND(AVG(booking_value), 2) AS avg_route_revenue,
    ROUND(AVG(ride_distance), 2) AS avg_route_distance
FROM fact_bookings
WHERE booking_status = 'Completed'
GROUP BY pickup_location, drop_location
ORDER BY total_completed_rides DESC
LIMIT 5;

-- Q7. WHICH VEHICLE TYPES ARE UNDERPERFORMING
SELECT 
    vehicle_type,
    ROUND(AVG(ride_distance), 2) AS avg_distance,
    ROUND(AVG(avg_ctat), 2) AS avg_customer_wait_time,
    ROUND(AVG(avg_vtat), 2) AS avg_driver_turnaround_time
FROM fact_bookings
GROUP BY vehicle_type
ORDER BY avg_customer_wait_time DESC;

-- Q8. REVENUE DISTRIBUTION AMONG VEHICLES
WITH vehicle_summary AS (
    SELECT 
        vehicle_type,
        COUNT(booking_id) AS total_rides,
        SUM(booking_value) AS gross_revenue
    FROM fact_bookings
    WHERE booking_status = 'Completed'
    GROUP BY vehicle_type
)

SELECT 
    vehicle_type,
    total_rides,
    gross_revenue,
    ROUND(gross_revenue / total_rides, 2) AS average_revenue_per_ride
FROM vehicle_summary
ORDER BY gross_revenue DESC;