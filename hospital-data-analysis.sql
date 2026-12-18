-- DATA CLEANUP----
SELECT id, COUNT(*) duplicate_count
FROM encounter
GROUP BY id
HAVING duplicate_count > 1;

SELECT id, COUNT(*) dup_org
FROM organizations
GROUP BY id
HAVING COUNT(*) > 1;

SELECT id, COUNT(*) > 1 dup_entries
FROM providers
GROUP BY id
HAVING COUNT(*) > 1;

SELECT *
FROM encounter
LIMIT 4;

-- checking for null values
SELECT COUNT(*) total_entries,
		SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) missing_id,
        SUM(CASE WHEN organization_id IS NULL THEN 1 ELSE 0 END) missing_orgid,
        SUM(CASE WHEN provider_id IS NULL THEN 1 ELSE 0 END) missing_providerid,
        SUM(CASE WHEN payer_id IS NULL THEN 1 ELSE 0 END) missing_payerid,
        SUM(CASE WHEN patient_id IS NULL THEN 1 ELSE 0 END) missing_patienceid,
        SUM(CASE WHEN start_date IS NULL THEN 1 ELSE 0 END) missing_startdate,
        SUM(CASE WHEN stop_date IS NULL THEN 1 ELSE 0 END) missing_stopdate
FROM encounter;


SELECT COUNT(*),
		SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) missing_id,
        SUM(CASE WHEN org_name IS NULL THEN 1 ELSE 0 END) missing_org_name
FROM organizations;

SELECT COUNT(*),
		SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) missing_id,
        SUM(CASE WHEN provider_name IS NULL THEN 1 ELSE 0 END) missing_provider_name,
         SUM(CASE WHEN speciality IS NULL THEN 1 ELSE 0 END) missing_speciality,
        SUM(CASE WHEN organization_id IS NULL THEN 1 ELSE 0 END) missing_orgid
FROM providers;

-- comfirm all the providers and organizations listed in encunters actually exist
SELECT *
FROM encounter e
JOIN organizations o
ON e.organization_id = o.id
WHERE o.id IS NOT NULL AND e.organization_id IS NULL;

SELECT *
FROM encounter e
JOIN providers p
ON e.provider_id = p.id
WHERE p.id IS NULL AND e.provider_id IS NOT NULL;

-- validating specfic columns
SELECT encounter_class, COUNT(*) total_entries
FROM encounter
GROUP BY 1
ORDER BY 2;

SELECT speciality, COUNT(*) total_providers
FROM providers
GROUP BY 1
ORDER BY 2 DESC;


-- converting datetime to date format
UPDATE patients
SET 
	birth_date = CASE
					WHEN TRIM(birth_date) IN ('0000-00-00', '') 
						THEN NULL 
					ELSE TRIM(birth_date) 
				 END,
	death_date = CASE
					WHEN TRIM(death_date) IN ('0000-00-00', '') 
						THEN NULL 
					ELSE TRIM(death_date) 
				 END;


ALTER TABLE patients
DROP COLUMN ssn,
DROP COLUMN drivers,
DROP COLUMN passport,
DROP COLUMN prefix,
DROP COLUMN suffix,
DROP COLUMN maiden_name,
DROP COLUMN zip_code,
DROP COLUMN latitude,
DROP COLUMN longitude,
DROP COLUMN marital_status;

-- update missing values to null
UPDATE patients
SET
    id = NULLIF(TRIM(id), ''),
    first_name = NULLIF(TRIM(first_name), ''),
    last_name = NULLIF(TRIM(last_name), ''),
    race = NULLIF(TRIM(race), ''),
    ethnicity = NULLIF(TRIM(ethnicity), ''),
    birthplace = NULLIF(TRIM(birthplace), ''),
    address = NULLIF(TRIM(address), ''),
    city = NULLIF(TRIM(city), ''),
    state = NULLIF(TRIM(state), ''),
    county = NULLIF(TRIM(county), ''),
    expenses = NULLIF(TRIM(expenses), ''),
    coverage = NULLIF(TRIM(coverage), '')
;



-- Objective: "Which healthcare organizations and provider record the highest number of patient encounters?"

