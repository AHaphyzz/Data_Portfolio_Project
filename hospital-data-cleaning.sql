-- checking for duplicates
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


SELECT *
FROM patients;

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

-- cleaning conditions table
SELECT *
FROM conditions;

-- set empty cells to null
UPDATE conditions
SET
    start_date = NULLIF(TRIM(start_date), ''),
    stop_date = NULLIF(TRIM(stop_date), '0000-00-00'),
    patient_id = NULLIF(TRIM(patient_id), ''),
    encounter_id = NULLIF(TRIM(encounter_id), ''),
    treatment_code = NULLIF(TRIM(treatment_code), ''),
    diagnosis = NULLIF(TRIM(diagnosis), '')
;