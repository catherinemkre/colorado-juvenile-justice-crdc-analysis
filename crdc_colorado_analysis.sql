-- 01. Referrals & Arrests Summary
WITH clean_enrollment AS (
  SELECT
    COMBOKEY,
    (CASE WHEN TOT_ENR_M > 0 THEN TOT_ENR_M ELSE 0 END) +
    (CASE WHEN TOT_ENR_F > 0 THEN TOT_ENR_F ELSE 0 END) +
    (CASE WHEN TOT_ENR_X > 0 THEN TOT_ENR_X ELSE 0 END) AS total_students
  FROM `catherinepractice.crdc_2023_24.enrollment`
),

clean_referrals_arrests AS (
  SELECT
    COMBOKEY,
    -- 1. Unduplicated Students Referred to Law Enforcement (Without Disabilities + IDEA)
    (CASE WHEN TOT_DISCWODIS_REF_M > 0 THEN TOT_DISCWODIS_REF_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_REF_F > 0 THEN TOT_DISCWODIS_REF_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_REF_X > 0 THEN TOT_DISCWODIS_REF_X ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_REF_IDEA_M > 0 THEN TOT_DISCWDIS_REF_IDEA_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_REF_IDEA_F > 0 THEN TOT_DISCWDIS_REF_IDEA_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_REF_IDEA_X > 0 THEN TOT_DISCWDIS_REF_IDEA_X ELSE 0 END) AS students_referred,

    -- Breakdown: IDEA Students Referred (High value for DYS/CDE stakeholders)
    (CASE WHEN TOT_DISCWDIS_REF_IDEA_M > 0 THEN TOT_DISCWDIS_REF_IDEA_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_REF_IDEA_F > 0 THEN TOT_DISCWDIS_REF_IDEA_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_REF_IDEA_X > 0 THEN TOT_DISCWDIS_REF_IDEA_X ELSE 0 END) AS idea_students_referred,

    -- 2. Total Referral Instances (WODIS + IDEA + 504)
    (CASE WHEN SCH_REFINSTANCES_WODIS > 0 THEN SCH_REFINSTANCES_WODIS ELSE 0 END) +
    (CASE WHEN SCH_REFINSTANCES_IDEA > 0 THEN SCH_REFINSTANCES_IDEA ELSE 0 END) +
    (CASE WHEN SCH_REFINSTANCES_504 > 0 THEN SCH_REFINSTANCES_504 ELSE 0 END) AS total_referral_instances,

    -- 3. Unduplicated Students Subjected to School-Related Arrest (Without Disabilities + IDEA)
    (CASE WHEN TOT_DISCWODIS_ARR_M > 0 THEN TOT_DISCWODIS_ARR_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_ARR_F > 0 THEN TOT_DISCWODIS_ARR_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_ARR_X > 0 THEN TOT_DISCWODIS_ARR_X ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_ARR_IDEA_M > 0 THEN TOT_DISCWDIS_ARR_IDEA_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_ARR_IDEA_F > 0 THEN TOT_DISCWDIS_ARR_IDEA_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_ARR_IDEA_X > 0 THEN TOT_DISCWDIS_ARR_IDEA_X ELSE 0 END) AS students_arrested,

    -- Breakdown: IDEA Students Arrested
    (CASE WHEN TOT_DISCWDIS_ARR_IDEA_M > 0 THEN TOT_DISCWDIS_ARR_IDEA_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_ARR_IDEA_F > 0 THEN TOT_DISCWDIS_ARR_IDEA_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_ARR_IDEA_X > 0 THEN TOT_DISCWDIS_ARR_IDEA_X ELSE 0 END) AS idea_students_arrested,

    -- 4. Total Arrest Instances (WODIS + IDEA + 504)
    (CASE WHEN SCH_ARRINSTANCES_WODIS > 0 THEN SCH_ARRINSTANCES_WODIS ELSE 0 END) +
    (CASE WHEN SCH_ARRINSTANCES_IDEA > 0 THEN SCH_ARRINSTANCES_IDEA ELSE 0 END) +
    (CASE WHEN SCH_ARRINSTANCES_504 > 0 THEN SCH_ARRINSTANCES_504 ELSE 0 END) AS total_arrest_instances

  FROM `catherinepractice.crdc_2023_24.referrals_and_arrests`
)

