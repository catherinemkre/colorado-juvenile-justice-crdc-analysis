# colorado-juvenile-justice-crdc-analysis
BigQuery SQL &amp; Tableau analysis of 2023–24 CRDC data comparing discipline, disability representation, and staffing across 13 Colorado juvenile justice facilities and 1,891 traditional K–12 schools against national benchmarks.
# Colorado Juvenile Justice & School Discipline Analysis (2023–24 CRDC)

**Interactive Tableau Story:** [Explore the Live 3-Tab Story on Tableau Public](https://public.tableau.com/views/ColoradoSchoolDisciplineAnalysis/Story1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)  
**Target Stakeholders:** Leadership & policy analysts at the Colorado Division of Youth Services (DYS) and Colorado Department of Education (CDE)  
**Tools:** BigQuery (SQL), Tableau Public, 2023–24 U.S. Department of Education Civil Rights Data Collection (CRDC)

---

## Executive Summary
Using 2023–24 Civil Rights Data Collection (CRDC) records analyzed in Google BigQuery (`catherinepractice.crdc_2023_24`), this case study evaluates school discipline, disability representation, and educational staffing across **13 Colorado juvenile justice facilities** (338 October 1 snapshot enrollment; 1,135 annual youth served) compared against **1,891 Colorado traditional K–12 schools** (835,533 enrollment) and **national (other-state) benchmarks** (806 facilities; 94,361 traditional schools).

### Key Findings
* **Downstream Disability Concentration & Upstream SPED Load:** **46.7%** of youth in Colorado juvenile justice facilities have an identified disability (**41.1%** IDEA/IEP + **5.6%** Section 504)—a **3.24x** overrepresentation compared to Colorado traditional schools (12.7% IDEA) and nearly double the national facility IEP rate (21.2%). Upstream, Colorado traditional schools carry **17.9 IEP students per SPED-certified FTE** vs. 14.1 nationally (**+27% higher caseloads**).
* **K–12 Discipline vs. Facility Reporting Nuances:** Colorado traditional schools match national law enforcement referral rates (3.95 vs. 4.08 per 1,000) while arresting students **~4x less often** (0.17 vs. 0.71 per 1,000), use less in-school suspension (ISS: 38.97 vs. 48.51 per 1,000), and match national out-of-school suspension rates (OOS: 51.53 vs. 52.62 per 1,000). Inside Colorado facilities, 62 OOS instances (183.43 per 1,000) were concentrated at Lookout Mountain (56) and Mount View DYS (6) with **0 reported days missed**, signaling inconsistent reporting practices across facilities.
* **Staffing & Year-Round Coverage Strain:** Colorado juvenile facilities average **8.0% uncertified teaching FTEs** (vs. 5.3% national) and **169.0 students per counselor FTE** (vs. 124.2 national). Reliance on uncertified or long-term substitute teachers is **>3x higher** in year-round committed (`BOTH`, 10.0%) and post-adjudication (`POST`, 12.0%) facilities than in district-calendar detained (`PRE`, 3.2%) schools.

---

## Methodology & CRDC Data Nuances
* **Relational Joins & Reserve-Code Cleaning:** Joined all 6 CRDC tables (`school_characteristics`, `enrollment`, `justice_facilities`, `referrals_and_arrests`, `school_support`, `suspensions`) on `COMBOKEY` (zero-padded to 12 digits in facility exports) and sanitized negative federal reserve codes (`-9`, `-6`, `-5`) using `CASE WHEN col > 0 THEN col ELSE 0 END`.
* **Federal Skips & Budget Boundaries:** Custody-related federal skips account for `0` referrals, arrests, and ISS inside facilities, as well as `0` school-funded nurses (clinical behavioral health and medical staff sit under DYS clinical budgets rather than school FTEs).
* **Point-in-Time Snapshot vs. Annual Throughput:** October 1 enrollment (338) understates annual youth served (1,135) due to detention/commitment turnover. Additionally, Colorado `BOTH`/`POST` facilities reported `0.0%` chronic teacher absences (>10 days) compared to `37.2%` / `35.6%` nationally, pointing to an HR data export gap.

---

## Practitioner Recommendations (DYS & CDE)
1. **Stabilize Year-Round, High-Acuity Classrooms:** Pair SPED and year-round retention stipends with a shared campus float pool and quarterly credit-recovery intersessions to reduce reliance on uncertified/long-term substitutes in `BOTH` and `POST` facilities.
2. **Standardize CRDC Data & Clinical Documentation:** Reconcile DYS/CDE HR absence exports and facility OOS day-loss reporting protocols, and pair school FTE reporting with DYS clinical staffing context.
3. **Target Upstream K–12 SPED Capacity:** Prioritize SPED caseload relief and early behavioral intervention in high-ratio Colorado school districts to reduce downstream justice system entry.

---

## Repository Structure
```text
co-juvenile-justice-crdc-2023-24/
├── README.md                                   # Executive summary, methodology, and policy takeaways
├── crdc_colorado_analysis.sql                  # Master BigQuery SQL script (cleaning, joins, aggregations)
└── data/                                       # Seven cleaned summary & facility-level CSV exports
    ├── 01_referrals_arrests_summary.csv
    ├── 02_suspensions_summary.csv
    ├── 03_co_facilities_detail.csv
    ├── 04_staffing_and_schedules_summary.csv
    ├── 05_retention_by_facility_type.csv
    ├── 06_disability_representation.csv
    └── 07_sped_caseload_ratios.csv
```
