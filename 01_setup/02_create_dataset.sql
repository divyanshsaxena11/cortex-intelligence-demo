/*=============================================================================
  PROJECT INTELLIGENCE DEMO - Project Management Dataset
  
  Realistic consulting firm data:
  - 15 clients across industries
  - 20 managing partners
  - 100 consultants across levels
  - 50 projects spanning 2 years
  - Monthly billing, milestones, risks, resource allocations
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE BCG_PROJECT_MGMT;
USE SCHEMA ANALYTICS;
USE WAREHOUSE DEMO_WH;

----------------------------------------------------------------------
-- DIMENSION: CLIENTS
----------------------------------------------------------------------
CREATE OR REPLACE TABLE DIM_CLIENTS (
    CLIENT_ID VARCHAR(10) PRIMARY KEY,
    COMPANY_NAME VARCHAR(100),
    INDUSTRY VARCHAR(50),
    TIER VARCHAR(20),         -- Platinum, Gold, Silver
    ACCOUNT_MANAGER VARCHAR(80),
    REGION VARCHAR(30),
    ANNUAL_REVENUE_M FLOAT,   -- Client's annual revenue in millions
    EMPLOYEES INT,
    RELATIONSHIP_START DATE
);

INSERT INTO DIM_CLIENTS VALUES
('C001', 'Acme Global Corp', 'Technology', 'Platinum', 'James Morrison', 'North America', 45000, 125000, '2019-03-15'),
('C002', 'Meridian Healthcare', 'Healthcare', 'Platinum', 'Sarah Chen', 'North America', 32000, 89000, '2020-01-10'),
('C003', 'Atlas Financial Group', 'Financial Services', 'Gold', 'Robert Kim', 'EMEA', 28000, 67000, '2021-06-01'),
('C004', 'Pinnacle Energy', 'Energy & Utilities', 'Platinum', 'Maria Rodriguez', 'North America', 51000, 145000, '2018-09-20'),
('C005', 'Vanguard Retail', 'Consumer & Retail', 'Gold', 'David Park', 'Asia Pacific', 18000, 42000, '2022-02-14'),
('C006', 'Nexus Telecom', 'Telecommunications', 'Gold', 'Lisa Thompson', 'EMEA', 22000, 55000, '2021-11-03'),
('C007', 'Horizon Aerospace', 'Industrial Goods', 'Silver', 'Michael Chang', 'North America', 15000, 38000, '2023-01-20'),
('C008', 'Sterling Pharma', 'Healthcare', 'Platinum', 'Sarah Chen', 'EMEA', 41000, 95000, '2019-07-15'),
('C009', 'Pacific Logistics', 'Transportation', 'Silver', 'Andrew Walsh', 'Asia Pacific', 9500, 28000, '2023-04-01'),
('C010', 'Quantum Insurance', 'Financial Services', 'Gold', 'Robert Kim', 'North America', 19000, 48000, '2022-08-10'),
('C011', 'EverGreen Foods', 'Consumer & Retail', 'Silver', 'David Park', 'North America', 12000, 35000, '2023-06-15'),
('C012', 'TerraForm Mining', 'Mining & Resources', 'Gold', 'Andrew Walsh', 'Asia Pacific', 25000, 62000, '2020-11-20'),
('C013', 'CyberShield Security', 'Technology', 'Silver', 'James Morrison', 'North America', 8500, 15000, '2024-01-10'),
('C014', 'Nordic Shipping', 'Transportation', 'Gold', 'Lisa Thompson', 'EMEA', 16000, 40000, '2021-09-05'),
('C015', 'SunBridge Solar', 'Energy & Utilities', 'Silver', 'Maria Rodriguez', 'North America', 6500, 12000, '2024-03-01');

----------------------------------------------------------------------
-- DIMENSION: PARTNERS
----------------------------------------------------------------------
CREATE OR REPLACE TABLE DIM_PARTNERS (
    PARTNER_ID VARCHAR(10) PRIMARY KEY,
    PARTNER_NAME VARCHAR(80),
    PRACTICE_AREA VARCHAR(50),
    REGION VARCHAR(30),
    TITLE VARCHAR(50),
    UTILIZATION_TARGET FLOAT,  -- Target billable %
    EMAIL VARCHAR(100),
    YEARS_AT_FIRM INT,
    SPECIALIZATION VARCHAR(100)
);

INSERT INTO DIM_PARTNERS VALUES
('P001', 'Alexandra Winters', 'Strategy', 'North America', 'Senior Partner', 0.65, 'a.winters@consultiqdemo.com', 18, 'Corporate Strategy & M&A'),
('P002', 'Rajesh Patel', 'Digital & Technology', 'North America', 'Managing Partner', 0.60, 'r.patel@consultiqdemo.com', 15, 'Digital Transformation'),
('P003', 'Catherine Liu', 'Operations', 'Asia Pacific', 'Senior Partner', 0.65, 'c.liu@consultiqdemo.com', 14, 'Supply Chain Optimization'),
('P004', 'Marcus Thompson', 'Financial Services', 'EMEA', 'Partner', 0.70, 'm.thompson@consultiqdemo.com', 12, 'Banking & Capital Markets'),
('P005', 'Sarah Chen', 'Healthcare', 'North America', 'Senior Partner', 0.60, 's.chen@consultiqdemo.com', 16, 'Pharma & MedTech'),
('P006', 'David Okafor', 'Energy', 'EMEA', 'Partner', 0.70, 'd.okafor@consultiqdemo.com', 10, 'Energy Transition'),
('P007', 'Jennifer Walsh', 'People & Organization', 'North America', 'Partner', 0.70, 'j.walsh@consultiqdemo.com', 11, 'Talent Strategy'),
('P008', 'Hiroshi Tanaka', 'Digital & Technology', 'Asia Pacific', 'Managing Partner', 0.60, 'h.tanaka@consultiqdemo.com', 17, 'AI & Advanced Analytics'),
('P009', 'Elena Volkov', 'Strategy', 'EMEA', 'Partner', 0.70, 'e.volkov@consultiqdemo.com', 9, 'Growth Strategy'),
('P010', 'Michael Barrett', 'Operations', 'North America', 'Senior Partner', 0.65, 'm.barrett@consultiqdemo.com', 20, 'Manufacturing Excellence'),
('P011', 'Priya Sharma', 'Consumer & Retail', 'Asia Pacific', 'Partner', 0.70, 'p.sharma@consultiqdemo.com', 8, 'Retail Transformation'),
('P012', 'Thomas Weber', 'Financial Services', 'EMEA', 'Senior Partner', 0.65, 't.weber@consultiqdemo.com', 19, 'Insurance & Wealth Management'),
('P013', 'Amanda Foster', 'Healthcare', 'North America', 'Partner', 0.70, 'a.foster@consultiqdemo.com', 7, 'Health Systems'),
('P014', 'Carlos Mendez', 'Energy', 'North America', 'Partner', 0.70, 'c.mendez@consultiqdemo.com', 9, 'Oil & Gas Strategy'),
('P015', 'Sophie Martin', 'Digital & Technology', 'EMEA', 'Partner', 0.70, 's.martin@consultiqdemo.com', 6, 'Cloud & Platform Strategy'),
('P016', 'James Nakamura', 'Strategy', 'Asia Pacific', 'Managing Partner', 0.60, 'j.nakamura@consultiqdemo.com', 22, 'Corporate Development'),
('P017', 'Rebecca Stone', 'Operations', 'North America', 'Partner', 0.70, 'r.stone@consultiqdemo.com', 8, 'Procurement & Sourcing'),
('P018', 'Ahmed Hassan', 'Financial Services', 'EMEA', 'Partner', 0.70, 'a.hassan@consultiqdemo.com', 10, 'Payments & Fintech'),
('P019', 'Laura Bennett', 'Consumer & Retail', 'North America', 'Senior Partner', 0.65, 'l.bennett@consultiqdemo.com', 15, 'Luxury & Fashion'),
('P020', 'Kevin Zhang', 'Digital & Technology', 'North America', 'Partner', 0.70, 'k.zhang@consultiqdemo.com', 7, 'Cybersecurity Strategy');

----------------------------------------------------------------------
-- DIMENSION: CONSULTANTS
----------------------------------------------------------------------
CREATE OR REPLACE TABLE DIM_CONSULTANTS (
    CONSULTANT_ID VARCHAR(10) PRIMARY KEY,
    CONSULTANT_NAME VARCHAR(80),
    LEVEL VARCHAR(30),       -- Analyst, Associate, Consultant, Project Leader, Principal
    PRACTICE_AREA VARCHAR(50),
    DAILY_RATE FLOAT,
    REGION VARCHAR(30),
    HIRE_DATE DATE,
    MBA_SCHOOL VARCHAR(80),
    AVAILABILITY_PCT FLOAT
);

INSERT INTO DIM_CONSULTANTS VALUES
('CON001', 'Alex Rivera', 'Principal', 'Strategy', 8500, 'North America', '2018-09-01', 'Harvard Business School', 0.15),
('CON002', 'Sophia Wang', 'Project Leader', 'Digital & Technology', 7200, 'North America', '2019-06-15', 'Stanford GSB', 0.25),
('CON003', 'Daniel Kim', 'Project Leader', 'Operations', 7000, 'Asia Pacific', '2020-01-10', 'INSEAD', 0.30),
('CON004', 'Emma Johnson', 'Consultant', 'Healthcare', 5500, 'North America', '2021-03-20', 'Wharton', 0.40),
('CON005', 'Lucas Brown', 'Consultant', 'Financial Services', 5500, 'EMEA', '2021-07-01', 'London Business School', 0.35),
('CON006', 'Mia Chen', 'Associate', 'Digital & Technology', 4200, 'North America', '2022-09-01', 'MIT Sloan', 0.50),
('CON007', 'Noah Taylor', 'Associate', 'Energy', 4000, 'EMEA', '2022-09-01', 'Cambridge Judge', 0.45),
('CON008', 'Isabella Martinez', 'Analyst', 'Strategy', 3000, 'North America', '2023-06-15', NULL, 0.60),
('CON009', 'Ethan Wilson', 'Analyst', 'Consumer & Retail', 2800, 'North America', '2023-06-15', NULL, 0.55),
('CON010', 'Olivia Davis', 'Principal', 'Healthcare', 8200, 'North America', '2017-04-01', 'Columbia Business School', 0.20),
('CON011', 'James Lee', 'Project Leader', 'Financial Services', 7100, 'Asia Pacific', '2019-11-01', 'Chicago Booth', 0.25),
('CON012', 'Ava Thompson', 'Consultant', 'Strategy', 5800, 'EMEA', '2020-09-15', 'HEC Paris', 0.40),
('CON013', 'William Garcia', 'Consultant', 'Operations', 5400, 'North America', '2021-06-01', 'Kellogg', 0.35),
('CON014', 'Charlotte Robinson', 'Associate', 'Healthcare', 4100, 'North America', '2022-06-15', 'Duke Fuqua', 0.50),
('CON015', 'Benjamin Clark', 'Associate', 'Energy', 4000, 'North America', '2022-09-01', 'Yale SOM', 0.45),
('CON016', 'Amelia Wright', 'Analyst', 'Digital & Technology', 3200, 'North America', '2024-01-15', NULL, 0.65),
('CON017', 'Henry Mitchell', 'Analyst', 'Operations', 2900, 'EMEA', '2024-01-15', NULL, 0.60),
('CON018', 'Harper Anderson', 'Project Leader', 'Consumer & Retail', 6800, 'North America', '2020-03-01', 'Tuck', 0.30),
('CON019', 'Jack Thomas', 'Consultant', 'Digital & Technology', 5600, 'EMEA', '2021-01-10', 'Oxford Said', 0.40),
('CON020', 'Evelyn Scott', 'Principal', 'Operations', 8000, 'North America', '2016-09-01', 'Harvard Business School', 0.15),
('CON021', 'Sebastian Hall', 'Project Leader', 'Strategy', 7300, 'North America', '2019-03-15', 'Stanford GSB', 0.20),
('CON022', 'Grace Young', 'Consultant', 'Financial Services', 5500, 'North America', '2021-09-01', 'Wharton', 0.35),
('CON023', 'Alexander King', 'Associate', 'Strategy', 4300, 'EMEA', '2023-01-10', 'London Business School', 0.50),
('CON024', 'Chloe Adams', 'Associate', 'Consumer & Retail', 4000, 'Asia Pacific', '2023-03-01', 'Melbourne Business School', 0.55),
('CON025', 'Matthew Nelson', 'Analyst', 'Financial Services', 3100, 'North America', '2024-06-15', NULL, 0.70),
('CON026', 'Zoe Carter', 'Principal', 'Digital & Technology', 8800, 'North America', '2015-11-01', 'MIT Sloan', 0.10),
('CON027', 'Ryan Phillips', 'Project Leader', 'Energy', 6900, 'EMEA', '2020-06-01', 'IE Business School', 0.25),
('CON028', 'Lily Evans', 'Consultant', 'People & Organization', 5200, 'North America', '2022-01-15', 'Ross', 0.45),
('CON029', 'Owen Turner', 'Associate', 'Operations', 4100, 'North America', '2023-06-15', 'Darden', 0.50),
('CON030', 'Aria Morgan', 'Analyst', 'Healthcare', 2900, 'EMEA', '2024-06-15', NULL, 0.65),
('CON031', 'Nathan Brooks', 'Consultant', 'Strategy', 5700, 'North America', '2020-11-01', 'Haas', 0.40),
('CON032', 'Scarlett Reed', 'Project Leader', 'Healthcare', 7100, 'North America', '2019-08-15', 'Harvard Business School', 0.20),
('CON033', 'Isaac Cooper', 'Associate', 'Digital & Technology', 4200, 'Asia Pacific', '2023-01-10', 'NUS Business School', 0.45),
('CON034', 'Victoria Bailey', 'Consultant', 'Energy', 5300, 'North America', '2021-11-01', 'Fuqua', 0.40),
('CON035', 'Leo Murphy', 'Analyst', 'Consumer & Retail', 2800, 'North America', '2024-01-15', NULL, 0.70),
('CON036', 'Penelope Rivera', 'Principal', 'Financial Services', 8400, 'EMEA', '2016-03-01', 'London Business School', 0.15),
('CON037', 'Caleb Howard', 'Project Leader', 'Operations', 7000, 'North America', '2020-01-15', 'Kellogg', 0.25),
('CON038', 'Hannah Ward', 'Consultant', 'Digital & Technology', 5500, 'North America', '2022-03-01', 'Tepper', 0.35),
('CON039', 'Luke Sanders', 'Associate', 'Healthcare', 4000, 'North America', '2023-09-01', 'Georgetown McDonough', 0.55),
('CON040', 'Nora Price', 'Analyst', 'Strategy', 3000, 'EMEA', '2024-06-15', NULL, 0.60),
('CON041', 'Aaron Foster', 'Consultant', 'Consumer & Retail', 5400, 'North America', '2021-06-15', 'Anderson', 0.40),
('CON042', 'Stella Coleman', 'Project Leader', 'Digital & Technology', 7200, 'EMEA', '2019-04-01', 'INSEAD', 0.20),
('CON043', 'Gabriel Ross', 'Associate', 'Financial Services', 4100, 'North America', '2023-03-01', 'Stern', 0.50),
('CON044', 'Layla Peterson', 'Consultant', 'Strategy', 5600, 'Asia Pacific', '2021-01-15', 'AGSM', 0.35),
('CON045', 'Julian Cox', 'Analyst', 'Operations', 2900, 'North America', '2024-06-15', NULL, 0.65),
('CON046', 'Hazel Diaz', 'Principal', 'Consumer & Retail', 8100, 'North America', '2017-06-01', 'Wharton', 0.20),
('CON047', 'Eli Russell', 'Project Leader', 'Strategy', 7100, 'EMEA', '2020-09-01', 'Cambridge Judge', 0.30),
('CON048', 'Aurora Griffin', 'Consultant', 'Healthcare', 5400, 'North America', '2022-06-01', 'Mayo Clinic MBA', 0.40),
('CON049', 'Max Hayes', 'Associate', 'Energy', 4000, 'North America', '2023-09-01', 'McCombs', 0.50),
('CON050', 'Ivy Barnes', 'Analyst', 'Digital & Technology', 3100, 'Asia Pacific', '2024-01-15', NULL, 0.60);

----------------------------------------------------------------------
-- DIMENSION: PROJECTS
----------------------------------------------------------------------
CREATE OR REPLACE TABLE DIM_PROJECTS (
    PROJECT_ID VARCHAR(10) PRIMARY KEY,
    PROJECT_NAME VARCHAR(150),
    CLIENT_ID VARCHAR(10) REFERENCES DIM_CLIENTS(CLIENT_ID),
    ENGAGEMENT_TYPE VARCHAR(50),   -- Strategy, Digital Transformation, Operations, M&A, People & Organization
    STATUS VARCHAR(20),            -- Active, Completed, At Risk, On Hold
    START_DATE DATE,
    END_DATE DATE,
    BUDGET_AMOUNT FLOAT,           -- Total budget in USD
    PARTNER_LEAD_ID VARCHAR(10) REFERENCES DIM_PARTNERS(PARTNER_ID),
    PRACTICE_AREA VARCHAR(50),
    TEAM_SIZE INT,
    SOW_SIGNED BOOLEAN,
    PRIORITY VARCHAR(10)           -- High, Medium, Low
);

INSERT INTO DIM_PROJECTS VALUES
('PRJ001', 'Digital Transformation Roadmap', 'C001', 'Digital Transformation', 'Active', '2024-07-01', '2025-06-30', 4500000, 'P002', 'Digital & Technology', 12, TRUE, 'High'),
('PRJ002', 'Post-Merger Integration - Atlas Acquisition', 'C003', 'M&A', 'Active', '2024-09-01', '2025-03-31', 3200000, 'P004', 'Financial Services', 8, TRUE, 'High'),
('PRJ003', 'Supply Chain Resilience Program', 'C004', 'Operations', 'Active', '2024-06-01', '2025-05-31', 5800000, 'P010', 'Operations', 15, TRUE, 'High'),
('PRJ004', 'Clinical Trial Optimization', 'C008', 'Strategy', 'Completed', '2023-10-01', '2024-09-30', 2800000, 'P005', 'Healthcare', 7, TRUE, 'High'),
('PRJ005', 'Asia Market Entry Strategy', 'C005', 'Strategy', 'Active', '2024-11-01', '2025-08-31', 1900000, 'P003', 'Strategy', 5, TRUE, 'Medium'),
('PRJ006', 'Energy Transition Blueprint', 'C004', 'Strategy', 'At Risk', '2024-04-01', '2025-03-31', 3400000, 'P006', 'Energy', 9, TRUE, 'High'),
('PRJ007', 'Omnichannel Retail Platform', 'C005', 'Digital Transformation', 'Active', '2024-08-01', '2025-07-31', 2600000, 'P011', 'Consumer & Retail', 8, TRUE, 'Medium'),
('PRJ008', '5G Network Monetization', 'C006', 'Strategy', 'Active', '2025-01-01', '2025-12-31', 2100000, 'P015', 'Digital & Technology', 6, TRUE, 'Medium'),
('PRJ009', 'Aerospace Manufacturing 4.0', 'C007', 'Operations', 'On Hold', '2024-05-01', '2025-04-30', 1800000, 'P017', 'Operations', 5, FALSE, 'Low'),
('PRJ010', 'Wealth Management AI Platform', 'C010', 'Digital Transformation', 'Active', '2024-10-01', '2025-09-30', 3700000, 'P018', 'Financial Services', 10, TRUE, 'High'),
('PRJ011', 'Pharma Go-to-Market Strategy', 'C008', 'Strategy', 'Active', '2025-02-01', '2025-11-30', 2200000, 'P005', 'Healthcare', 6, TRUE, 'Medium'),
('PRJ012', 'Logistics Network Optimization', 'C009', 'Operations', 'Active', '2025-01-15', '2025-10-31', 1500000, 'P003', 'Operations', 4, TRUE, 'Medium'),
('PRJ013', 'Zero Trust Security Transformation', 'C013', 'Digital Transformation', 'Active', '2025-03-01', '2025-12-31', 1200000, 'P020', 'Digital & Technology', 4, TRUE, 'Medium'),
('PRJ014', 'Sustainable Shipping Strategy', 'C014', 'Strategy', 'Completed', '2024-01-01', '2024-12-31', 2400000, 'P009', 'Strategy', 7, TRUE, 'High'),
('PRJ015', 'Renewable Energy Portfolio', 'C015', 'Strategy', 'Active', '2025-04-01', '2026-03-31', 950000, 'P014', 'Energy', 3, TRUE, 'Low'),
('PRJ016', 'Food & Bev DTC Strategy', 'C011', 'Strategy', 'Completed', '2024-03-01', '2024-12-31', 1400000, 'P019', 'Consumer & Retail', 5, TRUE, 'Medium'),
('PRJ017', 'Mining Digital Twin', 'C012', 'Digital Transformation', 'At Risk', '2024-08-01', '2025-07-31', 4200000, 'P008', 'Digital & Technology', 11, TRUE, 'High'),
('PRJ018', 'Insurance Claims AI', 'C010', 'Digital Transformation', 'Active', '2025-01-01', '2025-12-31', 2900000, 'P012', 'Financial Services', 8, TRUE, 'High'),
('PRJ019', 'Talent Transformation Program', 'C001', 'People & Organization', 'Active', '2025-02-01', '2025-08-31', 1600000, 'P007', 'People & Organization', 5, TRUE, 'Medium'),
('PRJ020', 'Cloud Migration Strategy', 'C002', 'Digital Transformation', 'Completed', '2024-01-01', '2024-10-31', 3100000, 'P002', 'Digital & Technology', 9, TRUE, 'High'),
('PRJ021', 'Patient Experience Redesign', 'C002', 'Operations', 'Active', '2025-03-01', '2025-12-31', 2500000, 'P013', 'Healthcare', 7, TRUE, 'High'),
('PRJ022', 'Capital Markets Risk Model', 'C003', 'Digital Transformation', 'Active', '2025-04-01', '2026-01-31', 2800000, 'P004', 'Financial Services', 7, TRUE, 'Medium'),
('PRJ023', 'EV Charging Network Strategy', 'C004', 'Strategy', 'Active', '2025-05-01', '2026-02-28', 1800000, 'P014', 'Energy', 5, TRUE, 'Medium'),
('PRJ024', 'Luxury Brand Digital Experience', 'C005', 'Digital Transformation', 'Active', '2025-03-15', '2026-01-31', 2100000, 'P011', 'Consumer & Retail', 6, TRUE, 'Medium'),
('PRJ025', 'Telecom Cost Transformation', 'C006', 'Operations', 'At Risk', '2024-10-01', '2025-09-30', 3000000, 'P010', 'Operations', 8, TRUE, 'High'),
('PRJ026', 'Aerospace Supply Chain Audit', 'C007', 'Operations', 'Completed', '2024-02-01', '2024-08-31', 900000, 'P017', 'Operations', 3, TRUE, 'Low'),
('PRJ027', 'Precision Medicine Platform', 'C008', 'Digital Transformation', 'Active', '2025-05-01', '2026-04-30', 4100000, 'P013', 'Healthcare', 10, TRUE, 'High'),
('PRJ028', 'Fleet Electrification Roadmap', 'C009', 'Strategy', 'Active', '2025-06-01', '2026-02-28', 1100000, 'P006', 'Energy', 3, TRUE, 'Low'),
('PRJ029', 'Fintech Partnership Strategy', 'C010', 'Strategy', 'Active', '2025-04-15', '2025-12-31', 1700000, 'P018', 'Financial Services', 5, TRUE, 'Medium'),
('PRJ030', 'Sustainable Packaging Initiative', 'C011', 'Operations', 'Active', '2025-05-01', '2025-12-31', 800000, 'P019', 'Consumer & Retail', 3, TRUE, 'Low'),
('PRJ031', 'Data Center Expansion', 'C001', 'Strategy', 'Active', '2025-01-15', '2025-09-30', 2300000, 'P001', 'Strategy', 6, TRUE, 'High'),
('PRJ032', 'Healthcare AI Governance', 'C002', 'Strategy', 'Active', '2025-04-01', '2025-10-31', 1400000, 'P005', 'Healthcare', 4, TRUE, 'Medium'),
('PRJ033', 'Global Payments Platform', 'C003', 'Digital Transformation', 'Active', '2025-02-01', '2026-01-31', 5200000, 'P018', 'Financial Services', 13, TRUE, 'High'),
('PRJ034', 'Grid Modernization Program', 'C004', 'Digital Transformation', 'Active', '2025-06-01', '2026-05-31', 6100000, 'P006', 'Energy', 14, TRUE, 'High'),
('PRJ035', 'E-commerce Marketplace Launch', 'C005', 'Digital Transformation', 'Active', '2025-02-15', '2025-11-30', 1900000, 'P008', 'Digital & Technology', 6, TRUE, 'Medium'),
('PRJ036', 'Telco Network Sharing Model', 'C006', 'Strategy', 'Completed', '2024-04-01', '2025-01-31', 1800000, 'P009', 'Strategy', 5, TRUE, 'Medium'),
('PRJ037', 'Autonomous Systems Feasibility', 'C007', 'Strategy', 'Active', '2025-06-01', '2026-03-31', 1300000, 'P016', 'Strategy', 4, TRUE, 'Medium'),
('PRJ038', 'Drug Pipeline Valuation', 'C008', 'M&A', 'Completed', '2024-06-01', '2024-11-30', 1600000, 'P001', 'Strategy', 4, TRUE, 'High'),
('PRJ039', 'Last-Mile Delivery Innovation', 'C009', 'Operations', 'Active', '2025-05-15', '2026-02-28', 1200000, 'P003', 'Operations', 4, TRUE, 'Low'),
('PRJ040', 'InsurTech M&A Screening', 'C010', 'M&A', 'Active', '2025-06-01', '2025-12-31', 1500000, 'P012', 'Financial Services', 4, TRUE, 'Medium'),
('PRJ041', 'Grocery Tech Enablement', 'C011', 'Digital Transformation', 'Active', '2025-04-01', '2026-01-31', 1700000, 'P011', 'Consumer & Retail', 5, TRUE, 'Medium'),
('PRJ042', 'Autonomous Mining Operations', 'C012', 'Digital Transformation', 'Active', '2025-03-01', '2026-02-28', 3500000, 'P008', 'Digital & Technology', 9, TRUE, 'High'),
('PRJ043', 'SOC Modernization', 'C013', 'Operations', 'Active', '2025-05-01', '2025-12-31', 900000, 'P020', 'Digital & Technology', 3, TRUE, 'Low'),
('PRJ044', 'Port Automation Strategy', 'C014', 'Digital Transformation', 'Active', '2025-04-01', '2026-03-31', 2700000, 'P015', 'Digital & Technology', 7, TRUE, 'High'),
('PRJ045', 'Solar Farm Portfolio Optimization', 'C015', 'Operations', 'Active', '2025-06-01', '2026-03-31', 750000, 'P014', 'Energy', 2, TRUE, 'Low'),
('PRJ046', 'Customer Analytics Platform', 'C001', 'Digital Transformation', 'At Risk', '2024-09-01', '2025-08-31', 3800000, 'P020', 'Digital & Technology', 10, TRUE, 'High'),
('PRJ047', 'Revenue Cycle Management', 'C002', 'Operations', 'Active', '2025-05-01', '2025-12-31', 2000000, 'P010', 'Operations', 6, TRUE, 'Medium'),
('PRJ048', 'RegTech Compliance Platform', 'C003', 'Digital Transformation', 'Active', '2025-05-15', '2026-04-30', 2400000, 'P004', 'Financial Services', 6, TRUE, 'Medium'),
('PRJ049', 'Hydrogen Strategy Assessment', 'C004', 'Strategy', 'Active', '2025-06-01', '2025-12-31', 1100000, 'P006', 'Energy', 3, TRUE, 'Low'),
('PRJ050', 'Retail Media Network', 'C005', 'Digital Transformation', 'Active', '2025-06-01', '2026-05-31', 2200000, 'P019', 'Consumer & Retail', 6, TRUE, 'Medium');

----------------------------------------------------------------------
-- FACT: BILLING (Monthly billing records)
----------------------------------------------------------------------
CREATE OR REPLACE TABLE FACT_BILLING (
    BILLING_ID VARCHAR(15) PRIMARY KEY,
    PROJECT_ID VARCHAR(10) REFERENCES DIM_PROJECTS(PROJECT_ID),
    BILLING_MONTH DATE,
    HOURS_BILLED FLOAT,
    REVENUE FLOAT,
    COST FLOAT,
    PARTNER_PROFIT_SHARE FLOAT,
    PROJECT_MARGIN_PCT FLOAT,
    INVOICE_STATUS VARCHAR(20)    -- Paid, Pending, Overdue
);

-- Generate billing data for all active/completed projects
INSERT INTO FACT_BILLING
WITH RECURSIVE months AS (
    SELECT '2024-01-01'::DATE AS billing_month
    UNION ALL
    SELECT DATEADD(MONTH, 1, billing_month)
    FROM months
    WHERE billing_month < '2025-06-01'
),
project_months AS (
    SELECT 
        p.PROJECT_ID,
        m.billing_month,
        p.BUDGET_AMOUNT,
        p.START_DATE,
        p.END_DATE,
        p.TEAM_SIZE,
        DATEDIFF(MONTH, p.START_DATE, p.END_DATE) + 1 AS project_duration_months
    FROM DIM_PROJECTS p
    CROSS JOIN months m
    WHERE m.billing_month >= DATE_TRUNC('MONTH', p.START_DATE)
      AND m.billing_month <= LEAST(DATE_TRUNC('MONTH', p.END_DATE), '2025-06-01'::DATE)
      AND p.STATUS IN ('Active', 'Completed', 'At Risk')
)
SELECT
    'BIL' || LPAD(ROW_NUMBER() OVER (ORDER BY PROJECT_ID, billing_month)::VARCHAR, 6, '0') AS BILLING_ID,
    PROJECT_ID,
    billing_month AS BILLING_MONTH,
    ROUND(TEAM_SIZE * 160 * (0.7 + RANDOM() * 0.25), 0) AS HOURS_BILLED,
    ROUND((BUDGET_AMOUNT / project_duration_months) * (0.85 + RANDOM() * 0.30), 2) AS REVENUE,
    ROUND((BUDGET_AMOUNT / project_duration_months) * (0.50 + RANDOM() * 0.20), 2) AS COST,
    ROUND((BUDGET_AMOUNT / project_duration_months) * (0.08 + RANDOM() * 0.07), 2) AS PARTNER_PROFIT_SHARE,
    ROUND((0.25 + RANDOM() * 0.20) * 100, 1) AS PROJECT_MARGIN_PCT,
    CASE 
        WHEN billing_month < DATEADD(MONTH, -2, CURRENT_DATE()) THEN 'Paid'
        WHEN billing_month < DATEADD(MONTH, -1, CURRENT_DATE()) THEN 
            CASE WHEN RANDOM() > 0.8 THEN 'Overdue' ELSE 'Paid' END
        ELSE 'Pending'
    END AS INVOICE_STATUS
FROM project_months;

----------------------------------------------------------------------
-- FACT: PROJECT MILESTONES
----------------------------------------------------------------------
CREATE OR REPLACE TABLE FACT_PROJECT_MILESTONES (
    MILESTONE_ID VARCHAR(15) PRIMARY KEY,
    PROJECT_ID VARCHAR(10) REFERENCES DIM_PROJECTS(PROJECT_ID),
    MILESTONE_NAME VARCHAR(150),
    PLANNED_DATE DATE,
    ACTUAL_DATE DATE,
    STATUS VARCHAR(20),          -- Completed, In Progress, Delayed, Upcoming
    COMPLETION_PCT FLOAT,
    DELIVERABLE_TYPE VARCHAR(50) -- Report, Workshop, Model, Presentation, Assessment
);

INSERT INTO FACT_PROJECT_MILESTONES VALUES
-- PRJ001: Digital Transformation Roadmap
('MS001', 'PRJ001', 'Current State Assessment', '2024-08-15', '2024-08-20', 'Completed', 100, 'Assessment'),
('MS002', 'PRJ001', 'Technology Landscape Analysis', '2024-09-30', '2024-10-05', 'Completed', 100, 'Report'),
('MS003', 'PRJ001', 'Digital Maturity Scoring', '2024-11-15', '2024-11-15', 'Completed', 100, 'Model'),
('MS004', 'PRJ001', 'Transformation Roadmap v1', '2025-01-31', '2025-02-10', 'Completed', 100, 'Presentation'),
('MS005', 'PRJ001', 'Business Case Development', '2025-03-31', '2025-04-15', 'Completed', 100, 'Report'),
('MS006', 'PRJ001', 'Implementation Planning', '2025-05-31', NULL, 'In Progress', 65, 'Report'),
('MS007', 'PRJ001', 'Final Executive Presentation', '2025-06-30', NULL, 'Upcoming', 0, 'Presentation'),
-- PRJ002: Post-Merger Integration
('MS008', 'PRJ002', 'Day 1 Readiness Assessment', '2024-09-30', '2024-09-28', 'Completed', 100, 'Assessment'),
('MS009', 'PRJ002', 'Synergy Identification Workshop', '2024-10-31', '2024-11-05', 'Completed', 100, 'Workshop'),
('MS010', 'PRJ002', 'Integration Master Plan', '2024-12-15', '2024-12-20', 'Completed', 100, 'Report'),
('MS011', 'PRJ002', 'Org Design Recommendation', '2025-01-31', '2025-02-15', 'Completed', 100, 'Presentation'),
('MS012', 'PRJ002', 'Synergy Tracking Dashboard', '2025-02-28', NULL, 'In Progress', 80, 'Model'),
('MS013', 'PRJ002', 'Integration Completion Report', '2025-03-31', NULL, 'Upcoming', 20, 'Report'),
-- PRJ003: Supply Chain Resilience
('MS014', 'PRJ003', 'Supply Chain Risk Mapping', '2024-07-31', '2024-07-25', 'Completed', 100, 'Assessment'),
('MS015', 'PRJ003', 'Supplier Tier Analysis', '2024-09-30', '2024-09-30', 'Completed', 100, 'Report'),
('MS016', 'PRJ003', 'Resilience Simulation Model', '2024-12-31', '2025-01-15', 'Completed', 100, 'Model'),
('MS017', 'PRJ003', 'Dual-Source Strategy', '2025-02-28', '2025-03-10', 'Completed', 100, 'Report'),
('MS018', 'PRJ003', 'Pilot Implementation', '2025-04-30', NULL, 'In Progress', 55, 'Assessment'),
('MS019', 'PRJ003', 'Full Rollout Plan', '2025-05-31', NULL, 'Upcoming', 10, 'Report'),
-- PRJ006: Energy Transition (At Risk)
('MS020', 'PRJ006', 'Carbon Footprint Baseline', '2024-05-31', '2024-06-15', 'Completed', 100, 'Assessment'),
('MS021', 'PRJ006', 'Transition Scenario Modeling', '2024-08-31', '2024-09-20', 'Completed', 100, 'Model'),
('MS022', 'PRJ006', 'Investment Prioritization', '2024-11-30', '2025-01-10', 'Completed', 100, 'Report'),
('MS023', 'PRJ006', 'Regulatory Impact Assessment', '2025-01-31', '2025-03-01', 'Completed', 100, 'Report'),
('MS024', 'PRJ006', 'Stakeholder Alignment Workshop', '2025-03-15', NULL, 'Delayed', 40, 'Workshop'),
('MS025', 'PRJ006', 'Final Transition Roadmap', '2025-03-31', NULL, 'Delayed', 15, 'Presentation'),
-- PRJ017: Mining Digital Twin (At Risk)
('MS026', 'PRJ017', 'Data Architecture Design', '2024-09-30', '2024-10-10', 'Completed', 100, 'Report'),
('MS027', 'PRJ017', 'IoT Sensor Integration Plan', '2024-11-30', '2024-12-15', 'Completed', 100, 'Assessment'),
('MS028', 'PRJ017', 'Digital Twin Prototype', '2025-02-28', '2025-04-01', 'Completed', 100, 'Model'),
('MS029', 'PRJ017', 'Production Validation', '2025-05-31', NULL, 'Delayed', 30, 'Assessment'),
('MS030', 'PRJ017', 'Full-Scale Deployment Plan', '2025-07-31', NULL, 'Upcoming', 0, 'Report'),
-- PRJ010: Wealth Management AI
('MS031', 'PRJ010', 'AI Use Case Identification', '2024-11-15', '2024-11-10', 'Completed', 100, 'Workshop'),
('MS032', 'PRJ010', 'Data Readiness Assessment', '2024-12-31', '2025-01-05', 'Completed', 100, 'Assessment'),
('MS033', 'PRJ010', 'Model Development Sprint 1', '2025-03-31', '2025-04-10', 'Completed', 100, 'Model'),
('MS034', 'PRJ010', 'Model Development Sprint 2', '2025-06-30', NULL, 'In Progress', 60, 'Model'),
('MS035', 'PRJ010', 'Platform Integration', '2025-08-31', NULL, 'Upcoming', 0, 'Assessment'),
('MS036', 'PRJ010', 'Production Deployment', '2025-09-30', NULL, 'Upcoming', 0, 'Report'),
-- PRJ025: Telecom Cost Transformation (At Risk)
('MS037', 'PRJ025', 'Cost Baseline Analysis', '2024-11-15', '2024-11-30', 'Completed', 100, 'Assessment'),
('MS038', 'PRJ025', 'OpEx Reduction Opportunities', '2025-01-31', '2025-02-20', 'Completed', 100, 'Report'),
('MS039', 'PRJ025', 'Vendor Renegotiation Strategy', '2025-03-31', '2025-04-30', 'Completed', 100, 'Report'),
('MS040', 'PRJ025', 'Implementation Wave 1', '2025-06-30', NULL, 'Delayed', 35, 'Assessment'),
('MS041', 'PRJ025', 'Savings Validation', '2025-09-30', NULL, 'Upcoming', 0, 'Report'),
-- PRJ033: Global Payments Platform
('MS042', 'PRJ033', 'Requirements Discovery', '2025-03-15', '2025-03-15', 'Completed', 100, 'Assessment'),
('MS043', 'PRJ033', 'Architecture Blueprint', '2025-05-31', '2025-06-05', 'Completed', 100, 'Report'),
('MS044', 'PRJ033', 'Vendor Selection', '2025-07-31', NULL, 'In Progress', 50, 'Report'),
('MS045', 'PRJ033', 'MVP Development', '2025-10-31', NULL, 'Upcoming', 0, 'Model'),
('MS046', 'PRJ033', 'Go-Live Readiness', '2026-01-31', NULL, 'Upcoming', 0, 'Assessment'),
-- PRJ046: Customer Analytics (At Risk)
('MS047', 'PRJ046', 'Data Landscape Assessment', '2024-10-15', '2024-10-20', 'Completed', 100, 'Assessment'),
('MS048', 'PRJ046', 'Analytics Use Case Prioritization', '2024-12-15', '2024-12-30', 'Completed', 100, 'Workshop'),
('MS049', 'PRJ046', 'Platform Selection', '2025-02-28', '2025-03-20', 'Completed', 100, 'Report'),
('MS050', 'PRJ046', 'Data Pipeline Development', '2025-05-31', NULL, 'Delayed', 45, 'Model'),
('MS051', 'PRJ046', 'User Acceptance Testing', '2025-07-31', NULL, 'Upcoming', 0, 'Assessment'),
('MS052', 'PRJ046', 'Production Launch', '2025-08-31', NULL, 'Upcoming', 0, 'Report');

----------------------------------------------------------------------
-- FACT: RESOURCE ALLOCATION
----------------------------------------------------------------------
CREATE OR REPLACE TABLE FACT_RESOURCE_ALLOCATION (
    ALLOCATION_ID VARCHAR(15) PRIMARY KEY,
    PROJECT_ID VARCHAR(10) REFERENCES DIM_PROJECTS(PROJECT_ID),
    CONSULTANT_ID VARCHAR(10) REFERENCES DIM_CONSULTANTS(CONSULTANT_ID),
    ROLE_ON_PROJECT VARCHAR(50),
    ALLOCATION_PCT FLOAT,
    START_DATE DATE,
    END_DATE DATE,
    BILLABLE BOOLEAN
);

INSERT INTO FACT_RESOURCE_ALLOCATION VALUES
-- PRJ001: Digital Transformation Roadmap (Team of 12)
('RA001', 'PRJ001', 'CON026', 'Engagement Lead', 0.40, '2024-07-01', '2025-06-30', TRUE),
('RA002', 'PRJ001', 'CON002', 'Workstream Lead - Tech', 0.80, '2024-07-01', '2025-06-30', TRUE),
('RA003', 'PRJ001', 'CON042', 'Workstream Lead - Process', 0.70, '2024-07-01', '2025-06-30', TRUE),
('RA004', 'PRJ001', 'CON006', 'Analytics Lead', 0.90, '2024-07-01', '2025-06-30', TRUE),
('RA005', 'PRJ001', 'CON019', 'Solution Architect', 0.80, '2024-07-01', '2025-06-30', TRUE),
('RA006', 'PRJ001', 'CON038', 'Digital Strategist', 0.90, '2024-07-01', '2025-06-30', TRUE),
('RA007', 'PRJ001', 'CON016', 'Data Analyst', 1.00, '2024-07-01', '2025-06-30', TRUE),
('RA008', 'PRJ001', 'CON033', 'Tech Analyst', 1.00, '2024-09-01', '2025-06-30', TRUE),
-- PRJ003: Supply Chain Resilience (Team of 15)
('RA009', 'PRJ003', 'CON020', 'Engagement Lead', 0.35, '2024-06-01', '2025-05-31', TRUE),
('RA010', 'PRJ003', 'CON037', 'Project Manager', 0.90, '2024-06-01', '2025-05-31', TRUE),
('RA011', 'PRJ003', 'CON003', 'Supply Chain Expert', 0.80, '2024-06-01', '2025-05-31', TRUE),
('RA012', 'PRJ003', 'CON013', 'Operations Analyst', 0.90, '2024-06-01', '2025-05-31', TRUE),
('RA013', 'PRJ003', 'CON029', 'Junior Analyst', 1.00, '2024-06-01', '2025-05-31', TRUE),
('RA014', 'PRJ003', 'CON045', 'Data Analyst', 1.00, '2024-09-01', '2025-05-31', TRUE),
-- PRJ006: Energy Transition (At Risk, Team of 9)
('RA015', 'PRJ006', 'CON027', 'Workstream Lead', 0.80, '2024-04-01', '2025-03-31', TRUE),
('RA016', 'PRJ006', 'CON034', 'Energy Analyst', 0.90, '2024-04-01', '2025-03-31', TRUE),
('RA017', 'PRJ006', 'CON007', 'Research Analyst', 1.00, '2024-04-01', '2025-03-31', TRUE),
('RA018', 'PRJ006', 'CON015', 'Junior Analyst', 1.00, '2024-06-01', '2025-03-31', TRUE),
('RA019', 'PRJ006', 'CON049', 'Sustainability Analyst', 1.00, '2025-01-01', '2025-03-31', TRUE),
-- PRJ010: Wealth Management AI (Team of 10)
('RA020', 'PRJ010', 'CON036', 'Engagement Lead', 0.30, '2024-10-01', '2025-09-30', TRUE),
('RA021', 'PRJ010', 'CON011', 'Workstream Lead', 0.80, '2024-10-01', '2025-09-30', TRUE),
('RA022', 'PRJ010', 'CON005', 'FinTech Expert', 0.85, '2024-10-01', '2025-09-30', TRUE),
('RA023', 'PRJ010', 'CON022', 'Data Scientist', 0.90, '2024-10-01', '2025-09-30', TRUE),
('RA024', 'PRJ010', 'CON043', 'Financial Analyst', 1.00, '2024-10-01', '2025-09-30', TRUE),
('RA025', 'PRJ010', 'CON025', 'Junior Analyst', 1.00, '2025-01-01', '2025-09-30', TRUE),
-- PRJ017: Mining Digital Twin (At Risk, Team of 11)
('RA026', 'PRJ017', 'CON026', 'Tech Lead', 0.30, '2024-08-01', '2025-07-31', TRUE),
('RA027', 'PRJ017', 'CON002', 'Platform Architect', 0.60, '2024-08-01', '2025-07-31', TRUE),
('RA028', 'PRJ017', 'CON019', 'IoT Specialist', 0.80, '2024-08-01', '2025-07-31', TRUE),
('RA029', 'PRJ017', 'CON038', 'Data Engineer', 0.80, '2024-08-01', '2025-07-31', TRUE),
('RA030', 'PRJ017', 'CON033', 'ML Engineer', 0.90, '2024-10-01', '2025-07-31', TRUE),
('RA031', 'PRJ017', 'CON050', 'Analyst', 1.00, '2024-10-01', '2025-07-31', TRUE),
-- PRJ033: Global Payments Platform (Team of 13)
('RA032', 'PRJ033', 'CON036', 'Financial Expert', 0.25, '2025-02-01', '2026-01-31', TRUE),
('RA033', 'PRJ033', 'CON011', 'Project Manager', 0.80, '2025-02-01', '2026-01-31', TRUE),
('RA034', 'PRJ033', 'CON005', 'Payments SME', 0.90, '2025-02-01', '2026-01-31', TRUE),
('RA035', 'PRJ033', 'CON022', 'Business Analyst', 0.80, '2025-02-01', '2026-01-31', TRUE),
('RA036', 'PRJ033', 'CON043', 'Compliance Lead', 0.90, '2025-02-01', '2026-01-31', TRUE),
('RA037', 'PRJ033', 'CON025', 'Data Analyst', 1.00, '2025-04-01', '2026-01-31', TRUE),
-- PRJ046: Customer Analytics (At Risk, Team of 10)
('RA038', 'PRJ046', 'CON026', 'Tech Lead', 0.25, '2024-09-01', '2025-08-31', TRUE),
('RA039', 'PRJ046', 'CON002', 'Analytics Architect', 0.50, '2024-09-01', '2025-08-31', TRUE),
('RA040', 'PRJ046', 'CON006', 'ML Lead', 0.80, '2024-09-01', '2025-08-31', TRUE),
('RA041', 'PRJ046', 'CON038', 'Data Engineer', 0.70, '2024-09-01', '2025-08-31', TRUE),
('RA042', 'PRJ046', 'CON016', 'Junior Data Engineer', 0.90, '2024-11-01', '2025-08-31', TRUE),
('RA043', 'PRJ046', 'CON050', 'Analyst', 1.00, '2025-01-01', '2025-08-31', TRUE);

----------------------------------------------------------------------
-- FACT: RISK LOG
----------------------------------------------------------------------
CREATE OR REPLACE TABLE FACT_RISK_LOG (
    RISK_ID VARCHAR(15) PRIMARY KEY,
    PROJECT_ID VARCHAR(10) REFERENCES DIM_PROJECTS(PROJECT_ID),
    RISK_CATEGORY VARCHAR(30),    -- Budget, Timeline, Scope, Resource, Technical, Client
    SEVERITY VARCHAR(10),          -- Critical, High, Medium, Low
    RISK_TITLE VARCHAR(150),
    DESCRIPTION VARCHAR(500),
    MITIGATION_PLAN VARCHAR(500),
    STATUS VARCHAR(20),            -- Open, Mitigated, Escalated, Closed
    IDENTIFIED_DATE DATE,
    OWNER VARCHAR(80),
    IMPACT_SCORE INT,              -- 1-10
    PROBABILITY_SCORE INT          -- 1-10
);

INSERT INTO FACT_RISK_LOG VALUES
-- PRJ001
('RSK001', 'PRJ001', 'Technical', 'Medium', 'Legacy System Integration Complexity', 'Multiple legacy ERP systems require complex API integrations that may delay timeline', 'Engage specialized integration partner; build fallback manual processes', 'Open', '2024-09-15', 'Sophia Wang', 6, 5),
('RSK002', 'PRJ001', 'Resource', 'Low', 'Key Architect Availability', 'Cloud architect may be pulled for another engagement in Q2', 'Secure backup resource commitment; cross-train team member', 'Mitigated', '2024-11-01', 'Rajesh Patel', 4, 3),
-- PRJ003
('RSK003', 'PRJ003', 'Budget', 'Medium', 'Supplier Data Collection Costs', 'Gathering data from 500+ suppliers exceeding initial cost estimate', 'Prioritize top 50 suppliers; use automated collection tools', 'Open', '2024-08-20', 'Caleb Howard', 5, 6),
('RSK004', 'PRJ003', 'Timeline', 'Medium', 'Pilot Site Selection Delays', 'Client struggling to align internal stakeholders on pilot locations', 'Schedule executive alignment session; present neutral criteria', 'Open', '2025-02-15', 'Michael Barrett', 6, 5),
-- PRJ006: Energy Transition (AT RISK)
('RSK005', 'PRJ006', 'Budget', 'Critical', 'Budget Overrun - Extended Timeline', 'Project has consumed 85% of budget with only 60% deliverables complete', 'Request 20% budget increase; reduce scope of phase 2; accelerate remaining work', 'Escalated', '2025-01-10', 'David Okafor', 9, 8),
('RSK006', 'PRJ006', 'Timeline', 'High', 'Regulatory Changes Requiring Rework', 'New EU carbon regulations require substantial model rework', 'Dedicate 2 additional analysts; negotiate timeline extension with client', 'Open', '2024-12-01', 'Ryan Phillips', 8, 7),
('RSK007', 'PRJ006', 'Client', 'High', 'Stakeholder Misalignment', 'CTO and CFO have conflicting priorities on transition speed', 'Schedule C-suite alignment workshop; present risk/reward scenarios', 'Escalated', '2025-02-20', 'David Okafor', 7, 8),
-- PRJ010
('RSK008', 'PRJ010', 'Technical', 'Medium', 'Model Accuracy Below Target', 'Portfolio recommendation model achieving 72% vs 85% target accuracy', 'Increase training data; explore ensemble approaches; engage data science advisor', 'Open', '2025-03-15', 'James Lee', 6, 5),
('RSK009', 'PRJ010', 'Scope', 'Low', 'Feature Creep from Business Users', 'Multiple business units requesting additional features beyond SOW', 'Document change requests formally; propose phase 2 for additions', 'Mitigated', '2025-02-01', 'Ahmed Hassan', 4, 4),
-- PRJ017: Mining Digital Twin (AT RISK)
('RSK010', 'PRJ017', 'Technical', 'Critical', 'IoT Data Quality Issues', 'Sensor data from remote mining sites has 30% gaps and inconsistencies', 'Deploy edge computing for preprocessing; implement data imputation layer', 'Open', '2025-01-20', 'Hiroshi Tanaka', 9, 7),
('RSK011', 'PRJ017', 'Timeline', 'High', 'Prototype 3-Month Behind Schedule', 'Complex physics simulation requiring more calibration than estimated', 'Add 2 specialist engineers; reduce simulation fidelity for initial release', 'Escalated', '2025-03-01', 'Sophia Wang', 8, 9),
('RSK012', 'PRJ017', 'Resource', 'High', 'Loss of Key ML Engineer', 'Senior ML engineer accepted competing offer; replacement needed', 'Expedite hiring; engage ML consulting firm for interim support', 'Open', '2025-04-15', 'Hiroshi Tanaka', 7, 6),
-- PRJ025: Telecom Cost Transformation (AT RISK)
('RSK013', 'PRJ025', 'Client', 'High', 'Client Decision Paralysis', 'Client unable to approve vendor consolidation due to internal politics', 'Escalate to CEO sponsor; present cost of inaction analysis', 'Escalated', '2025-03-01', 'Michael Barrett', 8, 7),
('RSK014', 'PRJ025', 'Budget', 'Medium', 'Savings Targets May Not Be Achievable', 'Market conditions have changed; original $150M savings target may be $120M max', 'Recalibrate targets transparently; identify additional non-vendor savings', 'Open', '2025-04-01', 'Marcus Thompson', 6, 6),
-- PRJ033
('RSK015', 'PRJ033', 'Technical', 'Medium', 'API Gateway Performance Concerns', 'Load testing showing latency spikes under peak transaction volumes', 'Evaluate alternative gateway solutions; implement caching layer', 'Open', '2025-05-20', 'James Lee', 5, 5),
-- PRJ046: Customer Analytics (AT RISK)
('RSK016', 'PRJ046', 'Timeline', 'Critical', 'Data Pipeline Architecture Redesign', 'Initial architecture cannot handle real-time streaming requirements; needs redesign', 'Switch to event-driven architecture; extend timeline by 6 weeks', 'Escalated', '2025-03-15', 'Kevin Zhang', 9, 8),
('RSK017', 'PRJ046', 'Resource', 'High', 'Understaffed Data Engineering Team', 'Need 3 additional data engineers; only 1 available internally', 'Engage contractor team; prioritize pipeline components sequentially', 'Open', '2025-04-01', 'Zoe Carter', 7, 7),
('RSK018', 'PRJ046', 'Budget', 'High', 'Cloud Infrastructure Costs Escalating', 'AWS/Snowflake costs 40% above estimates due to data volume growth', 'Implement cost optimization; negotiate enterprise discount; request budget adjustment', 'Open', '2025-05-01', 'Kevin Zhang', 7, 6),
-- Additional risks for other projects
('RSK019', 'PRJ002', 'Scope', 'Medium', 'Integration Scope Expansion', 'Additional system integration required that was not in original SOW', 'Negotiate change order; prioritize critical path integrations', 'Open', '2025-01-15', 'Marcus Thompson', 5, 5),
('RSK020', 'PRJ005', 'Client', 'Low', 'Local Market Data Availability', 'Difficulty obtaining reliable market data for Southeast Asian markets', 'Partner with local research firms; use proxy datasets with adjustments', 'Mitigated', '2025-01-10', 'Catherine Liu', 3, 4),
('RSK021', 'PRJ034', 'Budget', 'Medium', 'Hardware Procurement Delays', 'Smart grid equipment facing 4-month lead times', 'Pre-order critical components; explore alternative suppliers', 'Open', '2025-06-10', 'David Okafor', 6, 5),
('RSK022', 'PRJ042', 'Technical', 'High', 'Connectivity in Remote Sites', 'Underground mining operations have limited network connectivity for real-time data', 'Deploy mesh network infrastructure; implement store-and-forward architecture', 'Open', '2025-04-20', 'Hiroshi Tanaka', 7, 6);

----------------------------------------------------------------------
-- UNSTRUCTURED: PROJECT DOCUMENTS (for Cortex Search)
----------------------------------------------------------------------
CREATE OR REPLACE TABLE PROJECT_DOCUMENTS (
    DOC_ID VARCHAR(15) PRIMARY KEY,
    PROJECT_ID VARCHAR(10),
    DOC_TYPE VARCHAR(50),          -- Status Update, Meeting Notes, SOW Summary, Risk Report
    TITLE VARCHAR(200),
    CONTENT VARCHAR(5000),
    AUTHOR VARCHAR(80),
    CREATED_DATE DATE,
    TAGS VARCHAR(200)
);

INSERT INTO PROJECT_DOCUMENTS VALUES
('DOC001', 'PRJ001', 'Status Update', 'Digital Transformation - Weekly Status Week 48', 
'Project Status: GREEN. Implementation planning phase is progressing well. Key highlights this week: 1) Completed stakeholder interviews with 15 business unit leaders. 2) Finalized cloud migration cost model showing 35% TCO reduction over 5 years. 3) Technology vendor shortlist reduced to 3 candidates. Risks: Legacy API integration timeline remains tight. Next week focus: Begin vendor evaluation workshops and finalize data migration strategy. Team morale is high and client engagement remains strong. CEO expressed strong support in last steering committee.',
'Sophia Wang', '2025-05-30', 'digital,cloud,migration,vendor'),

('DOC002', 'PRJ006', 'Risk Report', 'Energy Transition - Risk Escalation Report', 
'ESCALATION NOTICE: Project PRJ006 has moved to AT RISK status. Key concerns: 1) Budget consumption at 85% with only 60% of deliverables completed. Root cause is the unexpected EU regulatory changes in Q4 2024 requiring substantial model rework. 2) Stakeholder misalignment between CTO (pushing aggressive timeline) and CFO (concerned about investment justification). 3) Team burnout due to extended hours over past 8 weeks. Recommended actions: a) Formal budget increase request of $680K (20%). b) Scope reduction for Phase 2 non-critical items. c) Executive alignment workshop scheduled for next week. d) Rotate 2 team members to prevent burnout. Partner David Okafor is managing escalation directly.',
'Ryan Phillips', '2025-03-01', 'risk,budget,escalation,regulatory'),

('DOC003', 'PRJ003', 'Meeting Notes', 'Supply Chain Resilience - Steering Committee Notes May 2025',
'Attendees: CEO (Mark Reynolds), COO (Janet Williams), VP Supply Chain (Tom Harris), Partner (Michael Barrett). Key decisions: 1) APPROVED pilot at Ohio manufacturing plant starting June 15. 2) Budget for sensor deployment approved ($450K). 3) Go/No-Go decision for full rollout moved to July 31 based on pilot results. Discussion points: Supplier diversification strategy showing promising results - average lead time reduced 12% in pilot group. Single-source dependencies reduced from 23 to 8 critical items. Client requested additional analysis on tariff impact scenarios. Action items: Prepare tariff sensitivity analysis by June 10. Finalize sensor vendor contract. Schedule site visit for steering committee.',
'Caleb Howard', '2025-05-15', 'steering,pilot,supply-chain,approval'),

('DOC004', 'PRJ017', 'Status Update', 'Mining Digital Twin - Project Status Q2 2025',
'Project Status: RED. Current situation: The digital twin prototype was delivered 3 months behind schedule due to calibration challenges with the physics simulation engine. IoT sensor data quality from remote mining sites continues to be a blocker with 30% data gaps. Key ML engineer (Arjun Mehta) left the team in April. Current focus is stabilizing the prototype and addressing data quality through edge computing deployment. Budget is tracking 15% over plan. Client (TerraForm Mining CTO) has expressed frustration with delays and requested a formal remediation plan by June 15. Partner Hiroshi Tanaka is leading weekly client touchpoints to maintain confidence.',
'Sophia Wang', '2025-05-20', 'risk,delay,digital-twin,mining,data-quality'),

('DOC005', 'PRJ010', 'SOW Summary', 'Wealth Management AI - Statement of Work Overview',
'Engagement: AI-Powered Wealth Management Platform. Client: Quantum Insurance. Duration: 12 months (Oct 2024 - Sep 2025). Total Value: $3.7M. Objectives: 1) Develop AI-driven portfolio recommendation engine achieving >85% accuracy. 2) Build client risk profiling automation reducing advisor workload by 40%. 3) Deploy real-time market sentiment analysis for investment decisions. Deliverables: Phase 1 (Q4 2024) - Use case identification and data readiness. Phase 2 (Q1-Q2 2025) - Model development and validation. Phase 3 (Q3 2025) - Platform integration and deployment. Success metrics: Model accuracy >85%, Client NPS improvement >15 points, Advisor productivity increase >30%. Key assumptions: Client provides access to 5 years historical portfolio data. Regulatory approval timeline for AI-driven recommendations is 8 weeks.',
'James Lee', '2024-09-15', 'sow,ai,wealth-management,objectives'),

('DOC006', 'PRJ046', 'Risk Report', 'Customer Analytics Platform - Architecture Redesign Impact Assessment',
'IMPACT ASSESSMENT: The data pipeline architecture redesign has significant implications. Original design used batch processing (daily ETL) but business requirements evolved to require real-time streaming for customer behavior analytics. Impact: 1) Timeline extension of 6 weeks minimum. 2) Additional infrastructure cost of $180K/month (AWS Kinesis + additional Snowflake credits). 3) Need 3 additional senior data engineers (market rate $250K/yr each). 4) Risk of scope creep as real-time capabilities unlock new use cases. Recommendation: Proceed with redesign as real-time capability is critical for competitive differentiation. Propose change order to client with transparent cost/benefit analysis. Alternative: Hybrid approach with real-time for top 3 use cases only, batch for remainder. This reduces additional cost to $95K/month and needs only 1 additional engineer.',
'Kevin Zhang', '2025-03-20', 'architecture,redesign,real-time,cost-impact'),

('DOC007', 'PRJ033', 'Meeting Notes', 'Global Payments Platform - Architecture Review Board',
'Architecture Review Board Meeting - May 28, 2025. Present: CTO Atlas Financial, VP Engineering, Head of Payments, Consulting Team. Decisions: 1) Approved microservices architecture with event-driven design pattern. 2) Selected Kafka for message streaming over alternatives (RabbitMQ, AWS SNS). 3) Multi-region deployment strategy approved (US-East, EU-West, APAC-Singapore). Concerns raised: API gateway performance under peak load (Black Friday scenarios showing 45ms p99 latency vs 30ms target). Action: POC with Kong vs Apigee by June 30. Compliance: PCI-DSS Level 1 certification timeline confirmed for Q4. ISO 27001 audit scheduled October. Budget tracking well - 98% of plan through Month 4.',
'James Lee', '2025-05-28', 'architecture,payments,microservices,compliance'),

('DOC008', 'PRJ025', 'Status Update', 'Telecom Cost Transformation - Executive Update June 2025',
'Project Status: AMBER/RED. Progress update: Identified $145M in potential savings (vs $150M target) but realization is blocked by client decision-making. Three vendor consolidation decisions pending since March. Root cause: Internal political dynamics between regional VPs who have existing vendor relationships. The savings breakdown: Network infrastructure ($65M), IT outsourcing ($42M), Real estate ($18M), Procurement ($20M). Implementation Wave 1 was scheduled for June completion but only 35% done. Escalation to CEO sponsor scheduled for next week. Risk: If decisions not made by July 15, the full-year savings target will be reduced to $95M due to implementation lead times. Partner Michael Barrett recommends presenting "cost of delay" analysis to the board.',
'Michael Barrett', '2025-06-05', 'cost,transformation,telecom,escalation,vendor'),

('DOC009', 'PRJ002', 'Meeting Notes', 'Post-Merger Integration - Day 100 Review',
'Day 100 Post-Merger Review. Integration Progress: Overall 72% against plan. Highlights: IT systems integration 85% complete (ahead of schedule). HR and people integration 90% complete. Finance consolidation on track for July close. Challenges: Revenue synergies tracking 15% below plan due to slower cross-sell adoption. Cultural integration surveys showing 65% employee satisfaction (target: 75%). Retention of key talent at risk - 3 senior leaders in acquired entity exploring external options. Actions: 1) Accelerate cross-sell enablement program. 2) Launch targeted retention packages for at-risk leaders. 3) Schedule town halls for cultural alignment. Overall assessment: Integration is proceeding well operationally but revenue synergies and cultural metrics need attention.',
'Marcus Thompson', '2025-02-10', 'merger,integration,synergy,culture'),

('DOC010', 'PRJ034', 'SOW Summary', 'Grid Modernization Program - Engagement Overview',
'Engagement: Comprehensive Grid Modernization Program for Pinnacle Energy. This is our largest active engagement ($6.1M over 12 months). Scope covers: 1) Smart meter deployment strategy for 2.5M residential customers. 2) Distribution automation architecture including FLISR (Fault Location, Isolation, and Service Restoration). 3) Advanced metering infrastructure (AMI) vendor selection. 4) Grid edge computing platform design for DER (Distributed Energy Resources) management. 5) Regulatory filing support for rate case justification. Team of 14 spanning digital, operations, and regulatory experts. Key success metric: Regulatory approval for $1.2B grid investment program. Partner David Okafor is leading with support from Carlos Mendez on regulatory strategy.',
'David Okafor', '2025-05-15', 'grid,energy,modernization,smart-meter,regulatory');

----------------------------------------------------------------------
-- Create views for easy querying
----------------------------------------------------------------------
CREATE OR REPLACE VIEW V_PROJECT_FINANCIAL_SUMMARY AS
SELECT 
    p.PROJECT_ID,
    p.PROJECT_NAME,
    c.COMPANY_NAME AS CLIENT_NAME,
    pa.PARTNER_NAME,
    p.ENGAGEMENT_TYPE,
    p.STATUS,
    p.BUDGET_AMOUNT,
    SUM(b.REVENUE) AS TOTAL_REVENUE,
    SUM(b.COST) AS TOTAL_COST,
    SUM(b.PARTNER_PROFIT_SHARE) AS TOTAL_PARTNER_PROFIT,
    ROUND(SUM(b.REVENUE) / NULLIF(p.BUDGET_AMOUNT, 0) * 100, 1) AS BUDGET_CONSUMED_PCT,
    ROUND((SUM(b.REVENUE) - SUM(b.COST)) / NULLIF(SUM(b.REVENUE), 0) * 100, 1) AS OVERALL_MARGIN_PCT,
    COUNT(DISTINCT b.BILLING_MONTH) AS MONTHS_BILLED,
    SUM(b.HOURS_BILLED) AS TOTAL_HOURS
FROM DIM_PROJECTS p
JOIN DIM_CLIENTS c ON p.CLIENT_ID = c.CLIENT_ID
JOIN DIM_PARTNERS pa ON p.PARTNER_LEAD_ID = pa.PARTNER_ID
LEFT JOIN FACT_BILLING b ON p.PROJECT_ID = b.PROJECT_ID
GROUP BY 1,2,3,4,5,6,7;

CREATE OR REPLACE VIEW V_PARTNER_PERFORMANCE AS
SELECT 
    pa.PARTNER_ID,
    pa.PARTNER_NAME,
    pa.PRACTICE_AREA,
    pa.REGION,
    COUNT(DISTINCT p.PROJECT_ID) AS TOTAL_PROJECTS,
    SUM(CASE WHEN p.STATUS = 'Active' THEN 1 ELSE 0 END) AS ACTIVE_PROJECTS,
    SUM(CASE WHEN p.STATUS = 'At Risk' THEN 1 ELSE 0 END) AS AT_RISK_PROJECTS,
    SUM(b.REVENUE) AS TOTAL_REVENUE_MANAGED,
    SUM(b.PARTNER_PROFIT_SHARE) AS TOTAL_PROFIT_SHARE,
    ROUND(AVG(b.PROJECT_MARGIN_PCT), 1) AS AVG_PROJECT_MARGIN
FROM DIM_PARTNERS pa
LEFT JOIN DIM_PROJECTS p ON pa.PARTNER_ID = p.PARTNER_LEAD_ID
LEFT JOIN FACT_BILLING b ON p.PROJECT_ID = b.PROJECT_ID
GROUP BY 1,2,3,4;

CREATE OR REPLACE VIEW V_PROJECT_HEALTH_DASHBOARD AS
SELECT
    p.PROJECT_ID,
    p.PROJECT_NAME,
    c.COMPANY_NAME AS CLIENT_NAME,
    p.STATUS,
    p.PRIORITY,
    p.BUDGET_AMOUNT,
    COALESCE(fin.TOTAL_REVENUE, 0) AS TOTAL_REVENUE,
    COALESCE(fin.BUDGET_CONSUMED_PCT, 0) AS BUDGET_CONSUMED_PCT,
    COALESCE(ms.TOTAL_MILESTONES, 0) AS TOTAL_MILESTONES,
    COALESCE(ms.COMPLETED_MILESTONES, 0) AS COMPLETED_MILESTONES,
    COALESCE(ms.DELAYED_MILESTONES, 0) AS DELAYED_MILESTONES,
    COALESCE(rsk.OPEN_RISKS, 0) AS OPEN_RISKS,
    COALESCE(rsk.CRITICAL_RISKS, 0) AS CRITICAL_RISKS,
    COALESCE(rsk.AVG_RISK_SCORE, 0) AS AVG_RISK_SCORE,
    pa.PARTNER_NAME
FROM DIM_PROJECTS p
JOIN DIM_CLIENTS c ON p.CLIENT_ID = c.CLIENT_ID
JOIN DIM_PARTNERS pa ON p.PARTNER_LEAD_ID = pa.PARTNER_ID
LEFT JOIN (
    SELECT PROJECT_ID, SUM(REVENUE) AS TOTAL_REVENUE,
           ROUND(SUM(REVENUE) / MAX(b2.BUDGET_AMOUNT) * 100, 1) AS BUDGET_CONSUMED_PCT
    FROM FACT_BILLING b1
    JOIN DIM_PROJECTS b2 USING (PROJECT_ID)
    GROUP BY 1
) fin ON p.PROJECT_ID = fin.PROJECT_ID
LEFT JOIN (
    SELECT PROJECT_ID, 
           COUNT(*) AS TOTAL_MILESTONES,
           SUM(CASE WHEN STATUS = 'Completed' THEN 1 ELSE 0 END) AS COMPLETED_MILESTONES,
           SUM(CASE WHEN STATUS = 'Delayed' THEN 1 ELSE 0 END) AS DELAYED_MILESTONES
    FROM FACT_PROJECT_MILESTONES
    GROUP BY 1
) ms ON p.PROJECT_ID = ms.PROJECT_ID
LEFT JOIN (
    SELECT PROJECT_ID,
           SUM(CASE WHEN STATUS IN ('Open','Escalated') THEN 1 ELSE 0 END) AS OPEN_RISKS,
           SUM(CASE WHEN SEVERITY = 'Critical' AND STATUS IN ('Open','Escalated') THEN 1 ELSE 0 END) AS CRITICAL_RISKS,
           ROUND(AVG(IMPACT_SCORE * PROBABILITY_SCORE), 1) AS AVG_RISK_SCORE
    FROM FACT_RISK_LOG
    GROUP BY 1
) rsk ON p.PROJECT_ID = rsk.PROJECT_ID;

SELECT 'Dataset creation complete' AS status, 
       (SELECT COUNT(*) FROM DIM_PROJECTS) AS projects,
       (SELECT COUNT(*) FROM DIM_CLIENTS) AS clients,
       (SELECT COUNT(*) FROM DIM_PARTNERS) AS partners,
       (SELECT COUNT(*) FROM DIM_CONSULTANTS) AS consultants;