SELECT
  CASE 
    WHEN sc.LEA_STATE = 'CO' THEN 'Colorado' 
    ELSE 'National (Other States)' 
  END AS region,
  CASE 
    WHEN sc.SCH_JUST_IND = TRUE THEN 'Juvenile Justice Facility' 
    ELSE 'Traditional School' 
  END AS school_type,
  COUNT(DISTINCT sc.COMBOKEY) AS school_count,
  SUM(enr.total_students) AS total_enrollment,

  -- Raw Counts
  SUM(ra.students_referred) AS total_students_referred,
  SUM(ra.total_referral_instances) AS total_referral_instances,
  SUM(ra.students_arrested) AS total_students_arrested,
  SUM(ra.total_arrest_instances) AS total_arrest_instances,

  -- Per-1,000 Student Rates (Safe division using NULLIF)
  ROUND(SAFE_DIVIDE(SUM(ra.students_referred), SUM(enr.total_students)) * 1000, 2) AS referred_students_per_1k,
  ROUND(SAFE_DIVIDE(SUM(ra.total_referral_instances), SUM(enr.total_students)) * 1000, 2) AS referral_instances_per_1k,
  ROUND(SAFE_DIVIDE(SUM(ra.students_arrested), SUM(enr.total_students)) * 1000, 2) AS arrested_students_per_1k,
  ROUND(SAFE_DIVIDE(SUM(ra.total_arrest_instances), SUM(enr.total_students)) * 1000, 2) AS arrest_instances_per_1k

FROM `catherinepractice.crdc_2023_24.school_characteristics` AS sc
INNER JOIN clean_enrollment AS enr
  ON sc.COMBOKEY = enr.COMBOKEY
INNER JOIN clean_referrals_arrests AS ra
  ON sc.COMBOKEY = ra.COMBOKEY
GROUP BY
  region,
  school_type
ORDER BY
  school_type,
  region

--02_suspensions_summary
WITH clean_enrollment AS (
  SELECT
    COMBOKEY,
    (CASE WHEN TOT_ENR_M > 0 THEN TOT_ENR_M ELSE 0 END) +
    (CASE WHEN TOT_ENR_F > 0 THEN TOT_ENR_F ELSE 0 END) +
    (CASE WHEN TOT_ENR_X > 0 THEN TOT_ENR_X ELSE 0 END) AS total_students
  FROM `catherinepractice.crdc_2023_24.enrollment`
),

