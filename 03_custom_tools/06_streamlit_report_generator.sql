/*=============================================================================
  CUSTOM TOOL 6: Streamlit Report Generator (Stored Procedure)
  
  Generates a complete Streamlit dashboard .py file based on conversation 
  context. Includes KPIs, revenue charts, risk tables, milestones, and
  custom insight sections. Uploads to stage with download URL.
  
  The agent invokes this when users ask:
  - "Build me a dashboard from what we discussed"
  - "Create a Streamlit report for the at-risk projects"
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA TOOLS;
USE WAREHOUSE DEMO_WH;

CREATE OR REPLACE PROCEDURE GENERATE_STREAMLIT_REPORT(P_REPORT_TITLE VARCHAR, P_SECTIONS VARCHAR, P_PROJECTS VARCHAR)
RETURNS VARCHAR
LANGUAGE PYTHON
RUNTIME_VERSION = '3.11'
PACKAGES = ('snowflake-snowpark-python', 'pandas')
HANDLER = 'generate_streamlit'
EXECUTE AS CALLER
AS
'
import json
from datetime import datetime
from io import BytesIO
import pandas as pd


def generate_streamlit(session, P_REPORT_TITLE, P_SECTIONS, P_PROJECTS):
    now = datetime.now().strftime("%Y-%m-%d %H:%M")
    title = P_REPORT_TITLE or "Project Intelligence Dashboard"

    try:
        sections = json.loads(P_SECTIONS) if P_SECTIONS else []
    except Exception:
        sections = [P_SECTIONS] if P_SECTIONS else []

    project_ids = [p.strip() for p in P_PROJECTS.split(",")] if P_PROJECTS else []

    if project_ids:
        placeholders = ",".join(["?" for _ in project_ids])
        proj_df = session.sql(
            f"SELECT p.PROJECT_ID, p.PROJECT_NAME, c.COMPANY_NAME, pa.PARTNER_NAME, p.STATUS, p.BUDGET_AMOUNT, p.PRACTICE_AREA, p.PRIORITY FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID=c.CLIENT_ID JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa ON p.PARTNER_LEAD_ID=pa.PARTNER_ID WHERE p.PROJECT_ID IN ({placeholders})",
            params=project_ids
        ).to_pandas()
        billing_df = session.sql(
            f"SELECT PROJECT_ID, BILLING_MONTH, REVENUE, COST, PROJECT_MARGIN_PCT FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING WHERE PROJECT_ID IN ({placeholders}) ORDER BY BILLING_MONTH",
            params=project_ids
        ).to_pandas()
        risk_df = session.sql(
            f"SELECT PROJECT_ID, RISK_TITLE, SEVERITY, RISK_CATEGORY, STATUS as RISK_STATUS FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_RISK_LOG WHERE PROJECT_ID IN ({placeholders}) AND STATUS IN (''Open'',''Escalated'') ORDER BY IMPACT_SCORE*PROBABILITY_SCORE DESC",
            params=project_ids
        ).to_pandas()
        milestone_df = session.sql(
            f"SELECT PROJECT_ID, MILESTONE_NAME, STATUS as MS_STATUS, COMPLETION_PCT FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_PROJECT_MILESTONES WHERE PROJECT_ID IN ({placeholders}) ORDER BY PLANNED_DATE",
            params=project_ids
        ).to_pandas()
    else:
        proj_df = session.sql("SELECT p.PROJECT_ID, p.PROJECT_NAME, c.COMPANY_NAME, pa.PARTNER_NAME, p.STATUS, p.BUDGET_AMOUNT, p.PRACTICE_AREA, p.PRIORITY FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID=c.CLIENT_ID JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa ON p.PARTNER_LEAD_ID=pa.PARTNER_ID WHERE p.STATUS IN (''Active'',''At Risk'')").to_pandas()
        billing_df = session.sql("SELECT PROJECT_ID, BILLING_MONTH, REVENUE, COST, PROJECT_MARGIN_PCT FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING ORDER BY BILLING_MONTH").to_pandas()
        risk_df = session.sql("SELECT PROJECT_ID, RISK_TITLE, SEVERITY, RISK_CATEGORY, STATUS as RISK_STATUS FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_RISK_LOG WHERE STATUS IN (''Open'',''Escalated'')").to_pandas()
        milestone_df = pd.DataFrame()

    # Compute KPIs
    total_budget = float(proj_df["BUDGET_AMOUNT"].sum()) if not proj_df.empty else 0
    at_risk = int(len(proj_df[proj_df["STATUS"] == "At Risk"])) if not proj_df.empty else 0
    total_rev = float(billing_df["REVENUE"].sum()) if not billing_df.empty else 0
    avg_margin = float(billing_df["PROJECT_MARGIN_PCT"].mean()) if not billing_df.empty else 0
    n_risks = int(len(risk_df)) if not risk_df.empty else 0

    # Build embedded data
    proj_records = proj_df.to_dict(orient="records") if not proj_df.empty else []
    if not billing_df.empty:
        monthly = billing_df.groupby("BILLING_MONTH").agg({"REVENUE": "sum", "COST": "sum"}).reset_index()
        monthly["BILLING_MONTH"] = monthly["BILLING_MONTH"].astype(str)
        billing_records = monthly.to_dict(orient="records")
    else:
        billing_records = []
    risk_records = risk_df.to_dict(orient="records") if not risk_df.empty else []
    ms_records = milestone_df.to_dict(orient="records") if not milestone_df.empty else []

    # Generate Streamlit code
    lines = []
    lines.append("import streamlit as st")
    lines.append("import pandas as pd")
    lines.append("")
    lines.append("st.set_page_config(page_title=\\"" + title + "\\", page_icon=\\"📊\\", layout=\\"wide\\")")
    lines.append("")
    lines.append("st.title(\\"📊 " + title + "\\")")
    lines.append("st.caption(\\"Generated by Project Intelligence Agent | " + now + "\\")")
    lines.append("")
    lines.append("c1, c2, c3, c4, c5 = st.columns(5)")
    lines.append(f"c1.metric(\\"Total Budget\\", \\"${total_budget/1000000:,.1f}M\\")")
    lines.append(f"c2.metric(\\"Revenue\\", \\"${total_rev/1000000:,.1f}M\\")")
    lines.append(f"c3.metric(\\"Avg Margin\\", \\"{avg_margin:.1f}%\\")")
    lines.append(f"c4.metric(\\"At-Risk\\", \\"{at_risk}\\")")
    lines.append(f"c5.metric(\\"Open Risks\\", \\"{n_risks}\\")")
    lines.append("st.markdown(\\"---\\")")
    lines.append("")
    lines.append("st.markdown(\\"### Projects Overview\\")")
    lines.append(f"projects = {json.dumps(proj_records, default=str)}")
    lines.append("if projects:")
    lines.append("    st.dataframe(pd.DataFrame(projects), use_container_width=True, hide_index=True)")
    lines.append("")

    if billing_records:
        lines.append("st.markdown(\\"### Revenue & Cost Trend\\")")
        lines.append(f"billing = {json.dumps(billing_records, default=str)}")
        lines.append("bdf = pd.DataFrame(billing)")
        lines.append("st.line_chart(bdf.set_index(\\"BILLING_MONTH\\")[[\\"REVENUE\\", \\"COST\\"]])")
        lines.append("")

    if risk_records:
        lines.append("st.markdown(\\"### Open Risks\\")")
        lines.append(f"risks = {json.dumps(risk_records, default=str)}")
        lines.append("st.dataframe(pd.DataFrame(risks), use_container_width=True, hide_index=True)")
        lines.append("")

    if ms_records:
        lines.append("st.markdown(\\"### Milestone Progress\\")")
        lines.append(f"milestones = {json.dumps(ms_records, default=str)}")
        lines.append("st.dataframe(pd.DataFrame(milestones), use_container_width=True, hide_index=True)")
        lines.append("")

    if sections:
        lines.append("st.markdown(\\"### Key Insights\\")")
        for s in sections:
            safe = s.replace("\\"", "\\\\\\"")
            lines.append(f"st.info(\\"{safe}\\")")
        lines.append("")

    lines.append("st.markdown(\\"---\\")")
    lines.append("st.caption(\\"Built with Snowflake Cortex Intelligence\\")")

    code = "\\n".join(lines)

    buffer = BytesIO(code.encode("utf-8"))
    fname = f"dashboard_{datetime.now().strftime(''%Y%m%d_%H%M%S'')}.py"
    session.file.put_stream(buffer, f"@BCG_PROJECT_MGMT.STAGES.REPORT_OUTPUT/{fname}", auto_compress=False, overwrite=True)
    url_df = session.sql(f"SELECT GET_PRESIGNED_URL(@BCG_PROJECT_MGMT.STAGES.REPORT_OUTPUT, ''{fname}'', 3600) AS URL").to_pandas()
    download_url = url_df.iloc[0]["URL"] if not url_df.empty else "Saved to stage"

    return json.dumps({
        "status": "success",
        "message": f"Streamlit dashboard generated: {fname}",
        "filename": fname,
        "download_url": download_url,
        "dashboard_contents": {"projects": len(proj_records), "has_chart": len(billing_records)>0, "risks": len(risk_records), "milestones": len(ms_records), "insights": len(sections)},
        "deploy_sql": f"CREATE STREAMLIT BCG_PROJECT_MGMT.TOOLS.MY_DASHBOARD FROM @BCG_PROJECT_MGMT.STAGES.REPORT_OUTPUT MAIN_FILE=''{fname}'' QUERY_WAREHOUSE=DEMO_WH;",
        "generated_at": now
    })
'
;

-- Test:
-- CALL BCG_PROJECT_MGMT.TOOLS.GENERATE_STREAMLIT_REPORT('At-Risk Dashboard', '["PRJ006 budget at 98%","PRJ017 has IoT data quality issues"]', 'PRJ006,PRJ017,PRJ046');
