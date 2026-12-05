SELECT
    job_location,
    COUNT (*) AS count
FROM {{ ref('job_postings')}}
GROUP BY job_location
ORDER BY count DESC
LIMIT 10;