clean_suspensions AS (
  SELECT
    COMBOKEY,
    -- 1. Unduplicated Students with In-School Suspension (WODIS + IDEA)
    (CASE WHEN TOT_DISCWODIS_ISS_M > 0 THEN TOT_DISCWODIS_ISS_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_ISS_F > 0 THEN TOT_DISCWODIS_ISS_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_ISS_X > 0 THEN TOT_DISCWODIS_ISS_X ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_ISS_IDEA_M > 0 THEN TOT_DISCWDIS_ISS_IDEA_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_ISS_IDEA_F > 0 THEN TOT_DISCWDIS_ISS_IDEA_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_ISS_IDEA_X > 0 THEN TOT_DISCWDIS_ISS_IDEA_X ELSE 0 END) AS students_iss,

    -- 2. Unduplicated Students with Out-of-School Suspension (Single + Multiple, WODIS + IDEA)
    (CASE WHEN TOT_DISCWODIS_SINGOOS_M > 0 THEN TOT_DISCWODIS_SINGOOS_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_SINGOOS_F > 0 THEN TOT_DISCWODIS_SINGOOS_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_SINGOOS_X > 0 THEN TOT_DISCWODIS_SINGOOS_X ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_SINGOOS_IDEA_M > 0 THEN TOT_DISCWDIS_SINGOOS_IDEA_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_SINGOOS_IDEA_F > 0 THEN TOT_DISCWDIS_SINGOOS_IDEA_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_SINGOOS_IDEA_X > 0 THEN TOT_DISCWDIS_SINGOOS_IDEA_X ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_MULTOOS_M > 0 THEN TOT_DISCWODIS_MULTOOS_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_MULTOOS_F > 0 THEN TOT_DISCWODIS_MULTOOS_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWODIS_MULTOOS_X > 0 THEN TOT_DISCWODIS_MULTOOS_X ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_MULTOOS_IDEA_M > 0 THEN TOT_DISCWDIS_MULTOOS_IDEA_M ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_MULTOOS_IDEA_F > 0 THEN TOT_DISCWDIS_MULTOOS_IDEA_F ELSE 0 END) +
    (CASE WHEN TOT_DISCWDIS_MULTOOS_IDEA_X > 0 THEN TOT_DISCWDIS_MULTOOS_IDEA_X ELSE 0 END) AS students_oos,

    -- 3. Total OOS Suspension Instances (WODIS + IDEA + 504)
    (CASE WHEN SCH_OOSINSTANCES_WODIS > 0 THEN SCH_OOSINSTANCES_WODIS ELSE 0 END) +
    (CASE WHEN SCH_OOSINSTANCES_IDEA > 0 THEN SCH_OOSINSTANCES_IDEA ELSE 0 END) +
    (CASE WHEN SCH_OOSINSTANCES_504 > 0 THEN SCH_OOSINSTANCES_504 ELSE 0 END) AS total_oos_instances,

    -- 4. Total Instructional Days Missed due to OOS (All Students)
    (CASE WHEN TOT_DAYSMISSED_M > 0 THEN TOT_DAYSMISSED_M ELSE 0 END) +
    (CASE WHEN TOT_DAYSMISSED_F > 0 THEN TOT_DAYSMISSED_F ELSE 0 END) +
    (CASE WHEN TOT_DAYSMISSED_X > 0 THEN TOT_DAYSMISSED_X ELSE 0 END) AS total_days_missed

  FROM `catherinepractice.crdc_2023_24.suspensions`
)

SELECT
  CASE 
    WHEN sc.LEA_STATE = 'CO' THEN 'Colorado' 
    ELSE 'National (Other States)' 
  END AS region,
  CASE 
    WHEN sc.SCH_JUST_IND = TRUE THEN 'Juvenile Justice Facility' 
    ELSE 'Traditional School' 
  END AS school_type,
  COUNT(DISTINCT sc.COMBOKEY) AS school_count,
  SUM(enr.total_students) AS total_enrollment,

  -- Raw Counts
  SUM(susp.students_iss) AS total_students_iss,
  SUM(susp.students_oos) AS total_students_oos,
  SUM(susp.total_oos_instances) AS total_oos_instances,
  SUM(susp.total_days_missed) AS total_days_missed,

  -- Per-1,000 Student Rates
  ROUND(SAFE_DIVIDE(SUM(susp.students_iss), SUM(enr.total_students)) * 1000, 2) AS iss_students_per_1k,
  ROUND(SAFE_DIVIDE(SUM(susp.students_oos), SUM(enr.total_students)) * 1000, 2) AS oos_students_per_1k,
  ROUND(SAFE_DIVIDE(SUM(susp.total_oos_instances), SUM(enr.total_students)) * 1000, 2) AS oos_instances_per_1k,
  ROUND(SAFE_DIVIDE(SUM(susp.total_days_missed), SUM(enr.total_students)) * 1000, 2) AS days_missed_per_1k

FROM `catherinepractice.crdc_2023_24.school_characteristics` AS sc
INNER JOIN clean_enrollment AS enr
  ON sc.COMBOKEY = enr.COMBOKEY
INNER JOIN clean_suspensions AS susp
  ON sc.COMBOKEY = susp.COMBOKEY
GROUP BY
  region,
  school_type
ORDER BY
  school_type,
  region