-- organizations with the highest patient encounter
SELECT org.org_name, org.city, org.state, COUNT(DISTINCT enc.id) patient_encounter 
FROM encounter enc
JOIN organizations org
ON enc.organization_id = org.id
GROUP BY org.org_name, org.city, org.state
ORDER BY patient_encounter DESC;

-- provider with the highest patient encounter
SELECT pro.provider_name provider, pro.speciality speciality, COUNT(DISTINCT enc.id) patient_encounter 
FROM encounter enc
JOIN providers pro
ON enc.provider_id = pro.id
GROUP BY provider, speciality
ORDER BY patient_encounter DESC;

-- Objective 2:  What is the average length of hospital stay?
-- start and stop columns have already been established to have no Null values

-- by organization
SELECT org.org_name, COUNT(*) total_encounters, enc.encounter_class,
	CASE WHEN AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)) >= 1440 THEN ROUND(AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date) / 1440), 2)
		WHEN AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)) >= 60 THEN ROUND(AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date) / 60), 2)
		ELSE ROUND(AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)), 2) 
    END average_length_stay,
    CASE WHEN AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)) >= 1440 THEN 'Days' 
		 WHEN AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)) >= 60 THEN 'Hours'
         ELSE 'Minutes'
    END duration_unit
FROM encounter enc
JOIN organizations org
ON enc.organization_id = org.id
WHERE enc.stop_date >= enc.start_date
GROUP BY 1
ORDER BY 2 DESC;

-- encounter class
SELECT enc.descriptions treatment, COUNT(*) total_encounters, -- enc.descriptions treatment
	CASE WHEN AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)) >= 1440 THEN ROUND(AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date) / 1440), 2)
		WHEN AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)) >= 60 THEN ROUND(AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date) / 60), 2)
		ELSE ROUND(AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)), 2) 
    END average_length_stay,
    CASE WHEN AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)) >= 1440 THEN 'Days' 
		 WHEN AVG(TIMESTAMPDIFF(MINUTE, start_date, stop_date)) >= 60 THEN 'Hours'
         ELSE 'Minutes'
    END duration_unit
FROM encounter enc
JOIN organizations org
ON enc.organization_id = org.id
JOIN providers pro
ON enc.provider_id = pro.id
WHERE enc.stop_date >= enc.start_date
GROUP BY 1
ORDER BY 3 DESC;

-- Overall lenght of stay
SELECT enc.descriptions treatment, COUNT(*) total_encounters,
	CASE
		WHEN SUM(TIMESTAMPDIFF(MINUTE, enc.start_date, enc.stop_date)) >= 1440 
			THEN ROUND(SUM(TIMESTAMPDIFF(MINUTE, enc.start_date, enc.stop_date) / 1440), 2)
		WHEN SUM(TIMESTAMPDIFF(MINUTE, enc.start_date, enc.stop_date)) >= 60 
			THEN ROUND(SUM(TIMESTAMPDIFF(MINUTE, enc.start_date, enc.stop_date) / 60), 2)
		ELSE SUM(TIMESTAMPDIFF(MINUTE, enc.start_date, enc.stop_date)) 
	END total_length_stay,
    CASE 
		WHEN SUM(TIMESTAMPDIFF(MINUTE, enc.start_date, enc.stop_date)) >= 1440 
			THEN 'Days' 
		 WHEN SUM(TIMESTAMPDIFF(MINUTE, start_date, stop_date)) >= 60 
			THEN 'Hours'
         ELSE 'Minutes'
    END duration_unit
FROM encounter enc
JOIN organizations org
ON enc.organization_id = org.id
WHERE enc.stop_date >= enc.start_date
GROUP BY 1
ORDER BY 3 DESC;


-- monthly
SELECT  DATE_FORMAT(start_date, '%Y-%m') AS encounter_month, COUNT(*) total_encounter
FROM encounter
GROUP BY 1
ORDER BY 1 DESC;


-- average monthly stay per encounter class and treatment description
SELECT
    DATE_FORMAT(start_date, '%Y-%m') AS encounter_month,
    encounter_class, descriptions,
    COUNT(*) AS total_encounters
FROM encounter 
WHERE stop_date >= start_date
GROUP BY
    1, 2, 3
ORDER BY total_encounters DESC;

-- Objective 3: Which age groups have the highest admission rates?

