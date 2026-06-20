/*=============================================================================
  CUSTOM TOOL 1: Email Notification
  
  Sends formatted project alert emails to partners/stakeholders.
  Uses Snowflake's SYSTEM$SEND_EMAIL (notification integration) or
  external SMTP via external access integration.
  
  The agent invokes this when users say things like:
  - "Alert the partner about project X being at risk"
  - "Send an email update about the budget overrun"
  - "Notify Sarah Chen about the milestone delay"
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA TOOLS;
USE WAREHOUSE DEMO_WH;

-- First, create a notification integration for email
CREATE OR REPLACE NOTIFICATION INTEGRATION PROJECT_EMAIL_NOTIFICATIONS
  TYPE = EMAIL
  ENABLED = TRUE
  ALLOWED_RECIPIENTS = (
    'a.winters@consultiqdemo.com', 'r.patel@consultiqdemo.com', 'c.liu@consultiqdemo.com',
    'm.thompson@consultiqdemo.com', 's.chen@consultiqdemo.com', 'd.okafor@consultiqdemo.com',
    'j.walsh@consultiqdemo.com', 'h.tanaka@consultiqdemo.com', 'e.volkov@consultiqdemo.com',
    'm.barrett@consultiqdemo.com', 'p.sharma@consultiqdemo.com', 't.weber@consultiqdemo.com',
    'a.foster@consultiqdemo.com', 'c.mendez@consultiqdemo.com', 's.martin@consultiqdemo.com',
    'j.nakamura@consultiqdemo.com', 'r.stone@consultiqdemo.com', 'a.hassan@consultiqdemo.com',
    'l.bennett@consultiqdemo.com', 'k.zhang@consultiqdemo.com'
  );

-- Main email notification stored procedure
CREATE OR REPLACE PROCEDURE SEND_PROJECT_ALERT(
    P_PROJECT_ID VARCHAR,
    P_ALERT_TYPE VARCHAR,      -- 'risk_escalation', 'budget_warning', 'milestone_delay', 'status_update'
    P_ADDITIONAL_MESSAGE VARCHAR DEFAULT NULL
)
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS
BEGIN
    -- Gather project details
    LET v_project_name VARCHAR;
    LET v_client_name VARCHAR;
    LET v_partner_email VARCHAR;
    LET v_partner_name VARCHAR;
    LET v_status VARCHAR;
    LET v_budget FLOAT;
    LET v_budget_consumed FLOAT;
    LET v_open_risks INT;
    LET v_critical_risks INT;
    LET v_delayed_milestones INT;
    LET v_subject VARCHAR;
    LET v_body VARCHAR;
    
    -- Get project + partner info
    SELECT p.PROJECT_NAME, c.COMPANY_NAME, pa.EMAIL, pa.PARTNER_NAME, 
           p.STATUS, p.BUDGET_AMOUNT
    INTO :v_project_name, :v_client_name, :v_partner_email, :v_partner_name,
         :v_status, :v_budget
    FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p
    JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID = c.CLIENT_ID
    JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa ON p.PARTNER_LEAD_ID = pa.PARTNER_ID
    WHERE p.PROJECT_ID = :P_PROJECT_ID;
    
    -- Get financial summary
    SELECT ROUND(SUM(REVENUE) / :v_budget * 100, 1)
    INTO :v_budget_consumed
    FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING
    WHERE PROJECT_ID = :P_PROJECT_ID;
    
    -- Get risk counts
    SELECT COUNT(*), 
           SUM(CASE WHEN SEVERITY = 'Critical' THEN 1 ELSE 0 END)
    INTO :v_open_risks, :v_critical_risks
    FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_RISK_LOG
    WHERE PROJECT_ID = :P_PROJECT_ID 
      AND STATUS IN ('Open', 'Escalated');
    
    -- Get delayed milestones
    SELECT COUNT(*)
    INTO :v_delayed_milestones
    FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_PROJECT_MILESTONES
    WHERE PROJECT_ID = :P_PROJECT_ID AND STATUS = 'Delayed';
    
    -- Build email subject based on alert type
    CASE :P_ALERT_TYPE
        WHEN 'risk_escalation' THEN
            v_subject := '🚨 [ESCALATION] Risk Alert: ' || :v_project_name;
        WHEN 'budget_warning' THEN
            v_subject := '⚠️ [BUDGET] Warning: ' || :v_project_name || ' - ' || :v_budget_consumed || '% consumed';
        WHEN 'milestone_delay' THEN
            v_subject := '📅 [DELAY] Milestone Alert: ' || :v_project_name;
        ELSE
            v_subject := '📋 [UPDATE] Project Status: ' || :v_project_name;
    END CASE;
    
    -- Build HTML email body
    v_body := '<html><body style="font-family: Arial, sans-serif; max-width: 600px;">';
    v_body := :v_body || '<div style="background: #1a1a2e; color: white; padding: 20px; border-radius: 8px 8px 0 0;">';
    v_body := :v_body || '<h2 style="margin:0;">Project Intelligence Alert</h2></div>';
    v_body := :v_body || '<div style="border: 1px solid #e0e0e0; padding: 20px; border-radius: 0 0 8px 8px;">';
    
    v_body := :v_body || '<h3>Project: ' || :v_project_name || '</h3>';
    v_body := :v_body || '<p><strong>Client:</strong> ' || :v_client_name || '</p>';
    v_body := :v_body || '<p><strong>Status:</strong> <span style="color:' || 
              CASE :v_status WHEN 'At Risk' THEN 'red' WHEN 'Active' THEN 'green' ELSE 'orange' END 
              || '; font-weight:bold;">' || :v_status || '</span></p>';
    
    v_body := :v_body || '<table style="width:100%; border-collapse:collapse; margin:15px 0;">';
    v_body := :v_body || '<tr style="background:#f5f5f5;"><td style="padding:8px; border:1px solid #ddd;"><strong>Budget</strong></td>';
    v_body := :v_body || '<td style="padding:8px; border:1px solid #ddd;">$' || TO_VARCHAR(:v_budget, '999,999,999') || '</td></tr>';
    v_body := :v_body || '<tr><td style="padding:8px; border:1px solid #ddd;"><strong>Budget Consumed</strong></td>';
    v_body := :v_body || '<td style="padding:8px; border:1px solid #ddd;">' || :v_budget_consumed || '%</td></tr>';
    v_body := :v_body || '<tr style="background:#f5f5f5;"><td style="padding:8px; border:1px solid #ddd;"><strong>Open Risks</strong></td>';
    v_body := :v_body || '<td style="padding:8px; border:1px solid #ddd;">' || :v_open_risks || ' (' || :v_critical_risks || ' critical)</td></tr>';
    v_body := :v_body || '<tr><td style="padding:8px; border:1px solid #ddd;"><strong>Delayed Milestones</strong></td>';
    v_body := :v_body || '<td style="padding:8px; border:1px solid #ddd;">' || :v_delayed_milestones || '</td></tr>';
    v_body := :v_body || '</table>';
    
    -- Add additional message if provided
    IF (:P_ADDITIONAL_MESSAGE IS NOT NULL) THEN
        v_body := :v_body || '<div style="background:#fff3cd; padding:12px; border-radius:4px; margin:15px 0;">';
        v_body := :v_body || '<strong>Additional Context:</strong><br/>' || :P_ADDITIONAL_MESSAGE || '</div>';
    END IF;
    
    v_body := :v_body || '<p style="color:#666; font-size:12px; margin-top:20px;">This alert was generated by the Project Intelligence Agent. ';
    v_body := :v_body || 'Please review in the project dashboard for full details.</p>';
    v_body := :v_body || '</div></body></html>';
    
    -- Send the email using Snowflake notification integration
    CALL SYSTEM$SEND_EMAIL(
        'PROJECT_EMAIL_NOTIFICATIONS',
        :v_partner_email,
        :v_subject,
        :v_body,
        'text/html'
    );
    
    -- Log the notification
    RETURN 'Email alert sent successfully to ' || :v_partner_name || ' (' || :v_partner_email || ') ' ||
           'regarding project "' || :v_project_name || '" [' || :P_ALERT_TYPE || ']. ' ||
           'Summary: Status=' || :v_status || ', Budget=' || :v_budget_consumed || '% consumed, ' ||
           'Open Risks=' || :v_open_risks || ', Delayed Milestones=' || :v_delayed_milestones;
END;

-- Grant execute to roles
GRANT USAGE ON PROCEDURE SEND_PROJECT_ALERT(VARCHAR, VARCHAR, VARCHAR) TO ROLE ACCOUNTADMIN;

-- Test call (commented out for safety)
-- CALL BCG_PROJECT_MGMT.TOOLS.SEND_PROJECT_ALERT('PRJ006', 'risk_escalation', 'Regulatory changes require immediate partner attention');

SELECT 'Email notification tool created successfully' AS status;