--03_co_facilities_detail
SELECT
  -- Formatted 12-digit string ID for Tableau Public exports
  LPAD(CAST(sc.COMBOKEY AS STRING), 12, '0') AS combokey_str,
  sc.LEA_NAME AS district_or_agency,
  sc.SCH_NAME AS facility_name,

  -- 1. Enrollment
  (CASE WHEN enr.TOT_ENR_M > 0 THEN enr.TOT_ENR_M ELSE 0 END) +
  (CASE WHEN enr.TOT_ENR_F > 0 THEN enr.TOT_ENR_F ELSE 0 END) +
  (CASE WHEN enr.TOT_ENR_X > 0 THEN enr.TOT_ENR_X ELSE 0 END) AS total_enrollment,

  -- 2. Justice Facility Instructional Schedule & Type
  jf.SCH_JJTYPE AS facility_type_code,
  CASE WHEN jf.SCH_JJSYDAYS > 0 THEN jf.SCH_JJSYDAYS ELSE NULL END AS school_year_days,
  CASE WHEN jf.SCH_JJHOURS > 0 THEN jf.SCH_JJHOURS ELSE NULL END AS instructional_hours_per_week,

  -- 3. Length of Stay Participant Counts (Cumulative Youth Served Across Year)
  (CASE WHEN jf.SCH_JJPART_LT15 > 0 THEN jf.SCH_JJPART_LT15 ELSE 0 END) +
  (CASE WHEN jf.SCH_JJPART_15T30 > 0 THEN jf.SCH_JJPART_15T30 ELSE 0 END) +
  (CASE WHEN jf.SCH_JJPART_31T90 > 0 THEN jf.SCH_JJPART_31T90 ELSE 0 END) +
  (CASE WHEN jf.SCH_JJPART_91T180 > 0 THEN jf.SCH_JJPART_91T180 ELSE 0 END) +
  (CASE WHEN jf.SCH_JJPART_OV180 > 0 THEN jf.SCH_JJPART_OV180 ELSE 0 END) AS total_youth_served_yr,
  CASE WHEN jf.SCH_JJPART_OV180 > 0 THEN jf.SCH_JJPART_OV180 ELSE 0 END AS youth_stay_over_180_days,

  -- 4. Suspensions (Classroom Removals) & Days Missed
  (CASE WHEN susp.TOT_DISCWODIS_SINGOOS_M > 0 THEN susp.TOT_DISCWODIS_SINGOOS_M ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWODIS_SINGOOS_F > 0 THEN susp.TOT_DISCWODIS_SINGOOS_F ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWODIS_SINGOOS_X > 0 THEN susp.TOT_DISCWODIS_SINGOOS_X ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWDIS_SINGOOS_IDEA_M > 0 THEN susp.TOT_DISCWDIS_SINGOOS_IDEA_M ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWDIS_SINGOOS_IDEA_F > 0 THEN susp.TOT_DISCWDIS_SINGOOS_IDEA_F ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWDIS_SINGOOS_IDEA_X > 0 THEN susp.TOT_DISCWDIS_SINGOOS_IDEA_X ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWODIS_MULTOOS_M > 0 THEN susp.TOT_DISCWODIS_MULTOOS_M ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWODIS_MULTOOS_F > 0 THEN susp.TOT_DISCWODIS_MULTOOS_F ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWODIS_MULTOOS_X > 0 THEN susp.TOT_DISCWODIS_MULTOOS_X ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWDIS_MULTOOS_IDEA_M > 0 THEN susp.TOT_DISCWDIS_MULTOOS_IDEA_M ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWDIS_MULTOOS_IDEA_F > 0 THEN susp.TOT_DISCWDIS_MULTOOS_IDEA_F ELSE 0 END) +
  (CASE WHEN susp.TOT_DISCWDIS_MULTOOS_IDEA_X > 0 THEN susp.TOT_DISCWDIS_MULTOOS_IDEA_X ELSE 0 END) AS students_oos,

  (CASE WHEN susp.SCH_OOSINSTANCES_WODIS > 0 THEN susp.SCH_OOSINSTANCES_WODIS ELSE 0 END) +
  (CASE WHEN susp.SCH_OOSINSTANCES_IDEA > 0 THEN susp.SCH_OOSINSTANCES_IDEA ELSE 0 END) +
  (CASE WHEN susp.SCH_OOSINSTANCES_504 > 0 THEN susp.SCH_OOSINSTANCES_504 ELSE 0 END) AS total_oos_instances,

  (CASE WHEN susp.TOT_DAYSMISSED_M > 0 THEN susp.TOT_DAYSMISSED_M ELSE 0 END) +
  (CASE WHEN susp.TOT_DAYSMISSED_F > 0 THEN susp.TOT_DAYSMISSED_F ELSE 0 END) +
  (CASE WHEN susp.TOT_DAYSMISSED_X > 0 THEN susp.TOT_DAYSMISSED_X ELSE 0 END) AS total_days_missed,

  -- 5. Staffing FTEs
  ROUND(CASE WHEN sup.SCH_FTETEACH_TOT > 0 THEN sup.SCH_FTETEACH_TOT ELSE 0 END, 1) AS fte_teachers_tot,
  ROUND(CASE WHEN sup.SCH_FTETEACH_CERT > 0 THEN sup.SCH_FTETEACH_CERT ELSE 0 END, 1) AS fte_teachers_cert,
  ROUND(CASE WHEN sup.SCH_FTETEACH_SPEDCERT > 0 THEN sup.SCH_FTETEACH_SPEDCERT ELSE 0 END, 1) AS fte_teachers_spedcert,
  ROUND(CASE WHEN sup.SCH_FTECOUNSELORS > 0 THEN sup.SCH_FTECOUNSELORS ELSE 0 END, 1) AS fte_counselors,
  ROUND(CASE WHEN sup.SCH_FTESERVICES_PSY > 0 THEN sup.SCH_FTESERVICES_PSY ELSE 0 END, 1) AS fte_psychologists,
  ROUND(CASE WHEN sup.SCH_FTESERVICES_SOC > 0 THEN sup.SCH_FTESERVICES_SOC ELSE 0 END, 1) AS fte_social_workers,
  ROUND(CASE WHEN sup.SCH_FTESERVICES_NUR > 0 THEN sup.SCH_FTESERVICES_NUR ELSE 0 END, 1) AS fte_nurses

