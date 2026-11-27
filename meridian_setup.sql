-- ═══════════════════════════════════════════════════════════════
-- Meridian Labs - Genie Ontology demo setup
-- Verified as of 2026-11-14
-- Catalog.schema: mycatalog.meridian_labs
-- Tables:         meridian_accounts, meridian_support_tickets
-- Run in the SQL editor on a Pro or Serverless SQL warehouse.
-- NOT available on Databricks Free Edition. Genie Ontology is generally available (Nov 9, 2026).
-- Safe to run more than once.
-- ═══════════════════════════════════════════════════════════════

USE CATALOG mycatalog;
USE SCHEMA meridian_labs;

-- STEP 0: Quick check that both tables are there and have the right row counts
SELECT 'meridian_accounts' AS table_name, COUNT(*) AS row_count FROM mycatalog.meridian_labs.meridian_accounts
UNION ALL
SELECT 'meridian_support_tickets', COUNT(*) FROM mycatalog.meridian_labs.meridian_support_tickets;
-- Expected: 120 and 100

-- STEP 1 (Layer 1): Good metadata. Genie reads these descriptions.
COMMENT ON TABLE mycatalog.meridian_labs.meridian_accounts IS
  'One row per Meridian Labs customer account. Use for customer counts, churn and MRR. Free plan accounts have mrr_usd = 0.';
ALTER TABLE mycatalog.meridian_labs.meridian_accounts ALTER COLUMN last_login_date COMMENT 'Date of the most recent product login by any user on the account';
ALTER TABLE mycatalog.meridian_labs.meridian_accounts ALTER COLUMN subscription_status COMMENT 'Billing status: active or cancelled. Active billing does NOT mean an Active Customer';
ALTER TABLE mycatalog.meridian_labs.meridian_accounts ALTER COLUMN plan_tier COMMENT 'Free, Pro or Enterprise. Free accounts are never Active Customers';
ALTER TABLE mycatalog.meridian_labs.meridian_accounts ALTER COLUMN mrr_usd COMMENT 'Monthly recurring revenue in USD';
COMMENT ON TABLE mycatalog.meridian_labs.meridian_support_tickets IS
  'One row per support ticket. first_response_hours = hours until first agent reply. Target is under 6 hours.';
ALTER TABLE mycatalog.meridian_labs.meridian_support_tickets ALTER COLUMN first_response_hours COMMENT 'Hours between ticket opened and first reply from a Meridian agent';

-- STEP 2 (Layer 2): Declare the relationship so Genie joins correctly.
-- The DROP lines let you run this script again without errors.
ALTER TABLE mycatalog.meridian_labs.meridian_support_tickets DROP CONSTRAINT IF EXISTS tickets_account_fk;
ALTER TABLE mycatalog.meridian_labs.meridian_accounts DROP CONSTRAINT IF EXISTS accounts_pk;
ALTER TABLE mycatalog.meridian_labs.meridian_accounts ALTER COLUMN account_id SET NOT NULL;
ALTER TABLE mycatalog.meridian_labs.meridian_accounts ADD CONSTRAINT accounts_pk PRIMARY KEY (account_id);
ALTER TABLE mycatalog.meridian_labs.meridian_support_tickets
  ADD CONSTRAINT tickets_account_fk FOREIGN KEY (account_id)
  REFERENCES mycatalog.meridian_labs.meridian_accounts (account_id);

-- STEP 3: Two CONFLICTING saved queries. This is the "messy reality" Genie learns from.
-- Save each one in the SQL editor with the name shown.

-- Save as: "Sales - Active accounts by region"
SELECT region, COUNT(*) AS active_accounts
FROM mycatalog.meridian_labs.meridian_accounts
WHERE subscription_status = 'active'
GROUP BY region;
-- APAC result: 19

-- Save as: "Support - Active users last 30 days"
SELECT region, COUNT(*) AS active_users
FROM mycatalog.meridian_labs.meridian_accounts
WHERE subscription_status = 'active'
  AND last_login_date >= DATE '2026-10-15' - INTERVAL 30 DAYS
GROUP BY region;
-- APAC result: 11

-- STEP 4: The official answer (matches the Active Customer Page). Use to check Genie.
SELECT region,
  COUNT_IF(subscription_status = 'active' AND plan_tier <> 'Free'
           AND last_login_date >= DATE '2026-10-15' - INTERVAL 30 DAYS) AS active_customers,
  COUNT_IF(subscription_status = 'active' AND plan_tier <> 'Free'
           AND last_login_date <  DATE '2026-10-15' - INTERVAL 30 DAYS) AS at_risk_customers,
  ROUND(AVG(CASE WHEN subscription_status = 'cancelled' THEN 1 ELSE 0 END) * 100, 0) AS churn_pct
FROM mycatalog.meridian_labs.meridian_accounts
GROUP BY region
ORDER BY churn_pct DESC;
-- Expected: APAC 9 active, 8 at risk, 24% churn | LATAM 13, 10% | Europe 24, 9% | NA 28, 8%
-- Totals: 106 billing-active, 88 login-active, 74 official Active Customers

SELECT region, ROUND(AVG(first_response_hours), 1) AS avg_first_response_hours
FROM mycatalog.meridian_labs.meridian_support_tickets
GROUP BY region
ORDER BY 2 DESC;
-- Expected: APAC 13.4 | LATAM 5.4 | Europe 4.1 | NA 2.9

-- STEP 5 (Layer 3): Put the two tables in the Customer Success domain.
-- Do this in the UI: Discover > Customer Success domain > Add to Domain > pick each table.
-- Do not tag the whole schema, because every other table in meridian_labs would join the domain too.

-- STEP 6 (optional, SQL instead of the UI): certify the metric view after you create it.
-- Needs ASSIGN on the system.certification_status governed tag. Certification tags are Public Preview.
-- SET TAG ON TABLE mycatalog.meridian_labs.customer_kpis `system.certification_status` = `certified`;
