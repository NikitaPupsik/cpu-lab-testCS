SELECT measured_at AS measured_at_utc, random_value,
       TIMESTAMPDIFF(SECOND, LAG(measured_at) OVER (ORDER BY measured_at), measured_at)
         AS seconds_since_previous
FROM random_measurements
ORDER BY measured_at DESC LIMIT 20;
