/*=============================================================================
  PROJECT INTELLIGENCE DEMO - Cortex Agent Definition (FINAL)
  
  Agent with 8 custom tools + Cortex Search + Data to Chart.
  
  IMPORTANT NOTES:
  - Custom tools use type: "generic" in tool_spec
  - UDFs use type: "function" in tool_resources
  - Stored Procedures use type: "procedure" in tool_resources
  - All procedure params should be VARCHAR for agent compatibility
  - All params listed as "required" to avoid agent skipping them
  
  To deploy, run this in Snowsight (supports $$ delimiters) or via:
    snow sql --stdin < create_agent.sql
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA TOOLS;
USE WAREHOUSE DEMO_WH;

-- DROP AGENT IF EXISTS BCG_PROJECT_MGMT.TOOLS.PROJECT_INTELLIGENCE_AGENT;

CREATE OR REPLACE AGENT BCG_PROJECT_MGMT.TOOLS.PROJECT_INTELLIGENCE_AGENT
FROM SPECIFICATION
$$
tools:
  - tool_spec:
      type: generic
      name: calculate_risk_score
      description: Calculates composite risk score (0-100) for a project.
      input_schema:
        type: object
        properties:
          P_PROJECT_ID:
            type: string
            description: Project ID e.g. PRJ006
        required:
          - P_PROJECT_ID
  - tool_spec:
      type: generic
      name: forecast_project_budget
      description: Forecasts budget burn with trend analysis and overrun prediction.
      input_schema:
        type: object
        properties:
          P_PROJECT_ID:
            type: string
            description: Project ID
          P_FORECAST_MONTHS:
            type: string
            description: Months to forecast
        required:
          - P_PROJECT_ID
          - P_FORECAST_MONTHS
  - tool_spec:
      type: generic
      name: send_project_alert
      description: Sends email alert to project lead partner.
      input_schema:
        type: object
        properties:
          P_PROJECT_ID:
            type: string
            description: Project ID
          P_ALERT_TYPE:
            type: string
            description: risk_escalation, budget_warning, milestone_delay, or status_update
          P_ADDITIONAL_MESSAGE:
            type: string
            description: Context message
        required:
          - P_PROJECT_ID
          - P_ALERT_TYPE
          - P_ADDITIONAL_MESSAGE
  - tool_spec:
      type: generic
      name: send_slack_notification
      description: Posts to Slack channel with project details.
      input_schema:
        type: object
        properties:
          P_PROJECT_ID:
            type: string
            description: Project ID
          P_NOTIFICATION_TYPE:
            type: string
            description: milestone_complete, risk_alert, budget_warning, or general_update
          P_MESSAGE:
            type: string
            description: Custom message
          P_CHANNEL:
            type: string
            description: Slack channel
        required:
          - P_PROJECT_ID
          - P_NOTIFICATION_TYPE
          - P_MESSAGE
          - P_CHANNEL
  - tool_spec:
      type: generic
      name: generate_ppt_report
      description: Generates PowerPoint PPTX file. Returns download URL.
      input_schema:
        type: object
        properties:
          P_REPORT_TYPE:
            type: string
            description: project_status, portfolio_review, partner_performance, or client_report
          P_FILTER_ID:
            type: string
            description: Project/client ID or null
          P_TIME_PERIOD:
            type: string
            description: all_time, last_quarter, last_month, or ytd
        required:
          - P_REPORT_TYPE
          - P_FILTER_ID
          - P_TIME_PERIOD
  - tool_spec:
      type: generic
      name: generate_streamlit_report
      description: Generates a Streamlit dashboard app from conversation. Returns download URL.
      input_schema:
        type: object
        properties:
          P_REPORT_TITLE:
            type: string
            description: Dashboard title
          P_SECTIONS:
            type: string
            description: JSON array of insight strings
          P_PROJECTS:
            type: string
            description: Comma-separated project IDs or empty
        required:
          - P_REPORT_TITLE
          - P_SECTIONS
          - P_PROJECTS
  - tool_spec:
      type: generic
      name: query_project_costs
      description: Queries project cost/revenue data with multi-currency USD conversion. Supports total_cost, manager_cost, manager_projects, top5_cost, top_revenue, internal_transfers, partner_cost, utilization_top5, revenue_by_geography, top5_cities_cost, weekly_trend, cost_in_usd.
      input_schema:
        type: object
        properties:
          P_QUERY_TYPE:
            type: string
            description: Query type from the list above
          P_FILTER:
            type: string
            description: Manager name, project code, or empty string
        required:
          - P_QUERY_TYPE
          - P_FILTER
  - tool_spec:
      type: cortex_search
      name: DocSearch
      description: Searches project documents.
  - tool_spec:
      type: data_to_chart
      name: data_to_chart
      description: Generates charts from data.

tool_resources:
  calculate_risk_score:
    type: function
    execution_environment:
      type: warehouse
      warehouse: DEMO_WH
    identifier: BCG_PROJECT_MGMT.TOOLS.CALCULATE_RISK_SCORE
  forecast_project_budget:
    type: procedure
    execution_environment:
      type: warehouse
      warehouse: DEMO_WH
    identifier: BCG_PROJECT_MGMT.TOOLS.FORECAST_PROJECT_BUDGET
  send_project_alert:
    type: function
    execution_environment:
      type: warehouse
      warehouse: DEMO_WH
    identifier: BCG_PROJECT_MGMT.TOOLS.SEND_PROJECT_ALERT
  send_slack_notification:
    type: function
    execution_environment:
      type: warehouse
      warehouse: DEMO_WH
    identifier: BCG_PROJECT_MGMT.TOOLS.SEND_SLACK_NOTIFICATION
  generate_ppt_report:
    type: procedure
    execution_environment:
      type: warehouse
      warehouse: DEMO_WH
    identifier: BCG_PROJECT_MGMT.TOOLS.GENERATE_PPT_REPORT
  generate_streamlit_report:
    type: procedure
    execution_environment:
      type: warehouse
      warehouse: DEMO_WH
    identifier: BCG_PROJECT_MGMT.TOOLS.GENERATE_STREAMLIT_REPORT
  query_project_costs:
    type: function
    execution_environment:
      type: warehouse
      warehouse: DEMO_WH
    identifier: BCG_PROJECT_MGMT.TOOLS.QUERY_PROJECT_COSTS
  DocSearch:
    name: BCG_PROJECT_MGMT.ANALYTICS.PROJECT_DOC_SEARCH
    max_results: 5

instructions:
  response: You are the Project Intelligence Assistant. Be concise, executive-focused. Display download URLs as clickable links. Format currency with dollar signs.
  orchestration: Use query_project_costs for cost/revenue/utilization/geography/manager questions. Use calculate_risk_score for risk. Use forecast_project_budget for budget forecasts. Use generate_ppt_report for PowerPoint. Use generate_streamlit_report for dashboards. Use send_project_alert for email. Use send_slack_notification for Slack. Use DocSearch for documents.
$$;
