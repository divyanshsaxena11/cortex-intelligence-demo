/*=============================================================================
  CUSTOM TOOL 3: Risk Scoring Engine
  
  Computes a composite risk score (0-100) for any project based on:
  - Budget burn rate vs timeline progress
  - Milestone delays
  - Open risk count & severity
  - Resource allocation gaps
  
  The agent invokes this when users say things like:
  - "What's the risk score for project Atlas?"
  - "Which projects have the highest risk scores?"
  - "Assess the risk level for PRJ017"
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA TOOLS;
USE WAREHOUSE DEMO_WH;

CREATE OR REPLACE FUNCTION CALCULATE_RISK_SCORE(P_PROJECT_ID VARCHAR)
RETURNS VARIANT
LANGUAGE SQL
AS
$$
WITH project_info AS (
    SELECT 
        PROJECT_ID,
        PROJECT_NAME,
        STATUS,
        BUDGET_AMOUNT,
        START_DATE,
        END_DATE,
        DATEDIFF(DAY, START_DATE, CURRENT_DATE()) AS DAYS_ELAPSED,
        DATEDIFF(DAY, START_DATE, END_DATE) AS TOTAL_DAYS,
        ROUND(DATEDIFF(DAY, START_DATE, CURRENT_DATE()) / NULLIF(DATEDIFF(DAY, START_DATE, END_DATE), 0) * 100, 1) AS TIMELINE_PROGRESS_PCT
    FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS
    WHERE PROJECT_ID = P_PROJECT_ID
),
budget_metrics AS (
    SELECT 
        PROJECT_ID,
        SUM(REVENUE) AS TOTAL_BILLED,
        ROUND(SUM(REVENUE) / (SELECT BUDGET_AMOUNT FROM project_info) * 100, 1) AS BUDGET_CONSUMED_PCT,
        AVG(PROJECT_MARGIN_PCT) AS AVG_MARGIN
    FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING
    WHERE PROJECT_ID = P_PROJECT_ID
    GROUP BY PROJECT_ID
),
milestone_metrics AS (
    SELECT
        PROJECT_ID,
        COUNT(*) AS TOTAL_MILESTONES,
        SUM(CASE WHEN STATUS = 'Completed' THEN 1 ELSE 0 END) AS COMPLETED,
        SUM(CASE WHEN STATUS = 'Delayed' THEN 1 ELSE 0 END) AS DELAYED,
        SUM(CASE WHEN STATUS = 'In Progress' THEN 1 ELSE 0 END) AS IN_PROGRESS,
        ROUND(SUM(CASE WHEN STATUS = 'Completed' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100, 1) AS COMPLETION_RATE
    FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_PROJECT_MILESTONES
    WHERE PROJECT_ID = P_PROJECT_ID
    GROUP BY PROJECT_ID
),
risk_metrics AS (
    SELECT
        PROJECT_ID,
        COUNT(*) AS TOTAL_RISKS,
        SUM(CASE WHEN STATUS IN ('Open', 'Escalated') THEN 1 ELSE 0 END) AS OPEN_RISKS,
        SUM(CASE WHEN SEVERITY = 'Critical' AND STATUS IN ('Open', 'Escalated') THEN 1 ELSE 0 END) AS CRITICAL_RISKS,
        SUM(CASE WHEN SEVERITY = 'High' AND STATUS IN ('Open', 'Escalated') THEN 1 ELSE 0 END) AS HIGH_RISKS,
        MAX(IMPACT_SCORE * PROBABILITY_SCORE) AS MAX_RISK_SCORE,
        AVG(IMPACT_SCORE * PROBABILITY_SCORE) AS AVG_RISK_SCORE
    FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_RISK_LOG
    WHERE PROJECT_ID = P_PROJECT_ID
    GROUP BY PROJECT_ID
),
scoring AS (
    SELECT
        pi.PROJECT_ID,
        pi.PROJECT_NAME,
        pi.STATUS,
        pi.TIMELINE_PROGRESS_PCT,
        COALESCE(bm.BUDGET_CONSUMED_PCT, 0) AS BUDGET_CONSUMED_PCT,
        
        -- Budget Score (0-25): Higher score = more risk
        -- Risk if budget consumed >> timeline progress
        LEAST(25, GREATEST(0, 
            CASE 
                WHEN COALESCE(bm.BUDGET_CONSUMED_PCT, 0) - pi.TIMELINE_PROGRESS_PCT > 30 THEN 25
                WHEN COALESCE(bm.BUDGET_CONSUMED_PCT, 0) - pi.TIMELINE_PROGRESS_PCT > 20 THEN 20
                WHEN COALESCE(bm.BUDGET_CONSUMED_PCT, 0) - pi.TIMELINE_PROGRESS_PCT > 10 THEN 15
                WHEN COALESCE(bm.BUDGET_CONSUMED_PCT, 0) - pi.TIMELINE_PROGRESS_PCT > 0 THEN 8
                ELSE 0
            END
        )) AS BUDGET_RISK_SCORE,
        
        -- Milestone Score (0-25): Based on delays
        LEAST(25, GREATEST(0,
            COALESCE(mm.DELAYED, 0) * 8 + 
            CASE WHEN COALESCE(mm.COMPLETION_RATE, 100) < pi.TIMELINE_PROGRESS_PCT - 20 THEN 10 ELSE 0 END
        )) AS MILESTONE_RISK_SCORE,
        
        -- Risk Log Score (0-30): Based on open risks
        LEAST(30, GREATEST(0,
            COALESCE(rm.CRITICAL_RISKS, 0) * 12 + 
            COALESCE(rm.HIGH_RISKS, 0) * 6 + 
            COALESCE(rm.OPEN_RISKS, 0) * 2
        )) AS RISK_LOG_SCORE,
        
        -- Status Score (0-20): Based on current status
        CASE pi.STATUS
            WHEN 'At Risk' THEN 15
            WHEN 'On Hold' THEN 10
            WHEN 'Active' THEN 0
            WHEN 'Completed' THEN 0
            ELSE 5
        END AS STATUS_SCORE,
        
        -- Detail metrics for the response
        COALESCE(bm.TOTAL_BILLED, 0) AS TOTAL_BILLED,
        COALESCE(bm.AVG_MARGIN, 0) AS AVG_MARGIN,
        COALESCE(mm.TOTAL_MILESTONES, 0) AS TOTAL_MILESTONES,
        COALESCE(mm.COMPLETED, 0) AS MILESTONES_COMPLETED,
        COALESCE(mm.DELAYED, 0) AS MILESTONES_DELAYED,
        COALESCE(rm.OPEN_RISKS, 0) AS OPEN_RISKS,
        COALESCE(rm.CRITICAL_RISKS, 0) AS CRITICAL_RISKS,
        COALESCE(rm.HIGH_RISKS, 0) AS HIGH_RISKS
        
    FROM project_info pi
    LEFT JOIN budget_metrics bm ON pi.PROJECT_ID = bm.PROJECT_ID
    LEFT JOIN milestone_metrics mm ON pi.PROJECT_ID = mm.PROJECT_ID
    LEFT JOIN risk_metrics rm ON pi.PROJECT_ID = rm.PROJECT_ID
)
SELECT OBJECT_CONSTRUCT(
    'project_id', PROJECT_ID,
    'project_name', PROJECT_NAME,
    'current_status', STATUS,
    'overall_risk_score', BUDGET_RISK_SCORE + MILESTONE_RISK_SCORE + RISK_LOG_SCORE + STATUS_SCORE,
    'risk_level', CASE 
        WHEN BUDGET_RISK_SCORE + MILESTONE_RISK_SCORE + RISK_LOG_SCORE + STATUS_SCORE >= 70 THEN 'CRITICAL'
        WHEN BUDGET_RISK_SCORE + MILESTONE_RISK_SCORE + RISK_LOG_SCORE + STATUS_SCORE >= 50 THEN 'HIGH'
        WHEN BUDGET_RISK_SCORE + MILESTONE_RISK_SCORE + RISK_LOG_SCORE + STATUS_SCORE >= 30 THEN 'MEDIUM'
        ELSE 'LOW'
    END,
    'score_breakdown', OBJECT_CONSTRUCT(
        'budget_risk', OBJECT_CONSTRUCT('score', BUDGET_RISK_SCORE, 'max', 25, 
            'detail', 'Budget consumed: ' || BUDGET_CONSUMED_PCT || '% vs Timeline progress: ' || TIMELINE_PROGRESS_PCT || '%'),
        'milestone_risk', OBJECT_CONSTRUCT('score', MILESTONE_RISK_SCORE, 'max', 25,
            'detail', MILESTONES_DELAYED || ' delayed out of ' || TOTAL_MILESTONES || ' milestones'),
        'risk_register', OBJECT_CONSTRUCT('score', RISK_LOG_SCORE, 'max', 30,
            'detail', OPEN_RISKS || ' open risks (' || CRITICAL_RISKS || ' critical, ' || HIGH_RISKS || ' high)'),
        'status_indicator', OBJECT_CONSTRUCT('score', STATUS_SCORE, 'max', 20,
            'detail', 'Current status: ' || STATUS)
    ),
    'financial_summary', OBJECT_CONSTRUCT(
        'total_billed', TOTAL_BILLED,
        'budget_consumed_pct', BUDGET_CONSUMED_PCT,
        'timeline_progress_pct', TIMELINE_PROGRESS_PCT,
        'avg_margin_pct', ROUND(AVG_MARGIN, 1)
    ),
    'recommendation', CASE 
        WHEN BUDGET_RISK_SCORE + MILESTONE_RISK_SCORE + RISK_LOG_SCORE + STATUS_SCORE >= 70 
            THEN 'IMMEDIATE ACTION REQUIRED: Escalate to senior leadership. Consider scope reduction and budget reallocation.'
        WHEN BUDGET_RISK_SCORE + MILESTONE_RISK_SCORE + RISK_LOG_SCORE + STATUS_SCORE >= 50 
            THEN 'HIGH ATTENTION: Schedule partner review meeting. Address top risks and consider timeline adjustment.'
        WHEN BUDGET_RISK_SCORE + MILESTONE_RISK_SCORE + RISK_LOG_SCORE + STATUS_SCORE >= 30 
            THEN 'MONITOR CLOSELY: Review risk mitigation plans. Ensure resources are adequate.'
        ELSE 'ON TRACK: Continue standard monitoring cadence.'
    END
) AS risk_assessment
FROM scoring
$$;

GRANT USAGE ON FUNCTION CALCULATE_RISK_SCORE(VARCHAR) TO ROLE ACCOUNTADMIN;

-- Test calls (commented out)
-- SELECT BCG_PROJECT_MGMT.TOOLS.CALCULATE_RISK_SCORE('PRJ006');  -- At Risk project
-- SELECT BCG_PROJECT_MGMT.TOOLS.CALCULATE_RISK_SCORE('PRJ001');  -- Active healthy project

SELECT 'Risk scoring engine created successfully' AS status;
