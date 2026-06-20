/*=============================================================================
  CUSTOM TOOL 7: Project Cost Query (SQL UDF)
  
  Multi-purpose analytics tool for querying project cost/revenue data
  from the RAW_LOAD table with multi-currency USD conversion.
  
  Supports 12 query types covering all cost, revenue, utilization,
  geography, and manager questions.
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA TOOLS;
USE WAREHOUSE DEMO_WH;

CREATE OR REPLACE FUNCTION QUERY_PROJECT_COSTS(P_QUERY_TYPE VARCHAR, P_FILTER VARCHAR)
RETURNS OBJECT
LANGUAGE SQL
AS
$$
SELECT CASE P_QUERY_TYPE
    WHEN 'total_cost' THEN (
        SELECT OBJECT_CONSTRUCT('query','Total Cost Across All Projects','total_cost_usd', ROUND(SUM(GROSS_CLIENT_CHARGES_USD),0), 'total_cost_local', ROUND(SUM(GROSS_CLIENT_CHARGES),0), 'total_projects', COUNT(DISTINCT PROJECT_CODE), 'total_records', COUNT(*))
        FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS)
    WHEN 'manager_cost' THEN (
        SELECT OBJECT_CONSTRUCT('query','Cost by Manager: '||P_FILTER, 'manager', EMP_NAME, 'total_cost_usd', ROUND(SUM(GROSS_CLIENT_CHARGES_USD),0), 'total_revenue_usd', ROUND(SUM(TOTAL_REVENUE_USD),0), 'projects_managed', COUNT(DISTINCT PROJECT_CODE), 'total_hours', SUM(HOURS_FILLED), 'avg_utilization_pct', ROUND(AVG(UTILIZATION_PCT),1))
        FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS WHERE UPPER(EMP_NAME) LIKE '%'||UPPER(P_FILTER)||'%' GROUP BY EMP_NAME LIMIT 1)
    WHEN 'manager_projects' THEN (
        SELECT OBJECT_CONSTRUCT('query','Projects by Manager: '||P_FILTER, 'manager', EMP_NAME, 'projects_managed', COUNT(DISTINCT PROJECT_CODE), 'project_codes', ARRAY_AGG(DISTINCT PROJECT_CODE), 'countries', ARRAY_AGG(DISTINCT COUNTRY))
        FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS WHERE UPPER(EMP_NAME) LIKE '%'||UPPER(P_FILTER)||'%' GROUP BY EMP_NAME LIMIT 1)
    WHEN 'top5_cost' THEN (
        SELECT OBJECT_CONSTRUCT('query','Top 5 Projects by Cost', 'projects', ARRAY_AGG(OBJECT_CONSTRUCT('project_code', PROJECT_CODE, 'total_cost_usd', COST_USD, 'country', COUNTRY)))
        FROM (SELECT PROJECT_CODE, ROUND(SUM(GROSS_CLIENT_CHARGES_USD),0) as COST_USD, MAX(COUNTRY) as COUNTRY FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS GROUP BY 1 ORDER BY 2 DESC LIMIT 5))
    WHEN 'top_revenue' THEN (
        SELECT OBJECT_CONSTRUCT('query','Top Projects by Revenue', 'projects', ARRAY_AGG(OBJECT_CONSTRUCT('project_code', PROJECT_CODE, 'total_revenue_usd', REV_USD, 'country', COUNTRY)))
        FROM (SELECT PROJECT_CODE, ROUND(SUM(TOTAL_REVENUE_USD),0) as REV_USD, MAX(COUNTRY) as COUNTRY FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS GROUP BY 1 ORDER BY 2 DESC LIMIT 5))
    WHEN 'internal_transfers' THEN (
        SELECT OBJECT_CONSTRUCT('query','Internal Fund Transfers', 'transfers_found', COUNT(*), 'total_transfer_amount_usd', COALESCE(ROUND(SUM(PARTNER_COST_USD),0),0), 'note', CASE WHEN COUNT(*)=0 THEN 'No internal fund transfers recorded between projects' ELSE 'Transfers detected' END)
        FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS WHERE IS_INTERNAL_TRANSFER = TRUE)
    WHEN 'partner_cost' THEN (
        SELECT OBJECT_CONSTRUCT('query','Total Partner Cost', 'total_partner_cost_usd', ROUND(SUM(PARTNER_COST_USD),0), 'total_partner_revenue_usd', ROUND(SUM(PARTNER_REVENUE_USD),0), 'total_partner_hours', SUM(PARTNER_EFFORT_HOURS), 'projects_with_partner', COUNT(DISTINCT PROJECT_CODE))
        FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS)
    WHEN 'utilization_top5' THEN (
        SELECT OBJECT_CONSTRUCT('query','Utilization - Top 5 Projects by Cost', 'projects', ARRAY_AGG(OBJECT_CONSTRUCT('project_code', PROJECT_CODE, 'total_hours', HOURS, 'avg_utilization_pct', UTIL, 'cost_usd', COST_USD)))
        FROM (SELECT PROJECT_CODE, SUM(HOURS_FILLED) as HOURS, ROUND(AVG(UTILIZATION_PCT),1) as UTIL, ROUND(SUM(GROSS_CLIENT_CHARGES_USD),0) as COST_USD FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS GROUP BY 1 ORDER BY COST_USD DESC LIMIT 5))
    WHEN 'revenue_by_geography' THEN (
        SELECT OBJECT_CONSTRUCT('query','Revenue by Country and City', 'breakdown', ARRAY_AGG(OBJECT_CONSTRUCT('country', COUNTRY, 'city', CITY, 'revenue_usd', REV, 'cost_usd', COST)))
        FROM (SELECT COUNTRY, CITY, ROUND(SUM(TOTAL_REVENUE_USD),0) as REV, ROUND(SUM(GROSS_CLIENT_CHARGES_USD),0) as COST FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS GROUP BY 1,2 ORDER BY REV DESC))
    WHEN 'top5_cities_cost' THEN (
        SELECT OBJECT_CONSTRUCT('query','Top 5 Cities by Cost', 'cities', ARRAY_AGG(OBJECT_CONSTRUCT('city', CITY, 'country', COUNTRY, 'total_cost_usd', COST)))
        FROM (SELECT CITY, MAX(COUNTRY) as COUNTRY, ROUND(SUM(GROSS_CLIENT_CHARGES_USD),0) as COST FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS GROUP BY 1 ORDER BY COST DESC LIMIT 5))
    WHEN 'weekly_trend' THEN (
        SELECT OBJECT_CONSTRUCT('query','Weekly Trend for Project '||P_FILTER, 'weeks', ARRAY_AGG(OBJECT_CONSTRUCT('week_start', WEEK_START_DATE, 'cost_usd', COST, 'revenue_usd', REV)))
        FROM (SELECT WEEK_START_DATE, ROUND(SUM(GROSS_CLIENT_CHARGES_USD),0) as COST, ROUND(SUM(TOTAL_REVENUE_USD),0) as REV FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS WHERE PROJECT_CODE = TRY_TO_NUMBER(P_FILTER) GROUP BY 1 ORDER BY 1))
    WHEN 'cost_in_usd' THEN (
        SELECT OBJECT_CONSTRUCT('query','Project Costs in USD', 'projects', ARRAY_AGG(OBJECT_CONSTRUCT('project_code', PROJECT_CODE, 'currency', CURR, 'cost_local', COST_LOCAL, 'cost_usd', COST_USD, 'rate_to_usd', RATE)))
        FROM (SELECT PROJECT_CODE, MAX(CURRENCY_CODE) as CURR, ROUND(SUM(GROSS_CLIENT_CHARGES),0) as COST_LOCAL, ROUND(SUM(GROSS_CLIENT_CHARGES_USD),0) as COST_USD, MAX(RATE_TO_USD) as RATE FROM BCG_PROJECT_MGMT.ANALYTICS.V_PROJECT_COSTS GROUP BY 1 ORDER BY COST_USD DESC LIMIT 10))
    ELSE (SELECT OBJECT_CONSTRUCT('error', 'Unknown query type. Valid types: total_cost, manager_cost, manager_projects, top5_cost, top_revenue, internal_transfers, partner_cost, utilization_top5, revenue_by_geography, top5_cities_cost, weekly_trend, cost_in_usd'))
END
$$
;

-- Test:
-- SELECT BCG_PROJECT_MGMT.TOOLS.QUERY_PROJECT_COSTS('total_cost', '');
-- SELECT BCG_PROJECT_MGMT.TOOLS.QUERY_PROJECT_COSTS('top5_cities_cost', '');
-- SELECT BCG_PROJECT_MGMT.TOOLS.QUERY_PROJECT_COSTS('manager_cost', 'Johnson');
-- SELECT BCG_PROJECT_MGMT.TOOLS.QUERY_PROJECT_COSTS('weekly_trend', '44604');
