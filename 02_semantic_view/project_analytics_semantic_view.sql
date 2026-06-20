/*=============================================================================
  PROJECT INTELLIGENCE DEMO - Semantic View
  
  Defines the semantic view that powers Cortex Analyst's text-to-SQL.
  This bridges business language to the underlying data model.
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA SEMANTIC;
USE WAREHOUSE DEMO_WH;

CREATE OR REPLACE SEMANTIC VIEW PROJECT_ANALYTICS_VIEW
  COMMENT = 'Semantic view for Project Management analytics - covers projects, billing, partners, clients, milestones, and risks'
  AS SEMANTIC MODEL
  $$
  name: bcg_project_analytics
  description: >
    Analytics model for a consulting firm's project management data.
    Covers project financials (billing, revenue, margins, partner profit),
    project health (milestones, risks, resource allocation), 
    partner performance, and client relationships.
    Use this to answer questions about project status, financial performance,
    partner profitability, risk assessment, and resource utilization.

  tables:
    - name: projects
      description: Consulting engagements/projects with their metadata, status, and budget
      base_table:
        database: BCG_PROJECT_MGMT
        schema: ANALYTICS
        table: DIM_PROJECTS
      primary_key:
        columns:
          - PROJECT_ID
      dimensions:
        - name: project_id
          expr: PROJECT_ID
          description: Unique project identifier
          data_type: VARCHAR
        - name: project_name
          expr: PROJECT_NAME
          description: Full name of the consulting engagement
          data_type: VARCHAR
          synonyms:
            - engagement name
            - project title
        - name: engagement_type
          expr: ENGAGEMENT_TYPE
          description: >
            Type of consulting engagement. Values: Strategy, Digital Transformation, 
            Operations, M&A, People & Organization
          data_type: VARCHAR
          synonyms:
            - project type
            - service line
        - name: status
          expr: STATUS
          description: >
            Current project status. Values: Active (ongoing), Completed (finished), 
            At Risk (problems identified), On Hold (paused)
          data_type: VARCHAR
          synonyms:
            - project status
            - health
        - name: practice_area
          expr: PRACTICE_AREA
          description: Business practice area the project belongs to
          data_type: VARCHAR
        - name: priority
          expr: PRIORITY
          description: Priority level - High, Medium, or Low
          data_type: VARCHAR
        - name: start_date
          expr: START_DATE
          description: Project start date
          data_type: DATE
        - name: end_date
          expr: END_DATE
          description: Project expected end date
          data_type: DATE
        - name: sow_signed
          expr: SOW_SIGNED
          description: Whether the Statement of Work has been signed
          data_type: BOOLEAN
      facts:
        - name: budget_amount
          expr: BUDGET_AMOUNT
          description: Total project budget in USD
          data_type: NUMBER
          synonyms:
            - budget
            - total budget
            - contract value
        - name: team_size
          expr: TEAM_SIZE
          description: Number of consultants assigned to the project
          data_type: NUMBER

    - name: clients
      description: Client companies that have engaged the firm
      base_table:
        database: BCG_PROJECT_MGMT
        schema: ANALYTICS
        table: DIM_CLIENTS
      primary_key:
        columns:
          - CLIENT_ID
      dimensions:
        - name: client_id
          expr: CLIENT_ID
          data_type: VARCHAR
        - name: company_name
          expr: COMPANY_NAME
          description: Client company name
          data_type: VARCHAR
          synonyms:
            - client name
            - client
            - customer
        - name: industry
          expr: INDUSTRY
          description: >
            Client industry sector. Values: Technology, Healthcare, Financial Services,
            Energy & Utilities, Consumer & Retail, Telecommunications, Industrial Goods,
            Transportation, Mining & Resources
          data_type: VARCHAR
          synonyms:
            - sector
        - name: tier
          expr: TIER
          description: Client importance tier - Platinum (highest), Gold, Silver
          data_type: VARCHAR
          synonyms:
            - client tier
            - importance
        - name: region
          expr: REGION
          description: Client geographic region - North America, EMEA, Asia Pacific
          data_type: VARCHAR
      facts:
        - name: annual_revenue_m
          expr: ANNUAL_REVENUE_M
          description: Client's annual revenue in millions USD
          data_type: NUMBER
        - name: employees
          expr: EMPLOYEES
          description: Number of employees at client company
          data_type: NUMBER

    - name: partners
      description: Senior partners who lead client engagements
      base_table:
        database: BCG_PROJECT_MGMT
        schema: ANALYTICS
        table: DIM_PARTNERS
      primary_key:
        columns:
          - PARTNER_ID
      dimensions:
        - name: partner_id
          expr: PARTNER_ID
          data_type: VARCHAR
        - name: partner_name
          expr: PARTNER_NAME
          description: Full name of the partner
          data_type: VARCHAR
          synonyms:
            - partner
            - lead partner
        - name: practice_area
          expr: PRACTICE_AREA
          description: Practice area the partner belongs to
          data_type: VARCHAR
        - name: region
          expr: REGION
          description: Partner's region
          data_type: VARCHAR
        - name: title
          expr: TITLE
          description: Partner's title - Senior Partner, Managing Partner, or Partner
          data_type: VARCHAR
        - name: specialization
          expr: SPECIALIZATION
          description: Partner's specific domain expertise
          data_type: VARCHAR
      facts:
        - name: utilization_target
          expr: UTILIZATION_TARGET
          description: Target billable utilization percentage (0 to 1)
          data_type: NUMBER
        - name: years_at_firm
          expr: YEARS_AT_FIRM
          description: Number of years the partner has been at the firm
          data_type: NUMBER

    - name: billing
      description: Monthly billing records showing revenue, costs, and profitability per project
      base_table:
        database: BCG_PROJECT_MGMT
        schema: ANALYTICS
        table: FACT_BILLING
      primary_key:
        columns:
          - BILLING_ID
      dimensions:
        - name: billing_month
          expr: BILLING_MONTH
          description: The month the billing applies to
          data_type: DATE
          synonyms:
            - month
            - period
        - name: invoice_status
          expr: INVOICE_STATUS
          description: Payment status - Paid, Pending, or Overdue
          data_type: VARCHAR
      facts:
        - name: hours_billed
          expr: HOURS_BILLED
          description: Total hours billed for the month
          data_type: NUMBER
          synonyms:
            - billable hours
            - hours
        - name: revenue
          expr: REVENUE
          description: Revenue billed for the month in USD
          data_type: NUMBER
          synonyms:
            - billing amount
            - fees
            - income
        - name: cost
          expr: COST
          description: Cost of delivery for the month in USD
          data_type: NUMBER
          synonyms:
            - expenses
            - delivery cost
        - name: partner_profit_share
          expr: PARTNER_PROFIT_SHARE
          description: Partner's profit share for the month in USD
          data_type: NUMBER
          synonyms:
            - partner profit
            - partner earnings
            - partner compensation
        - name: project_margin_pct
          expr: PROJECT_MARGIN_PCT
          description: Project profit margin as a percentage
          data_type: NUMBER
          synonyms:
            - margin
            - profit margin
            - profitability

    - name: milestones
      description: Project milestones and deliverable tracking
      base_table:
        database: BCG_PROJECT_MGMT
        schema: ANALYTICS
        table: FACT_PROJECT_MILESTONES
      primary_key:
        columns:
          - MILESTONE_ID
      dimensions:
        - name: milestone_name
          expr: MILESTONE_NAME
          description: Name/title of the milestone
          data_type: VARCHAR
        - name: milestone_status
          expr: STATUS
          description: >
            Milestone status. Values: Completed, In Progress, Delayed, Upcoming
          data_type: VARCHAR
        - name: deliverable_type
          expr: DELIVERABLE_TYPE
          description: Type of deliverable - Report, Workshop, Model, Presentation, Assessment
          data_type: VARCHAR
        - name: planned_date
          expr: PLANNED_DATE
          description: Originally planned completion date
          data_type: DATE
        - name: actual_date
          expr: ACTUAL_DATE
          description: Actual completion date (NULL if not yet completed)
          data_type: DATE
      facts:
        - name: completion_pct
          expr: COMPLETION_PCT
          description: Percentage of milestone completed (0-100)
          data_type: NUMBER
          synonyms:
            - progress
            - percent complete

    - name: risks
      description: Project risk log tracking identified risks, their severity, and mitigation status
      base_table:
        database: BCG_PROJECT_MGMT
        schema: ANALYTICS
        table: FACT_RISK_LOG
      primary_key:
        columns:
          - RISK_ID
      dimensions:
        - name: risk_category
          expr: RISK_CATEGORY
          description: >
            Category of risk. Values: Budget, Timeline, Scope, Resource, Technical, Client
          data_type: VARCHAR
        - name: severity
          expr: SEVERITY
          description: Severity level - Critical, High, Medium, Low
          data_type: VARCHAR
        - name: risk_title
          expr: RISK_TITLE
          description: Brief title of the risk
          data_type: VARCHAR
        - name: risk_status
          expr: STATUS
          description: >
            Current risk status. Values: Open (active), Mitigated (addressed), 
            Escalated (needs senior attention), Closed (resolved)
          data_type: VARCHAR
          synonyms:
            - status
        - name: owner
          expr: OWNER
          description: Person responsible for managing this risk
          data_type: VARCHAR
      facts:
        - name: impact_score
          expr: IMPACT_SCORE
          description: Impact severity score from 1 (low) to 10 (catastrophic)
          data_type: NUMBER
        - name: probability_score
          expr: PROBABILITY_SCORE
          description: Likelihood score from 1 (unlikely) to 10 (almost certain)
          data_type: NUMBER

    - name: resource_allocation
      description: Consultant assignments to projects with allocation percentages
      base_table:
        database: BCG_PROJECT_MGMT
        schema: ANALYTICS
        table: FACT_RESOURCE_ALLOCATION
      primary_key:
        columns:
          - ALLOCATION_ID
      dimensions:
        - name: role_on_project
          expr: ROLE_ON_PROJECT
          description: The consultant's role on the project
          data_type: VARCHAR
          synonyms:
            - role
            - position
      facts:
        - name: allocation_pct
          expr: ALLOCATION_PCT
          description: Percentage of consultant's time allocated to this project (0 to 1)
          data_type: NUMBER
          synonyms:
            - allocation
            - time allocation
            - utilization

    - name: consultants
      description: Consulting team members at various levels
      base_table:
        database: BCG_PROJECT_MGMT
        schema: ANALYTICS
        table: DIM_CONSULTANTS
      primary_key:
        columns:
          - CONSULTANT_ID
      dimensions:
        - name: consultant_name
          expr: CONSULTANT_NAME
          description: Full name of the consultant
          data_type: VARCHAR
        - name: level
          expr: LEVEL
          description: >
            Consultant seniority level. Values: Analyst, Associate, Consultant, 
            Project Leader, Principal
          data_type: VARCHAR
          synonyms:
            - seniority
            - rank
            - title
        - name: consultant_practice_area
          expr: PRACTICE_AREA
          description: Practice area the consultant belongs to
          data_type: VARCHAR
        - name: consultant_region
          expr: REGION
          description: Consultant's geographic region
          data_type: VARCHAR
      facts:
        - name: daily_rate
          expr: DAILY_RATE
          description: Consultant's daily billing rate in USD
          data_type: NUMBER
          synonyms:
            - rate
            - day rate

  relationships:
    - name: project_to_client
      left_table: projects
      right_table: clients
      relationship_columns:
        - left_column: CLIENT_ID
          right_column: CLIENT_ID
      join_type: many_to_one
      relationship_type: many_to_one
    - name: project_to_partner
      left_table: projects
      right_table: partners
      relationship_columns:
        - left_column: PARTNER_LEAD_ID
          right_column: PARTNER_ID
      join_type: many_to_one
      relationship_type: many_to_one
    - name: billing_to_project
      left_table: billing
      right_table: projects
      relationship_columns:
        - left_column: PROJECT_ID
          right_column: PROJECT_ID
      join_type: many_to_one
      relationship_type: many_to_one
    - name: milestone_to_project
      left_table: milestones
      right_table: projects
      relationship_columns:
        - left_column: PROJECT_ID
          right_column: PROJECT_ID
      join_type: many_to_one
      relationship_type: many_to_one
    - name: risk_to_project
      left_table: risks
      right_table: projects
      relationship_columns:
        - left_column: PROJECT_ID
          right_column: PROJECT_ID
      join_type: many_to_one
      relationship_type: many_to_one
    - name: allocation_to_project
      left_table: resource_allocation
      right_table: projects
      relationship_columns:
        - left_column: PROJECT_ID
          right_column: PROJECT_ID
      join_type: many_to_one
      relationship_type: many_to_one
    - name: allocation_to_consultant
      left_table: resource_allocation
      right_table: consultants
      relationship_columns:
        - left_column: CONSULTANT_ID
          right_column: CONSULTANT_ID
      join_type: many_to_one
      relationship_type: many_to_one

  metrics:
    - name: total_revenue
      description: Total revenue billed across projects
      expr: SUM(billing.revenue)
      data_type: NUMBER
      synonyms:
        - revenue
        - total billing
        - fees earned
    - name: total_cost
      description: Total cost of project delivery
      expr: SUM(billing.cost)
      data_type: NUMBER
    - name: total_profit
      description: Total profit (revenue minus cost)
      expr: SUM(billing.revenue) - SUM(billing.cost)
      data_type: NUMBER
      synonyms:
        - profit
        - net income
    - name: overall_margin
      description: Overall profit margin percentage
      expr: (SUM(billing.revenue) - SUM(billing.cost)) / NULLIF(SUM(billing.revenue), 0) * 100
      data_type: NUMBER
      synonyms:
        - margin
        - profit margin
    - name: total_partner_profit
      description: Total profit shared with partners
      expr: SUM(billing.partner_profit_share)
      data_type: NUMBER
      synonyms:
        - partner earnings
        - partner compensation
    - name: total_hours_billed
      description: Total billable hours worked
      expr: SUM(billing.hours_billed)
      data_type: NUMBER
      synonyms:
        - hours
        - billable hours
    - name: average_project_margin
      description: Average margin across projects
      expr: AVG(billing.project_margin_pct)
      data_type: NUMBER
    - name: total_budget
      description: Sum of all project budgets
      expr: SUM(projects.budget_amount)
      data_type: NUMBER
    - name: milestone_completion_rate
      description: Percentage of milestones completed on time
      expr: >
        SUM(CASE WHEN milestones.milestone_status = 'Completed' THEN 1 ELSE 0 END) /
        NULLIF(COUNT(milestones.milestone_name), 0) * 100
      data_type: NUMBER
    - name: open_risk_count
      description: Number of open (unresolved) risks
      expr: SUM(CASE WHEN risks.risk_status IN ('Open', 'Escalated') THEN 1 ELSE 0 END)
      data_type: NUMBER
    - name: average_risk_score
      description: Average composite risk score (impact * probability)
      expr: AVG(risks.impact_score * risks.probability_score)
      data_type: NUMBER

  verified_queries:
    - question: What are the total revenues and margins by practice area?
      sql: >
        SELECT p.PRACTICE_AREA, 
               SUM(b.REVENUE) AS total_revenue,
               ROUND((SUM(b.REVENUE) - SUM(b.COST)) / NULLIF(SUM(b.REVENUE), 0) * 100, 1) AS margin_pct
        FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p
        JOIN BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING b ON p.PROJECT_ID = b.PROJECT_ID
        GROUP BY p.PRACTICE_AREA
        ORDER BY total_revenue DESC
      verified_at: 2025-06-01
      verified_by: admin

    - question: Which projects are currently at risk?
      sql: >
        SELECT p.PROJECT_NAME, c.COMPANY_NAME, pa.PARTNER_NAME, p.BUDGET_AMOUNT, p.STATUS
        FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p
        JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID = c.CLIENT_ID
        JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa ON p.PARTNER_LEAD_ID = pa.PARTNER_ID
        WHERE p.STATUS = 'At Risk'
        ORDER BY p.BUDGET_AMOUNT DESC
      verified_at: 2025-06-01
      verified_by: admin

    - question: What is the partner profitability ranking?
      sql: >
        SELECT pa.PARTNER_NAME, pa.PRACTICE_AREA,
               COUNT(DISTINCT p.PROJECT_ID) AS projects_led,
               SUM(b.PARTNER_PROFIT_SHARE) AS total_profit_share,
               ROUND(AVG(b.PROJECT_MARGIN_PCT), 1) AS avg_margin
        FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PARTNERS pa
        JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p ON pa.PARTNER_ID = p.PARTNER_LEAD_ID
        JOIN BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING b ON p.PROJECT_ID = b.PROJECT_ID
        GROUP BY pa.PARTNER_NAME, pa.PRACTICE_AREA
        ORDER BY total_profit_share DESC
      verified_at: 2025-06-01
      verified_by: admin

    - question: Show me the monthly revenue trend for 2025
      sql: >
        SELECT b.BILLING_MONTH, SUM(b.REVENUE) AS monthly_revenue, SUM(b.COST) AS monthly_cost,
               ROUND((SUM(b.REVENUE) - SUM(b.COST)) / NULLIF(SUM(b.REVENUE), 0) * 100, 1) AS margin_pct
        FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING b
        WHERE YEAR(b.BILLING_MONTH) = 2025
        GROUP BY b.BILLING_MONTH
        ORDER BY b.BILLING_MONTH
      verified_at: 2025-06-01
      verified_by: admin

    - question: What are the overdue invoices?
      sql: >
        SELECT p.PROJECT_NAME, c.COMPANY_NAME, b.BILLING_MONTH, b.REVENUE, b.INVOICE_STATUS
        FROM BCG_PROJECT_MGMT.ANALYTICS.FACT_BILLING b
        JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS p ON b.PROJECT_ID = p.PROJECT_ID
        JOIN BCG_PROJECT_MGMT.ANALYTICS.DIM_CLIENTS c ON p.CLIENT_ID = c.CLIENT_ID
        WHERE b.INVOICE_STATUS = 'Overdue'
        ORDER BY b.REVENUE DESC
      verified_at: 2025-06-01
      verified_by: admin

  custom_instructions: >
    When answering questions about profitability, always include both revenue and margin.
    When asked about "at risk" projects, include risk details from the risk log.
    Partner profit share represents the partner's personal earnings from a project.
    Budget consumed percentage should compare total revenue billed against the project budget.
    For time-based questions, default to the most recent available data if no date is specified.
    All monetary values are in USD.
  $$;

SELECT 'Semantic view created successfully' AS status;
