# Project Intelligence Agent - Cortex Intelligence Custom Tools Demo

A comprehensive demo showcasing **Snowflake Cortex Intelligence** custom tools capabilities, built around a realistic management consulting firm project management use case.

## What This Demo Shows

An AI agent with **8 custom tools** that can:

1. **Calculate risk scores** — Composite 0-100 scoring with multi-factor analysis (UDF)
2. **Forecast budgets** — Trend-based projections with overrun prediction (Stored Procedure)
3. **Generate PowerPoint reports** — Actual .pptx files with tables/charts (Stored Procedure)
4. **Generate Streamlit dashboards** — Complete .py apps from conversation context (Stored Procedure)
5. **Query project costs** — Multi-currency cost analytics with 12 query types (UDF)
6. **Send email alerts** — Formatted notifications to stakeholders (UDF)
7. **Send Slack notifications** — Rich channel messages (UDF)
8. **Search documents** — Semantic search over project docs (Cortex Search)

Plus **Data to Chart** for visualizations.

## Architecture

```
User (Natural Language) → Cortex Agent → Tool Selection → Execute → Respond
                                ├── query_project_costs (cost/revenue/geography)
                                ├── calculate_risk_score (risk assessment)
                                ├── forecast_project_budget (budget projections)
                                ├── generate_ppt_report (PowerPoint files)
                                ├── generate_streamlit_report (dashboard apps)
                                ├── send_project_alert (email)
                                ├── send_slack_notification (Slack)
                                ├── DocSearch (Cortex Search)
                                └── data_to_chart (visualizations)
```

## Dataset

- **15 clients** across industries
- **20 managing partners** with practice areas
- **50 consultants** at various levels
- **50 consulting projects** ($120M+ portfolio)
- **264 monthly billing records** with revenue, cost, margins
- **52 milestones** with completion tracking
- **22 risk log entries** with severity and mitigation
- **10 unstructured documents** (meeting notes, SOWs, risk reports)
- **3000 weekly timesheet records** (RAW_LOAD) with multi-currency costs across 7 countries
- **7 exchange rates** for USD conversion

## Setup Instructions

### Prerequisites
- Snowflake account with ACCOUNTADMIN role
- Cortex features enabled (cross-region inference recommended)

### Deployment Steps (run in order)

```bash
# Step 1: Infrastructure
01_setup/01_create_infrastructure.sql

# Step 2: Core dataset
01_setup/02_create_dataset.sql

# Step 3: Cortex Search service
01_setup/03_create_search_service.sql

# Step 4: Exchange rates and cost views (for RAW_LOAD)
01_setup/04_create_exchange_rates_and_views.sql

# Step 5: Custom Tools (run all 7)
03_custom_tools/01_email_notification.sql
03_custom_tools/02_ppt_report_generator.sql
03_custom_tools/03_risk_scoring_engine.sql
03_custom_tools/04_budget_forecaster.sql
03_custom_tools/05_slack_notification.sql
03_custom_tools/06_streamlit_report_generator.sql
03_custom_tools/07_project_cost_query.sql

# Step 6: Create the Agent (run in Snowsight for $$ support)
04_agent/create_agent.sql
```

### Testing the Agent
- **Snowsight**: AI & ML → Agents → PROJECT_INTELLIGENCE_AGENT → Playground
- **Cortex Code**: Ask questions directly

## Sample Questions to Try

### Cost & Revenue Analytics (query_project_costs)
- "What is the total cost incurred across all projects?"
- "What is the total cost incurred by Jason Johnson?"
- "Show project costs converted into USD"
- "Which are the top 5 projects by total cost?"
- "Which project generated the maximum revenue?"
- "Are there any internal fund transfers between projects?"
- "What is the total partner cost across all project codes?"
- "What is the utilization rate for the top 5 projects?"
- "Show revenue broken down by country and city"
- "Which are the top 5 cities with highest costs?"
- "Show weekly trend of costs for project 44604"

### Risk & Budget (calculate_risk_score, forecast_project_budget)
- "Calculate risk score for PRJ017"
- "Forecast budget for PRJ033 for the next 6 months"
- "Which projects are at risk and why?"

### Reports & Actions
- "Generate a portfolio review PowerPoint"
- "Create a project status report for PRJ006"
- "Build me a Streamlit dashboard for the at-risk projects"
- "Alert David Okafor about the Energy Transition budget"
- "Post a Slack notification about the Supply Chain milestone"

### Document Search (DocSearch)
- "Find meeting notes about the payments platform"
- "What did the steering committee decide about the pilot?"

## File Structure

```
cortex-intelligence-demo/
├── 01_setup/
│   ├── 01_create_infrastructure.sql
│   ├── 02_create_dataset.sql
│   ├── 03_create_search_service.sql
│   └── 04_create_exchange_rates_and_views.sql
├── 02_semantic_view/
│   └── project_analytics_semantic_view.sql
├── 03_custom_tools/
│   ├── 01_email_notification.sql       (UDF)
│   ├── 02_ppt_report_generator.sql     (Stored Procedure)
│   ├── 03_risk_scoring_engine.sql      (UDF)
│   ├── 04_budget_forecaster.sql        (Stored Procedure)
│   ├── 05_slack_notification.sql       (UDF)
│   ├── 06_streamlit_report_generator.sql (Stored Procedure)
│   └── 07_project_cost_query.sql       (UDF)
├── 04_agent/
│   └── create_agent.sql
├── 05_streamlit_app/
│   └── app.py                          (Requires Container Runtime)
├── 06_demo_script/
│   └── demo_walkthrough.md
└── README.md
```

## Key Technical Notes

- **Agent tool types**: Custom tools use `type: generic` in `tool_spec`
- **UDFs vs Procedures**: UDFs use `type: function` in `tool_resources`, Procedures use `type: procedure`
- **Parameter types**: All procedure params should be VARCHAR (agent always sends strings)
- **All params required**: Mark all params as `required` to prevent agent from skipping them
- **Streamlit**: The SiS app requires Container Runtime (not Warehouse) for agent API calls
- **Trial accounts**: External Access Integrations not available; email/Slack tools simulate the action

## Cleanup

```sql
DROP DATABASE IF EXISTS BCG_PROJECT_MGMT;
DROP WAREHOUSE IF EXISTS DEMO_WH;
```
