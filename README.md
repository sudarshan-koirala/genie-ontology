# Genie Ontology Demo – Meridian Labs

Companion files for the **Databricks Genie Ontology** YouTube video. Meridian Labs is a fictional company and all data is synthetic.

## Files

| File | What it is |
|------|------------|
| [meridian_accounts.csv](https://raw.githubusercontent.com/sudarshan-koirala/genie-ontology/main/meridian_accounts.csv) | 120 customer accounts (region, plan tier, subscription status, MRR, last login) |
| [meridian_support_tickets.csv](https://raw.githubusercontent.com/sudarshan-koirala/genie-ontology/main/meridian_support_tickets.csv) | 100 support tickets linked to accounts (first response hours, category, priority) |
| [meridian_setup.sql](https://raw.githubusercontent.com/sudarshan-koirala/genie-ontology/main/meridian_setup.sql) | Setup script: table/column comments, PK/FK constraints, conflicting saved queries, official answer checks |
| [Meridian-Business-Glossary.docx](https://github.com/sudarshan-koirala/genie-ontology/raw/main/Meridian-Business-Glossary.docx) | Business glossary (Active Customer, At-Risk, Churn, MRR, ARR, First Response Time) |

Download everything at once: [ZIP](https://github.com/sudarshan-koirala/genie-ontology/archive/refs/heads/main.zip)

## How to use

1. Create a catalog and schema, e.g. `mycatalog.meridian_labs`.
2. Upload the two CSVs as tables named `meridian_accounts` and `meridian_support_tickets`
   (Catalog Explorer > Create > Create or modify table).
3. Open `meridian_setup.sql` in the SQL editor and run it on a Pro or Serverless SQL warehouse.
   Change `mycatalog` if you used another catalog name.
4. Use `Meridian-Business-Glossary.docx` as the business glossary, as shown in the video.

> Note: Genie Ontology is not available on Databricks Free Edition.
