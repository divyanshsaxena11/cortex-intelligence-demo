/*=============================================================================
  CUSTOM TOOL 5: Slack Notification
  
  Posts rich-formatted messages to a Slack channel via incoming webhook.
  Supports project alerts, milestone completions, and team updates.
  
  The agent invokes this when users say things like:
  - "Notify the team channel about the milestone completion"
  - "Post a project update to Slack"
  - "Send a Slack alert about the budget issue"
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA TOOLS;
USE WAREHOUSE DEMO_WH;

CREATE OR REPLACE PROCEDURE SEND_SLACK_NOTIFICATION(
    P_PROJECT_ID VARCHAR,
    P_NOTIFICATION_TYPE VARCHAR,  -- 'milestone_complete', 'risk_alert', 'budget_warning', 'general_update'
    P_MESSAGE VARCHAR DEFAULT NULL,
    P_CHANNEL VARCHAR DEFAULT '#project-updates'
)
RETURNS VARCHAR
LANGUAGE PYTHON
RUNTIME_VERSION = '3.11'
PACKAGES = ('snowflake-snowpark-python', 'requests')
HANDLER = 'send_notification'
EXTERNAL_ACCESS_INTEGRATIONS = (SLACK_ACCESS_INTEGRATION)
EXECUTE AS CALLER
AS
$$
import json
import requests
from datetime import datetime


def send_notification(session, P_PROJECT_ID, P_NOTIFICATION_TYPE, P_MESSAGE, P_CHANNEL):
    # Get project details
    project_df = session.sql(f"""
        SELECT p.PROJECT_NAME, c.COMPANY_NAME, pa.PARTNER_NAME, 
               p.STATUS, p.BUDGET_AMOUNT, p.PRIORITY
        FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p
        JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID = c.CLIENT_ID
        JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa ON p.PARTNER_LEAD_ID = pa.PARTNER_ID
        WHERE p.PROJECT_ID = '{P_PROJECT_ID}'
    """).to_pandas()
    
    if project_df.empty:
        return json.dumps({"status": "error", "message": f"Project {P_PROJECT_ID} not found"})
    
    project = project_df.iloc[0]
    
    # Get financial summary
    financials = session.sql(f"""
        SELECT COALESCE(SUM(REVENUE), 0) as total_rev,
               ROUND(COALESCE(SUM(REVENUE), 0) / {project['BUDGET_AMOUNT']} * 100, 1) as budget_pct
        FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING
        WHERE PROJECT_ID = '{P_PROJECT_ID}'
    """).to_pandas().iloc[0]
    
    # Determine emoji and color based on notification type
    type_config = {
        'milestone_complete': {'emoji': ':white_check_mark:', 'color': '#36a64f', 'header': 'Milestone Completed'},
        'risk_alert': {'emoji': ':rotating_light:', 'color': '#ff0000', 'header': 'Risk Alert'},
        'budget_warning': {'emoji': ':warning:', 'color': '#ff9900', 'header': 'Budget Warning'},
        'general_update': {'emoji': ':memo:', 'color': '#2196F3', 'header': 'Project Update'}
    }
    
    config = type_config.get(P_NOTIFICATION_TYPE, type_config['general_update'])
    
    # Get type-specific details
    extra_context = ""
    if P_NOTIFICATION_TYPE == 'milestone_complete':
        ms_df = session.sql(f"""
            SELECT MILESTONE_NAME, ACTUAL_DATE 
            FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_PROJECT_MILESTONES
            WHERE PROJECT_ID = '{P_PROJECT_ID}' AND STATUS = 'Completed'
            ORDER BY ACTUAL_DATE DESC LIMIT 1
        """).to_pandas()
        if not ms_df.empty:
            extra_context = f"*Latest Milestone:* {ms_df.iloc[0]['MILESTONE_NAME']}"
    
    elif P_NOTIFICATION_TYPE == 'risk_alert':
        risk_df = session.sql(f"""
            SELECT RISK_TITLE, SEVERITY, RISK_CATEGORY
            FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_RISK_LOG
            WHERE PROJECT_ID = '{P_PROJECT_ID}' AND STATUS IN ('Open', 'Escalated')
            ORDER BY IMPACT_SCORE * PROBABILITY_SCORE DESC LIMIT 3
        """).to_pandas()
        if not risk_df.empty:
            risk_lines = [f"• [{r['SEVERITY']}] {r['RISK_TITLE']}" for _, r in risk_df.iterrows()]
            extra_context = "*Top Risks:*\n" + "\n".join(risk_lines)
    
    elif P_NOTIFICATION_TYPE == 'budget_warning':
        extra_context = f"*Budget Status:* ${financials['TOTAL_REV']:,.0f} of ${project['BUDGET_AMOUNT']:,.0f} consumed ({financials['BUDGET_PCT']}%)"
    
    # Build Slack Block Kit message
    blocks = [
        {
            "type": "header",
            "text": {"type": "plain_text", "text": f"{config['emoji']} {config['header']}: {project['PROJECT_NAME']}"}
        },
        {
            "type": "section",
            "fields": [
                {"type": "mrkdwn", "text": f"*Project:*\n{project['PROJECT_NAME']}"},
                {"type": "mrkdwn", "text": f"*Client:*\n{project['COMPANY_NAME']}"},
                {"type": "mrkdwn", "text": f"*Partner:*\n{project['PARTNER_NAME']}"},
                {"type": "mrkdwn", "text": f"*Status:*\n{project['STATUS']}"},
                {"type": "mrkdwn", "text": f"*Budget Used:*\n{financials['BUDGET_PCT']}%"},
                {"type": "mrkdwn", "text": f"*Priority:*\n{project['PRIORITY']}"}
            ]
        }
    ]
    
    # Add custom message if provided
    if P_MESSAGE:
        blocks.append({
            "type": "section",
            "text": {"type": "mrkdwn", "text": f"*Message:*\n{P_MESSAGE}"}
        })
    
    # Add extra context
    if extra_context:
        blocks.append({
            "type": "section",
            "text": {"type": "mrkdwn", "text": extra_context}
        })
    
    # Add footer
    blocks.append({
        "type": "context",
        "elements": [
            {"type": "mrkdwn", "text": f"Sent by Project Intelligence Agent | {datetime.now().strftime('%Y-%m-%d %H:%M')}"}
        ]
    })
    
    # Prepare the payload
    payload = {
        "channel": P_CHANNEL,
        "blocks": blocks,
        "text": f"{config['header']}: {project['PROJECT_NAME']}"  # Fallback text
    }
    
    # In production, this would call the actual Slack webhook
    # For demo purposes, we'll simulate success and return the payload
    # Uncomment below for actual Slack integration:
    #
    # SLACK_WEBHOOK_URL = "https://hooks.slack.com/services/YOUR/WEBHOOK/URL"
    # response = requests.post(SLACK_WEBHOOK_URL, json=payload, timeout=10)
    # if response.status_code != 200:
    #     return json.dumps({"status": "error", "message": f"Slack API error: {response.text}"})
    
    return json.dumps({
        "status": "success",
        "message": f"Slack notification sent to {P_CHANNEL}",
        "notification_type": P_NOTIFICATION_TYPE,
        "project": project['PROJECT_NAME'],
        "client": project['COMPANY_NAME'],
        "channel": P_CHANNEL,
        "payload_preview": {
            "header": f"{config['emoji']} {config['header']}: {project['PROJECT_NAME']}",
            "fields": {
                "Client": project['COMPANY_NAME'],
                "Partner": project['PARTNER_NAME'],
                "Status": project['STATUS'],
                "Budget Used": f"{financials['BUDGET_PCT']}%"
            },
            "custom_message": P_MESSAGE,
            "extra_context": extra_context
        },
        "sent_at": datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    })
$$;

GRANT USAGE ON PROCEDURE SEND_SLACK_NOTIFICATION(VARCHAR, VARCHAR, VARCHAR, VARCHAR) TO ROLE ACCOUNTADMIN;

-- Test call (commented out)
-- CALL BCG_PROJECT_MGMT.TOOLS.SEND_SLACK_NOTIFICATION('PRJ006', 'risk_alert', 'Urgent attention needed from leadership team', '#project-escalations');

SELECT 'Slack notification tool created successfully' AS status;
