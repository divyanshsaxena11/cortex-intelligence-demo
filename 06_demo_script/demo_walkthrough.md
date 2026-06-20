# Project Intelligence Agent - Demo Walkthrough

## Demo Narrative (8-10 minutes)

> "Today I'll show you how Snowflake Cortex Intelligence goes beyond simple chat — we've built an AI agent with **8 custom tools** that can analyze project costs across currencies, assess risks, forecast budgets, generate PowerPoint reports, build live dashboards, and send notifications — all through natural language."

---

## Scene Setting (30 seconds)

"Imagine you're a Managing Partner at a global consulting firm with 50+ projects across 7 countries. You need instant visibility into costs, revenue, utilization, and risks — plus the ability to take action. That's what we've built."

---

## Demo Flow

### Act 1: Cost & Revenue Analytics (query_project_costs tool)

**Prompt 1:** "What is the total cost incurred across all projects?"
> Shows the agent calling `query_project_costs('total_cost', '')` — returns total cost in USD across all 3000 records.

**Prompt 2:** "Which are the top 5 projects by total cost?"
> Shows `top5_cost` query type with project codes and amounts.

**Prompt 3:** "Show me revenue broken down by country and city"
> Shows `revenue_by_geography` — multi-currency data converted to USD automatically.

**Prompt 4:** "Which are the top 5 cities where we're incurring the highest costs?"
> Shows `top5_cities_cost` — geographic cost concentration.

**Talking point:** "This single custom tool handles 12 different query types — total costs, manager analysis, currency conversion, geography breakdowns, utilization, and weekly trends. One UDF, infinite questions."

---

### Act 2: Manager & Utilization Analysis

**Prompt 5:** "What is the total cost incurred by Jason Johnson?"
> Shows `manager_cost` with filter — returns their total cost, revenue, projects, hours, utilization.

**Prompt 6:** "What is the utilization rate for the top 5 projects?"
> Shows `utilization_top5` — hours vs 40-hour standard work week.

**Prompt 7:** "Show project costs converted into USD"
> Shows `cost_in_usd` — local currency amounts alongside USD-converted values with exchange rates.

---

### Act 3: Risk Assessment (calculate_risk_score tool)

**Prompt 8:** "Calculate the risk score for the Mining Digital Twin project (PRJ017)"
> Shows the composite 0-100 score with breakdown: budget risk, milestone risk, risk register, status indicator.

**Talking point:** "This is a custom UDF that combines 4 risk signals into one actionable score. The agent decides when to call it based on intent."

---

### Act 4: Budget Forecasting (forecast_project_budget tool)

**Prompt 9:** "Forecast the budget for the Global Payments Platform (PRJ033) for the next 6 months"
> Shows trend analysis (accelerating/stable/decelerating), projected total, overrun prediction, and recommendation.

---

### Act 5: Document Intelligence (Cortex Search)

**Prompt 10:** "Find the latest meeting notes about the Global Payments Platform architecture"
> Cortex Search retrieves the Architecture Review Board meeting notes with specific decisions and action items.

---

### Act 6: Report Generation (generate_ppt_report + generate_streamlit_report)

**Prompt 11:** "Generate a portfolio review PowerPoint presentation"
> The agent generates an actual .pptx file with 5 slides and returns a **clickable download URL**.

**Prompt 12:** "Now build me a Streamlit dashboard summarizing the at-risk projects we discussed"
> The agent:
> 1. Summarizes conversation insights into the P_SECTIONS parameter
> 2. Passes project IDs from the discussion
> 3. Generates a complete .py file with KPIs, charts, tables
> 4. Returns download URL + deployment SQL

**Talking point:** "The agent just built a deployable Streamlit app from our conversation. Download it, paste it into Snowsight, and you have a live dashboard."

---

### Act 7: Notifications & Actions

**Prompt 13:** "Alert David Okafor about the Energy Transition project budget concerns"
> Shows the email tool constructing a formatted alert with metrics summary.

**Prompt 14:** "Post a Slack notification about the Supply Chain pilot being approved"
> Shows the Slack tool with rich message formatting.

---

## Key Differentiators

| Capability | Traditional BI | Cortex Intelligence |
|-----------|---------------|---------------------|
| Querying | SQL + dashboards | Natural language |
| Multi-currency | Manual conversion | Automatic USD conversion |
| Reports | Scheduled, static | On-demand PowerPoint + Streamlit |
| Risk Assessment | Periodic review | Real-time composite scoring |
| Budget Forecast | Spreadsheet models | AI-driven trend analysis |
| Notifications | Separate tools | Integrated in conversation |
| Dashboards | Weeks to build | Generated in seconds |

---

## Architecture Talking Points

1. **Custom Tools = UDFs + Stored Procedures** — anything in Python/SQL becomes an agent tool
2. **UDFs for queries** (type: function), **Procedures for actions** (type: procedure)
3. **Governed by Snowflake RBAC** — agent respects all access controls
4. **No infrastructure** — fully serverless
5. **Multi-currency** — automatic conversion via exchange rate table
6. **Real file generation** — actual .pptx and .py files uploaded to stages

---

## Handling Q&A

**Q: How are custom tools different from Cortex Analyst?**
> Cortex Analyst does text-to-SQL over your data. Custom tools run arbitrary logic — file generation, external APIs, scoring engines, complex calculations. They complement each other.

**Q: Can we connect to Jira/Salesforce/ServiceNow?**
> Yes — via External Access Integrations (for direct API calls) or MCP Connectors (for remote tool servers). Same pattern as the Slack tool.

**Q: How does the agent decide which tool to use?**
> The orchestration LLM reads the tool descriptions and input schemas, then selects the best tool based on user intent. You guide it with orchestration instructions.

**Q: What about security?**
> Everything runs within Snowflake's governance boundary. The agent inherits the user's role permissions. Custom tools execute with CALLER rights.

**Q: Can the Streamlit dashboard connect to live data?**
> The generated app embeds the data snapshot. For live data, modify it to query Snowflake directly using `get_active_session()` — takes 5 minutes to adapt.