FROM `catherinepractice.crdc_2023_24.school_characteristics` AS sc
INNER JOIN `catherinepractice.crdc_2023_24.enrollment` AS enr
  ON sc.COMBOKEY = enr.COMBOKEY
INNER JOIN `catherinepractice.crdc_2023_24.justice_facilities` AS jf
  ON sc.COMBOKEY = jf.COMBOKEY
INNER JOIN `catherinepractice.crdc_2023_24.suspensions` AS susp
  ON sc.COMBOKEY = susp.COMBOKEY
INNER JOIN `catherinepractice.crdc_2023_24.school_support` AS sup
  ON sc.COMBOKEY = sup.COMBOKEY
WHERE sc.LEA_STATE = 'CO'
  AND sc.SCH_JUST_IND = TRUE
ORDER BY
  total_enrollment DESC,
  facility_name

--04_staffing_and_schedules_summary
WITH clean_enrollment AS (
  SELECT
    COMBOKEY,
    (CASE WHEN TOT_ENR_M > 0 THEN TOT_ENR_M ELSE 0 END) +
    (CASE WHEN TOT_ENR_F > 0 THEN TOT_ENR_F ELSE 0 END) +
    (CASE WHEN TOT_ENR_X > 0 THEN TOT_ENR_X ELSE 0 END) AS total_students
  FROM `catherinepractice.crdc_2023_24.enrollment`
),

