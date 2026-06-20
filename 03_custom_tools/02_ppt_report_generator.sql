/*=============================================================================
  CUSTOM TOOL 2: PowerPoint Report Generator (Stored Procedure)
  
  Generates actual .pptx files with python-pptx, uploads to stage,
  and returns a presigned download URL.
  
  Supports: portfolio_review, project_status, partner_performance, client_report
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA TOOLS;
USE WAREHOUSE DEMO_WH;

CREATE OR REPLACE PROCEDURE GENERATE_PPT_REPORT(P_REPORT_TYPE VARCHAR, P_FILTER_ID VARCHAR, P_TIME_PERIOD VARCHAR)
RETURNS VARCHAR
LANGUAGE PYTHON
RUNTIME_VERSION = '3.11'
PACKAGES = ('snowflake-snowpark-python', 'python-pptx', 'pandas')
HANDLER = 'run'
EXECUTE AS CALLER
AS
'
import json
from datetime import datetime
from io import BytesIO
import pandas as pd
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor


def add_title(prs, title, subtitle):
    s = prs.slides.add_slide(prs.slide_layouts[0])
    s.shapes.title.text = title
    s.placeholders[1].text = subtitle

def add_table(prs, title, df, max_rows=10):
    s = prs.slides.add_slide(prs.slide_layouts[5])
    tx = s.shapes.add_textbox(Inches(0.4), Inches(0.2), Inches(9.2), Inches(0.6))
    p = tx.text_frame.paragraphs[0]
    p.text = title
    p.font.size = Pt(20)
    p.font.bold = True
    p.font.color.rgb = RGBColor(0x1a, 0x1a, 0x2e)
    d = df.head(max_rows)
    r, c = d.shape
    if c == 0 or r == 0:
        return
    t = s.shapes.add_table(r+1, c, Inches(0.4), Inches(0.9), Inches(9.2), Inches(0.32*(r+1))).table
    for j, col in enumerate(d.columns):
        cell = t.cell(0, j)
        cell.text = str(col)
        cell.fill.solid()
        cell.fill.fore_color.rgb = RGBColor(0x1a, 0x1a, 0x2e)
        for para in cell.text_frame.paragraphs:
            para.font.color.rgb = RGBColor(0xff, 0xff, 0xff)
            para.font.size = Pt(9)
            para.font.bold = True
    for i in range(r):
        for j in range(c):
            t.cell(i+1, j).text = str(d.iloc[i, j]) if d.iloc[i, j] is not None else ""

def add_bullets(prs, title, items):
    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = title
    tf = s.placeholders[1].text_frame
    tf.clear()
    for item in items:
        p = tf.add_paragraph()
        p.text = item
        p.font.size = Pt(14)

def run(session, P_REPORT_TYPE, P_FILTER_ID, P_TIME_PERIOD):
    prs = Presentation()
    prs.slide_width = Inches(10)
    prs.slide_height = Inches(7.5)
    now = datetime.now().strftime("%B %d, %Y")

    if P_REPORT_TYPE == "portfolio_review":
        add_title(prs, "Portfolio Review", f"Project Intelligence Report | {now}")
        add_table(prs, "Portfolio by Status", session.sql("SELECT STATUS, COUNT(*) as PROJECTS, ROUND(SUM(BUDGET_AMOUNT)/1000000,1) as BUDGET_M FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS GROUP BY 1 ORDER BY 2 DESC").to_pandas())
        add_table(prs, "Top Projects by Revenue", session.sql("SELECT p.PROJECT_NAME as PROJECT, c.COMPANY_NAME as CLIENT, p.STATUS, ROUND(SUM(b.REVENUE)/1000000,2) as REV_M FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID=c.CLIENT_ID JOIN BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING b ON p.PROJECT_ID=b.PROJECT_ID GROUP BY 1,2,3 ORDER BY 4 DESC LIMIT 10").to_pandas())
        add_table(prs, "At-Risk Projects", session.sql("SELECT p.PROJECT_NAME as PROJECT, c.COMPANY_NAME as CLIENT, pa.PARTNER_NAME as PARTNER FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID=c.CLIENT_ID JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa ON p.PARTNER_LEAD_ID=pa.PARTNER_ID WHERE p.STATUS=''At Risk''").to_pandas())
        add_table(prs, "By Practice Area", session.sql("SELECT p.PRACTICE_AREA, COUNT(DISTINCT p.PROJECT_ID) as N, ROUND(SUM(b.REVENUE)/1000000,2) as REV_M, ROUND((SUM(b.REVENUE)-SUM(b.COST))/NULLIF(SUM(b.REVENUE),0)*100,1) as MARGIN FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p JOIN BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING b ON p.PROJECT_ID=b.PROJECT_ID GROUP BY 1 ORDER BY 3 DESC").to_pandas())

    elif P_REPORT_TYPE == "project_status" and P_FILTER_ID:
        pr = session.sql(f"SELECT p.PROJECT_NAME, c.COMPANY_NAME, pa.PARTNER_NAME, p.STATUS, p.BUDGET_AMOUNT, p.ENGAGEMENT_TYPE, p.TEAM_SIZE FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID=c.CLIENT_ID JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa ON p.PARTNER_LEAD_ID=pa.PARTNER_ID WHERE p.PROJECT_ID=''{P_FILTER_ID}''").to_pandas()
        if not pr.empty:
            r = pr.iloc[0]
            add_title(prs, f"{r[''PROJECT_NAME'']}", f"{r[''COMPANY_NAME'']} | {now}")
            fn = session.sql(f"SELECT SUM(REVENUE) as R, ROUND(AVG(PROJECT_MARGIN_PCT),1) as M, SUM(HOURS_BILLED) as H FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING WHERE PROJECT_ID=''{P_FILTER_ID}''").to_pandas().iloc[0]
            bpct = round(fn["R"]/r["BUDGET_AMOUNT"]*100, 1) if r["BUDGET_AMOUNT"]>0 else 0
            add_bullets(prs, "Executive Summary", [f"Client: {r[''COMPANY_NAME'']}", f"Partner: {r[''PARTNER_NAME'']}", f"Type: {r[''ENGAGEMENT_TYPE'']} | Status: {r[''STATUS'']}", f"Team: {r[''TEAM_SIZE'']} consultants", f"Budget: ${r[''BUDGET_AMOUNT'']:,.0f} ({bpct}% used)", f"Revenue: ${fn[''R'']:,.0f} | Margin: {fn[''M'']}%"])
            add_table(prs, "Monthly Financials", session.sql(f"SELECT TO_VARCHAR(BILLING_MONTH,''YYYY-MM'') as MONTH, ROUND(REVENUE/1000,0) as REV_K, ROUND(COST/1000,0) as COST_K, PROJECT_MARGIN_PCT as MARGIN FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING WHERE PROJECT_ID=''{P_FILTER_ID}'' ORDER BY BILLING_MONTH").to_pandas())
            add_table(prs, "Milestones", session.sql(f"SELECT MILESTONE_NAME as MILESTONE, STATUS, COMPLETION_PCT as PCT FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_PROJECT_MILESTONES WHERE PROJECT_ID=''{P_FILTER_ID}'' ORDER BY PLANNED_DATE").to_pandas())
            rsk = session.sql(f"SELECT RISK_TITLE, SEVERITY, STATUS FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_RISK_LOG WHERE PROJECT_ID=''{P_FILTER_ID}'' ORDER BY IMPACT_SCORE*PROBABILITY_SCORE DESC").to_pandas()
            if not rsk.empty:
                add_table(prs, "Risks", rsk)

    elif P_REPORT_TYPE == "partner_performance":
        add_title(prs, "Partner Performance", f"Project Intelligence | {now}")
        add_table(prs, "Partner Rankings", session.sql("SELECT pa.PARTNER_NAME as PARTNER, pa.PRACTICE_AREA as PRACTICE, COUNT(DISTINCT p.PROJECT_ID) as PROJECTS, ROUND(SUM(b.REVENUE)/1000000,2) as REV_M, ROUND(SUM(b.PARTNER_PROFIT_SHARE)/1000000,2) as PROFIT_M FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p ON pa.PARTNER_ID=p.PARTNER_LEAD_ID JOIN BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING b ON p.PROJECT_ID=b.PROJECT_ID GROUP BY 1,2 ORDER BY 4 DESC").to_pandas())

    elif P_REPORT_TYPE == "client_report" and P_FILTER_ID:
        cl = session.sql(f"SELECT COMPANY_NAME, INDUSTRY, TIER FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS WHERE CLIENT_ID=''{P_FILTER_ID}''").to_pandas()
        if not cl.empty:
            add_title(prs, f"Client: {cl.iloc[0][''COMPANY_NAME'']}", f"{cl.iloc[0][''INDUSTRY'']} | {cl.iloc[0][''TIER'']} | {now}")
            add_table(prs, "Engagements", session.sql(f"SELECT p.PROJECT_NAME, p.STATUS, ROUND(p.BUDGET_AMOUNT/1000000,1) as BUDGET_M, pa.PARTNER_NAME as PARTNER FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa ON p.PARTNER_LEAD_ID=pa.PARTNER_ID WHERE p.CLIENT_ID=''{P_FILTER_ID}''").to_pandas())

    buf = BytesIO()
    prs.save(buf)
    buf.seek(0)
    fname = f"{P_REPORT_TYPE}_{P_FILTER_ID or ''all''}_{datetime.now().strftime(''%Y%m%d_%H%M%S'')}.pptx"
    session.file.put_stream(buf, f"@BCG_PROJECT_MGMT.STAGES.REPORT_OUTPUT/{fname}", auto_compress=False, overwrite=True)
    url = session.sql(f"SELECT GET_PRESIGNED_URL(@BCG_PROJECT_MGMT.STAGES.REPORT_OUTPUT, ''{fname}'', 3600) AS U").to_pandas()
    dl = url.iloc[0]["U"] if not url.empty else "Saved to stage"
    return json.dumps({"status": "success", "message": f"Report generated: {fname}", "filename": fname, "download_url": dl, "slides": len(prs.slides), "generated_at": now})
'
;

-- Test:
-- CALL BCG_PROJECT_MGMT.TOOLS.GENERATE_PPT_REPORT('portfolio_review', NULL, 'all_time');
-- CALL BCG_PROJECT_MGMT.TOOLS.GENERATE_PPT_REPORT('project_status', 'PRJ006', 'all_time');