-- calculate age and account for deceased px
SELECT enc.patient_id, pat.first_name, pat.last_name, pat.birth_date dob, 
		CASE 
			WHEN pat.death_date IS NOT NULL THEN 'Deceased'
			WHEN (YEAR(CURDATE()) - YEAR(pat.birth_date)) > 74 THEN 'Ederly'
            WHEN (YEAR(CURDATE()) - YEAR(pat.birth_date)) > 59 THEN 'Older Adult'
            WHEN (YEAR(CURDATE()) - YEAR(pat.birth_date)) > 34 THEN 'Middle-aged Adult'
            WHEN (YEAR(CURDATE()) - YEAR(pat.birth_date)) > 17 THEN 'Young Adult'
            WHEN (YEAR(CURDATE()) - YEAR(pat.birth_date)) > 12 THEN 'Teenagers'
            WHEN (YEAR(CURDATE()) - YEAR(pat.birth_date)) > 1 THEN 'Children'
            ELSE 'Infant'
		END age_category, 
	COALESCE(YEAR(pat.death_date), YEAR(CURDATE())) - YEAR(pat.birth_date) AS age,
    pat.death_date date_deceased
FROM patients pat
JOIN encounter enc
ON enc.patient_id = pat.id
-- WHERE COALESCE(YEAR(pat.death_date), YEAR(CURDATE())) - YEAR(pat.birth_date) BETWEEN 0 AND 20
ORDER BY age DESC;

-- ALTERNATIVELY WITH temp table
WITH patient_ages AS (
    SELECT
        enc.patient_id,
        pat.first_name,
        pat.last_name,
        pat.birth_date dob,
        COALESCE(YEAR(pat.death_date), YEAR(CURDATE())) - YEAR(pat.birth_date) age,
        YEAR(pat.death_date) death_year
    FROM patients pat
    JOIN encounter enc
        ON enc.patient_id = pat.id
    WHERE pat.birth_date IS NOT NULL
)
SELECT
    patient_id,
    first_name,
    last_name,
    dob,
    CASE
		WHEN death_year IS NOT NULL THEN 'Deceased'
        WHEN age > 74 THEN 'Elderly'
        WHEN age > 59 THEN 'Older Adult'
        WHEN age > 34 THEN 'Middle-aged Adult'
        WHEN age > 17 THEN 'Young Adult'
        WHEN age > 12 THEN 'Teenagers'
        WHEN age > 1  THEN 'Children'
        ELSE 'Infant'
    END age_category,
    age,
    death_year
FROM patient_ages
ORDER BY age DESC;

-- admission by age group
SELECT COUNT(*) total_encounter,
		-- enc.descriptions,
        -- enc.encounter_class,
		CASE 
			-- WHEN pat.death_date IS NOT NULL THEN 'Deceased'
			WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 74 THEN 'Elderly'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 59 THEN 'Older Adult'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 34 THEN 'Middle-aged Adult'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 17 THEN 'Young Adult'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 12 THEN 'Teenagers'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 1 THEN 'Children'
            ELSE 'Infant'
		END age_category
FROM patients pat
JOIN encounter enc
ON enc.patient_id = pat.id
GROUP BY 2 -- ,3  ,4
ORDER BY 1 DESC;

-- monthy Admission per patient
SELECT DATE_FORMAT(enc.start_date, '%Y-%m') adm_month, enc.patient_id patient, COUNT(*) total_admn, pat.first_name, pat.last_name
FROM patients pat
JOIN encounter enc
ON pat.id = enc.patient_id
WHERE enc.encounter_class LIKE '%inpatient%'
GROUP BY 1,2,4,5
ORDER BY 3 DESC;

-- monthly adm volume per age distribution
SELECT DATE_FORMAT(enc.start_date, '%Y-%m') adm_month, COUNT(*) total_admn,
		CASE
			WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 74 THEN 'Ederly: 75 and Above'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 59 THEN 'Older Adult: 60 - 74'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 34 THEN 'Middle-aged Adult: 35 - 59'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 17 THEN 'Young Adult: 18 - 34 '
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 12 THEN 'Teenagers: 13 - 17'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 1 THEN 'Children: 1 - 12'
            ELSE 'Infants Less than 1'
		END age_at_adm