clean_support AS (
  SELECT
    COMBOKEY,
    -- Teaching Staff & Instability FTEs
    CASE WHEN SCH_FTETEACH_TOT > 0 THEN SCH_FTETEACH_TOT ELSE 0 END AS fte_teachers_tot,
    CASE WHEN SCH_FTETEACH_CERT > 0 THEN SCH_FTETEACH_CERT ELSE 0 END AS fte_teachers_cert,
    CASE WHEN SCH_FTETEACH_NOTCERT > 0 THEN SCH_FTETEACH_NOTCERT ELSE 0 END AS fte_teachers_notcert,
    CASE WHEN SCH_FTETEACH_SPEDCERT > 0 THEN SCH_FTETEACH_SPEDCERT ELSE 0 END AS fte_teachers_spedcert,
    CASE WHEN SCH_FTETEACH_ABSENT > 0 THEN SCH_FTETEACH_ABSENT ELSE 0 END AS fte_teachers_absent,

    -- Student Support Services FTEs
    CASE WHEN SCH_FTECOUNSELORS > 0 THEN SCH_FTECOUNSELORS ELSE 0 END AS fte_counselors,
    CASE WHEN SCH_FTESERVICES_NUR > 0 THEN SCH_FTESERVICES_NUR ELSE 0 END AS fte_nurses,
    CASE WHEN SCH_FTESERVICES_PSY > 0 THEN SCH_FTESERVICES_PSY ELSE 0 END AS fte_psychologists,
    CASE WHEN SCH_FTESERVICES_SOC > 0 THEN SCH_FTESERVICES_SOC ELSE 0 END AS fte_social_workers,
    (CASE WHEN SCH_FTECOUNSELORS > 0 THEN SCH_FTECOUNSELORS ELSE 0 END) +
    (CASE WHEN SCH_FTESERVICES_PSY > 0 THEN SCH_FTESERVICES_PSY ELSE 0 END) +
    (CASE WHEN SCH_FTESERVICES_SOC > 0 THEN SCH_FTESERVICES_SOC ELSE 0 END) AS fte_mental_health_tot,

    -- Security & Law Enforcement FTEs
    CASE WHEN SCH_FTESECURITY_LEO > 0 THEN SCH_FTESECURITY_LEO ELSE 0 END AS fte_leo,
    CASE WHEN SCH_FTESECURITY_GUA > 0 THEN SCH_FTESECURITY_GUA ELSE 0 END AS fte_guards
  FROM `catherinepractice.crdc_2023_24.school_support`
),

clean_jf AS (
  SELECT
    COMBOKEY,
    CASE WHEN SCH_JJSYDAYS > 0 THEN SCH_JJSYDAYS ELSE NULL END AS jj_school_days,
    CASE WHEN SCH_JJHOURS > 0 THEN SCH_JJHOURS ELSE NULL END AS jj_weekly_hours
  FROM `catherinepractice.crdc_2023_24.justice_facilities`
)

SELECT
  CASE 
    WHEN sc.LEA_STATE = 'CO' THEN 'Colorado' 
    ELSE 'National (Other States)' 
  END AS region,
  CASE 
    WHEN sc.SCH_JUST_IND = TRUE THEN 'Juvenile Justice Facility' 
    ELSE 'Traditional School' 
  END AS school_type,
  COUNT(DISTINCT sc.COMBOKEY) AS school_count,
  SUM(enr.total_students) AS total_enrollment,

  -- Teacher Certification, Uncertified/Sub Rate & Chronic Absence Rate
  ROUND(SUM(sup.fte_teachers_tot), 1) AS total_teacher_fte,
  ROUND(SAFE_DIVIDE(SUM(sup.fte_teachers_cert), SUM(sup.fte_teachers_tot)) * 100, 1) AS pct_teachers_certified,
  ROUND(SAFE_DIVIDE(SUM(sup.fte_teachers_notcert), SUM(sup.fte_teachers_tot)) * 100, 1) AS pct_teachers_not_cert,
  ROUND(SAFE_DIVIDE(SUM(sup.fte_teachers_spedcert), SUM(sup.fte_teachers_tot)) * 100, 1) AS pct_teachers_sped_cert,
  ROUND(SUM(sup.fte_teachers_absent), 1) AS fte_teachers_absent_gt10d,
  ROUND(SAFE_DIVIDE(SUM(sup.fte_teachers_absent), SUM(sup.fte_teachers_tot)) * 100, 1) AS pct_teachers_absent_gt10d,
  ROUND(SAFE_DIVIDE(SUM(enr.total_students), SUM(sup.fte_teachers_tot)), 1) AS students_per_teacher,

  -- Student-to-Support Ratios
  ROUND(SAFE_DIVIDE(SUM(enr.total_students), SUM(sup.fte_counselors)), 1) AS students_per_counselor,
  ROUND(SAFE_DIVIDE(SUM(enr.total_students), SUM(sup.fte_mental_health_tot)), 1) AS students_per_mental_health_fte,
  ROUND(SAFE_DIVIDE(SUM(enr.total_students), SUM(sup.fte_nurses)), 1) AS students_per_nurse,

  -- Security FTEs
  ROUND(SUM(sup.fte_leo), 1) AS total_leo_fte,
  ROUND(SUM(sup.fte_guards), 1) AS total_guard_fte,

  -- Justice Facility Averages (NULL for Traditional Schools)
  ROUND(AVG(jf.jj_school_days), 1) AS avg_jj_school_days,
  ROUND(AVG(jf.jj_weekly_hours), 1) AS avg_jj_weekly_hours

