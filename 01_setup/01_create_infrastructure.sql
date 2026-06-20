/*=============================================================================
  PROJECT INTELLIGENCE DEMO - Infrastructure Setup
  
  This script creates the database, schemas, warehouse, stages, 
  network rules, and external access integrations required for the demo.
=============================================================================*/

USE ROLE ACCOUNTADMIN;

-- Create dedicated warehouse for the demo
CREATE WAREHOUSE IF NOT EXISTS DEMO_WH
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE;

-- Create the database
CREATE DATABASE IF NOT EXISTS BCG_PROJECT_MGMT;

USE DATABASE BCG_PROJECT_MGMT;

-- Create schemas
CREATE SCHEMA IF NOT EXISTS RAW;          -- Raw ingested data
CREATE SCHEMA IF NOT EXISTS ANALYTICS;    -- Transformed analytics tables
CREATE SCHEMA IF NOT EXISTS TOOLS;        -- Custom tool stored procedures & UDFs
CREATE SCHEMA IF NOT EXISTS SEMANTIC;     -- Semantic views
CREATE SCHEMA IF NOT EXISTS STAGES;       -- Internal stages for file artifacts

-- Create an internal stage for generated reports (PPT, PDF, etc.)
CREATE STAGE IF NOT EXISTS STAGES.REPORT_OUTPUT
  ENCRYPTION = (TYPE = 'SNOWFLAKE_SSE');

-- Network rule for external email/Slack APIs
CREATE OR REPLACE NETWORK RULE TOOLS.SLACK_WEBHOOK_RULE
  MODE = EGRESS
  TYPE = HOST_PORT
  VALUE_LIST = ('hooks.slack.com:443');

CREATE OR REPLACE NETWORK RULE TOOLS.SMTP_RULE
  MODE = EGRESS
  TYPE = HOST_PORT
  VALUE_LIST = ('smtp.gmail.com:587', 'smtp.office365.com:587');

-- External access integration for Slack
CREATE OR REPLACE EXTERNAL ACCESS INTEGRATION SLACK_ACCESS_INTEGRATION
  ALLOWED_NETWORK_RULES = (BCG_PROJECT_MGMT.TOOLS.SLACK_WEBHOOK_RULE)
  ENABLED = TRUE;

-- External access integration for Email (SMTP)
CREATE OR REPLACE EXTERNAL ACCESS INTEGRATION EMAIL_ACCESS_INTEGRATION
  ALLOWED_NETWORK_RULES = (BCG_PROJECT_MGMT.TOOLS.SMTP_RULE)
  ENABLED = TRUE;

-- Grant necessary roles for Cortex features
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE ACCOUNTADMIN;

-- Verify setup
SELECT 'Infrastructure setup complete' AS status;
