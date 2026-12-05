SELECT 
  DATE_TRUNC ('month', search_date) as month,
  search_term,
  COUNT (*) as count

FROM {{ ref('job_postings')}}
GROUP BY month, search_term
ORDER BY month, search_term;