FROM `catherinepractice.crdc_2023_24.school_characteristics` AS sc
INNER JOIN clean_enrollment AS enr
  ON sc.COMBOKEY = enr.COMBOKEY
INNER JOIN clean_support AS sup
  ON sc.COMBOKEY = sup.COMBOKEY
LEFT JOIN clean_jf AS jf
  ON sc.COMBOKEY = jf.COMBOKEY
GROUP BY
  region,
  school_type
ORDER BY
  school_type,
  region

--05_retention_by_facility_type
SELECT
  CASE WHEN sc.LEA_STATE = 'CO' THEN 'Colorado' ELSE 'National (Other States)' END AS region,
  jf.SCH_JJTYPE AS facility_type,
  COUNT(DISTINCT sc.COMBOKEY) AS facility_count,
  SUM(CASE WHEN sup.SCH_TEACHERS_PREV_TOT > 0 THEN sup.SCH_TEACHERS_PREV_TOT ELSE 0 END) AS prev_yr_teachers,
  SUM((CASE WHEN sup.TOT_TEACHERS_CURR_M > 0 THEN sup.TOT_TEACHERS_CURR_M ELSE 0 END) +
      (CASE WHEN sup.TOT_TEACHERS_CURR_F > 0 THEN sup.TOT_TEACHERS_CURR_F ELSE 0 END)) AS curr_yr_teachers,
  ROUND(SAFE_DIVIDE(
    SUM(CASE WHEN sup.SCH_FTETEACH_NOTCERT > 0 THEN sup.SCH_FTETEACH_NOTCERT ELSE 0 END),
    SUM(CASE WHEN sup.SCH_FTETEACH_TOT > 0 THEN sup.SCH_FTETEACH_TOT ELSE 0 END)
  ) * 100, 1) AS pct_not_certified,
  ROUND(SAFE_DIVIDE(
    SUM(CASE WHEN sup.SCH_FTETEACH_ABSENT > 0 THEN sup.SCH_FTETEACH_ABSENT ELSE 0 END),
    SUM(CASE WHEN sup.SCH_FTETEACH_TOT > 0 THEN sup.SCH_FTETEACH_TOT ELSE 0 END)
  ) * 100, 1) AS pct_absent_gt10d
FROM `catherinepractice.crdc_2023_24.school_characteristics` AS sc
INNER JOIN `catherinepractice.crdc_2023_24.justice_facilities` AS jf
  ON sc.COMBOKEY = jf.COMBOKEY
INNER JOIN `catherinepractice.crdc_2023_24.school_support` AS sup
  ON sc.COMBOKEY = sup.COMBOKEY
WHERE sc.SCH_JUST_IND = TRUE
GROUP BY region, facility_type
ORDER BY region, facility_type

