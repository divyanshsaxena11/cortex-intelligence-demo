/*=============================================================================
  CUSTOM TOOL 4: Budget Forecaster (Stored Procedure)
  
  Projects budget burn rate with trend analysis. Returns monthly projections,
  overrun prediction, and strategic recommendations.
  
  NOTE: All parameters are VARCHAR for Cortex Agent compatibility.
  The agent invokes this when users ask about budget projections.
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA TOOLS;
USE WAREHOUSE DEMO_WH;

CREATE OR REPLACE PROCEDURE FORECAST_PROJECT_BUDGET(P_PROJECT_ID VARCHAR, P_FORECAST_MONTHS VARCHAR)
RETURNS VARCHAR
LANGUAGE PYTHON
RUNTIME_VERSION = '3.11'
PACKAGES = ('snowflake-snowpark-python', 'pandas')
HANDLER = 'forecast_budget'
EXECUTE AS CALLER
AS
'
import json
import pandas as pd
from datetime import datetime

def forecast_budget(session, P_PROJECT_ID, P_FORECAST_MONTHS):
    forecast_months = int(P_FORECAST_MONTHS) if P_FORECAST_MONTHS else 6

    proj = session.sql(f"""
        SELECT p.PROJECT_ID, p.PROJECT_NAME, c.COMPANY_NAME, pa.PARTNER_NAME, p.STATUS,
               p.BUDGET_AMOUNT, p.START_DATE, p.END_DATE, p.TEAM_SIZE,
               DATEDIFF(MONTH, p.START_DATE, p.END_DATE) + 1 AS DURATION_MONTHS,
               GREATEST(0, DATEDIFF(MONTH, CURRENT_DATE(), p.END_DATE)) AS MONTHS_REMAINING,
               ROUND(DATEDIFF(DAY, p.START_DATE, CURRENT_DATE()) / NULLIF(DATEDIFF(DAY, p.START_DATE, p.END_DATE), 0) * 100, 1) AS TIMELINE_PCT
        FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p
        JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID = c.CLIENT_ID
        JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa ON p.PARTNER_LEAD_ID = pa.PARTNER_ID
        WHERE p.PROJECT_ID = ''{P_PROJECT_ID}''
    """).to_pandas()

    if proj.empty:
        return json.dumps({"error": f"Project {P_PROJECT_ID} not found"})

    p = proj.iloc[0]
    budget = float(p["BUDGET_AMOUNT"])

    billing = session.sql(f"""
        SELECT BILLING_MONTH, REVENUE, COST, PROJECT_MARGIN_PCT
        FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING
        WHERE PROJECT_ID = ''{P_PROJECT_ID}'' ORDER BY BILLING_MONTH
    """).to_pandas()

    if billing.empty:
        return json.dumps({"project_id": P_PROJECT_ID, "project_name": p["PROJECT_NAME"], "status": "NO_DATA", "message": "No billing data yet."})

    total_billed = float(billing["REVENUE"].sum())
    months_billed = len(billing)
    avg_monthly = float(billing["REVENUE"].mean())
    avg_margin = float(billing["PROJECT_MARGIN_PCT"].mean())

    if months_billed >= 6:
        last_3 = float(billing["REVENUE"].tail(3).mean())
        prior_3 = float(billing["REVENUE"].iloc[-6:-3].mean())
    elif months_billed >= 3:
        last_3 = float(billing["REVENUE"].tail(3).mean())
        prior_3 = float(billing["REVENUE"].iloc[:min(3, months_billed)].mean())
    else:
        last_3 = avg_monthly
        prior_3 = avg_monthly

    if prior_3 > 0 and last_3 > prior_3 * 1.15:
        trend_direction = "ACCELERATING"
        forecast_rate = last_3
    elif prior_3 > 0 and last_3 < prior_3 * 0.85:
        trend_direction = "DECELERATING"
        forecast_rate = last_3
    else:
        trend_direction = "STABLE"
        forecast_rate = avg_monthly

    duration = int(p["DURATION_MONTHS"])
    months_remaining = int(p["MONTHS_REMAINING"])
    projected_remaining = forecast_rate * months_remaining
    projected_total = total_billed + projected_remaining
    budget_remaining = budget - total_billed
    overrun = max(0, projected_total - budget)
    overrun_pct = round(overrun / budget * 100, 1) if budget > 0 else 0
    months_to_exhaust = round(budget_remaining / forecast_rate, 1) if forecast_rate > 0 else None

    monthly_forecast = []
    running = total_billed
    for i in range(1, min(forecast_months + 1, max(months_remaining, 1) + 1)):
        running += forecast_rate
        monthly_forecast.append({"month": i, "spend": round(forecast_rate, 0), "cumulative": round(running, 0), "remaining": round(budget - running, 0)})

    if overrun_pct > 20:
        rec = f"CRITICAL: Projected {overrun_pct}% over budget (${overrun:,.0f}). Immediate scope reduction or budget increase required."
    elif overrun_pct > 10:
        rec = f"WARNING: Projected {overrun_pct}% over budget (${overrun:,.0f}). Review efficiency and consider team reduction."
    elif overrun_pct > 0:
        rec = f"CAUTION: Slight overrun of {overrun_pct}% (${overrun:,.0f}) projected. Monitor monthly."
    elif budget_remaining / budget > 0.4 and float(p["TIMELINE_PCT"]) > 70:
        rec = "UNDERSPEND: Significant budget remaining near project end. Consider accelerating deliverables."
    else:
        rec = "ON TRACK: Budget consumption aligns with project timeline."

    return json.dumps({
        "project_id": P_PROJECT_ID, "project_name": p["PROJECT_NAME"],
        "client": p["COMPANY_NAME"], "partner": p["PARTNER_NAME"], "status": p["STATUS"],
        "budget_summary": {"total_budget": budget, "total_billed": round(total_billed, 0),
            "budget_remaining": round(budget_remaining, 0), "consumed_pct": round(total_billed / budget * 100, 1),
            "avg_monthly_burn": round(avg_monthly, 0), "avg_margin_pct": round(avg_margin, 1), "months_billed": months_billed},
        "timeline": {"duration_months": duration, "months_remaining": months_remaining, "progress_pct": float(p["TIMELINE_PCT"])},
        "forecast": {"rate": round(forecast_rate, 0), "projected_total": round(projected_total, 0),
            "will_exceed": projected_total > budget, "overrun": round(overrun, 0), "overrun_pct": overrun_pct,
            "months_to_exhaust": months_to_exhaust},
        "trend": {"direction": trend_direction, "last_3_avg": round(last_3, 0), "prior_3_avg": round(prior_3, 0)},
        "monthly_forecast": monthly_forecast,
        "recommendation": rec
    })
'
;

-- Test:
-- CALL BCG_PROJECT_MGMT.TOOLS.FORECAST_PROJECT_BUDGET('PRJ006', '6');
-- CALL BCG_PROJECT_MGMT.TOOLS.FORECAST_PROJECT_BUDGET('PRJ033', '6');
