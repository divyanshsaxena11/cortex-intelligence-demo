/*=============================================================================
  PROJECT INTELLIGENCE DEMO - Cortex Search Service
  
  Creates a Cortex Search service over project documents for 
  unstructured data retrieval (meeting notes, status updates, SOW, risk reports)
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA ANALYTICS;
USE WAREHOUSE DEMO_WH;

-- Create the Cortex Search service on project documents
CREATE OR REPLACE CORTEX SEARCH SERVICE PROJECT_DOC_SEARCH
  ON CONTENT
  ATTRIBUTES DOC_TYPE, PROJECT_ID, AUTHOR, TAGS
  WAREHOUSE = DEMO_WH
  TARGET_LAG = '1 hour'
  AS (
    SELECT 
        DOC_ID,
        PROJECT_ID,
        DOC_TYPE,
        TITLE,
        CONTENT,
        AUTHOR,
        CREATED_DATE,
        TAGS
    FROM BCG_PROJECT_MGMT.ANALYTICS.PROJECT_DOCUMENTS
  );

SELECT 'Cortex Search service created successfully' AS status;