--06_disability_representation
WITH clean_disability_enr AS (
  SELECT
    COMBOKEY,
    -- Total Enrollment
    (CASE WHEN TOT_ENR_M > 0 THEN TOT_ENR_M ELSE 0 END) +
    (CASE WHEN TOT_ENR_F > 0 THEN TOT_ENR_F ELSE 0 END) +
    (CASE WHEN TOT_ENR_X > 0 THEN TOT_ENR_X ELSE 0 END) AS total_students,

    -- IDEA (IEP) Enrollment
    (CASE WHEN TOT_IDEAENR_M > 0 THEN TOT_IDEAENR_M ELSE 0 END) +
    (CASE WHEN TOT_IDEAENR_F > 0 THEN TOT_IDEAENR_F ELSE 0 END) +
    (CASE WHEN TOT_IDEAENR_X > 0 THEN TOT_IDEAENR_X ELSE 0 END) AS idea_students,

    -- Section 504 Enrollment
    (CASE WHEN TOT_504ENR_M > 0 THEN TOT_504ENR_M ELSE 0 END) +
    (CASE WHEN TOT_504ENR_F > 0 THEN TOT_504ENR_F ELSE 0 END) +
    (CASE WHEN TOT_504ENR_X > 0 THEN TOT_504ENR_X ELSE 0 END) AS sec504_students
  FROM `catherinepractice.crdc_2023_24.enrollment`
)

SELECT
  CASE 
    WHEN sc.LEA_STATE = 'CO' THEN 'Colorado' 
    ELSE 'National (Other States)' 
  END AS region,
  CASE 
    WHEN sc.SCH_JUST_IND = TRUE THEN 'Juvenile Justice Facility' 
    ELSE 'Traditional School' 
  END AS school_type,
  COUNT(DISTINCT sc.COMBOKEY) AS school_count,
  SUM(enr.total_students) AS total_enrollment,
  SUM(enr.idea_students) AS total_idea_enrollment,
  SUM(enr.sec504_students) AS total_504_enrollment,

  -- Percentage of Total Enrollment
  ROUND(SAFE_DIVIDE(SUM(enr.idea_students), SUM(enr.total_students)) * 100, 1) AS pct_idea,
  ROUND(SAFE_DIVIDE(SUM(enr.sec504_students), SUM(enr.total_students)) * 100, 1) AS pct_504,
  ROUND(SAFE_DIVIDE(SUM(enr.idea_students) + SUM(enr.sec504_students), SUM(enr.total_students)) * 100, 1) AS pct_any_disability

FROM `catherinepractice.crdc_2023_24.school_characteristics` AS sc
INNER JOIN clean_disability_enr AS enr
  ON sc.COMBOKEY = enr.COMBOKEY
GROUP BY
  region,
  school_type
ORDER BY
  school_type,
  region

--07_sped_caseload_ratios
WITH clean_enr AS (
  SELECT
    COMBOKEY,
    (CASE WHEN TOT_IDEAENR_M > 0 THEN TOT_IDEAENR_M ELSE 0 END) +
    (CASE WHEN TOT_IDEAENR_F > 0 THEN TOT_IDEAENR_F ELSE 0 END) +
    (CASE WHEN TOT_IDEAENR_X > 0 THEN TOT_IDEAENR_X ELSE 0 END) AS idea_students
  FROM `catherinepractice.crdc_2023_24.enrollment`
),

clean_sped_staff AS (
  SELECT
    COMBOKEY,
    CASE WHEN SCH_FTETEACH_SPEDCERT > 0 THEN SCH_FTETEACH_SPEDCERT ELSE 0 END AS fte_sped_cert
  FROM `catherinepractice.crdc_2023_24.school_support`
)

SELECT
  CASE WHEN sc.LEA_STATE = 'CO' THEN 'Colorado' ELSE 'National (Other States)' END AS region,
  CASE WHEN sc.SCH_JUST_IND = TRUE THEN 'Juvenile Justice Facility' ELSE 'Traditional School' END AS school_type,
  SUM(enr.idea_students) AS total_idea_students,
  ROUND(SUM(stf.fte_sped_cert), 1) AS total_sped_cert_fte,
  ROUND(SAFE_DIVIDE(SUM(enr.idea_students), SUM(stf.fte_sped_cert)), 1) AS idea_students_per_sped_fte
FROM `catherinepractice.crdc_2023_24.school_characteristics` AS sc
INNER JOIN clean_enr AS enr
  ON sc.COMBOKEY = enr.COMBOKEY
INNER JOIN clean_sped_staff AS stf
  ON sc.COMBOKEY = stf.COMBOKEY
GROUP BY region, school_type
ORDER BY school_type, region