FROM patients pat
JOIN encounter enc
ON pat.id = enc.patient_id
WHERE enc.encounter_class LIKE '%inpatient%'
GROUP BY 1,3
ORDER BY 2 DESC;


-- adm frequency over calender-12 months period per patient
WITH pat_annual_adm AS (
	SELECT 
			YEAR(enc.start_date) adm_year,
			COUNT(enc.patient_id) total_adm,
            enc.patient_id pat_id
	
	FROM patients pat
	JOIN encounter enc
	ON pat.id = enc.patient_id
	WHERE enc.encounter_class LIKE '%inpatient%'
	GROUP BY adm_year, pat_id
)
    
SELECT
     pat_id,
    CASE
        WHEN total_adm = 1 THEN '1 admission (Single)'
        WHEN total_adm = 2 THEN '2 admissions (Repeat)'
        WHEN total_adm BETWEEN 3 AND 4 THEN '3-4 admissions (Frequent)'
        ELSE '5+ admissions (High-Frequency)'
    END AS frequency_tier,
    adm_year,
    total_adm
FROM pat_annual_adm
GROUP BY
	pat_id, frequency_tier,
    adm_year, total_adm    
ORDER BY
    adm_year DESC,
    frequency_tier DESC;

-- admission frequency by age distribution
WITH age_distr AS (
	SELECT COUNT(*) total_adm,
		-- enc.descriptions,
        -- enc.encounter_class,
        YEAR(enc.start_date) adm_year,
		CASE 
			-- WHEN pat.death_date IS NOT NULL THEN 'Deceased'
			WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 74 THEN 'Elderly'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 59 THEN 'Older Adult'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 34 THEN 'Middle-aged Adult'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 17 THEN 'Young Adult'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 12 THEN 'Teenagers'
            WHEN (YEAR(enc.start_date) - YEAR(pat.birth_date)) > 1 THEN 'Children'
            ELSE 'Infant'
		END age_category
FROM patients pat
JOIN encounter enc
ON enc.patient_id = pat.id
WHERE enc.encounter_class LIKE '%inpatient%'
GROUP BY age_category, adm_year
)
SELECT
     
    CASE
        WHEN total_adm = 1 THEN '1 admission (Single)'
        WHEN total_adm = 2 THEN '2 admissions (Repeat)'
        WHEN total_adm BETWEEN 3 AND 4 THEN '3-4 admissions (Frequent)'
        ELSE '5+ admissions (High-Frequency)'
    END AS frequency_tier,
    adm_year,
    total_adm,
    age_category
FROM age_distr
GROUP BY
	frequency_tier, age_category,
    adm_year, total_adm    
ORDER BY
    adm_year DESC,
    frequency_tier DESC,
    total_adm DESC;

-- objective 4: Percentage of discharged patient readmitted within 30 days
WITH recurrent_adm AS (
	SELECT 
		patient_id pat_id, 
		start_date adm_date, stop_date discharge_date,
        LEAD(start_date) OVER (PARTITION BY patient_id ORDER BY start_date, id) next_adm_date
	FROM encounter
	WHERE encounter_class LIKE '%inpatient%' 
)

SELECT pat_id, adm_date, discharge_date, next_adm_date,
	   CASE
			WHEN TIMESTAMPDIFF(MINUTE, adm_date, next_adm_date) < 60 THEN TIMESTAMPDIFF(MINUTE, adm_date, next_adm_date)
			WHEN TIMESTAMPDIFF(HOUR, adm_date, next_adm_date) < 48 THEN TIMESTAMPDIFF(HOUR, adm_date, next_adm_date)
            ELSE TIMESTAMPDIFF(DAY, adm_date, next_adm_date)
		END duration_next_adm,
        CASE 
			 WHEN TIMESTAMPDIFF(MINUTE, adm_date, next_adm_date) < 60 THEN 'Minutes'
             WHEN TIMESTAMPDIFF(HOUR, adm_date, next_adm_date) < 48 THEN 'Hours'
             ELSE 'Days'
		END unit
FROM recurrent_adm
WHERE next_adm_date IS NOT NULL
HAVING duration_next_adm <= 30 and unit LIKE '%Days%'
ORDER BY duration_next_adm DESC
;
