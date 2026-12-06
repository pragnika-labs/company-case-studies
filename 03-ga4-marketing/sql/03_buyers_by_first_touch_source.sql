WITH user_source AS (
  SELECT
    user_pseudo_id,
    ARRAY_AGG(
      STRUCT(traffic_source.source AS source, traffic_source.medium AS medium)
      ORDER BY event_timestamp LIMIT 1
    )[OFFSET(0)] AS first_touch,
    LOGICAL_OR(event_name = 'purchase') AS bought
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  GROUP BY user_pseudo_id
)
SELECT
  first_touch.source AS source,
  first_touch.medium AS medium,
  COUNT(*) AS users,
  COUNTIF(bought) AS buyers,
  ROUND(SAFE_DIVIDE(COUNTIF(bought), COUNT(*)) * 100, 2) AS buyer_pct
FROM user_source
GROUP BY source, medium
ORDER BY users DESC;