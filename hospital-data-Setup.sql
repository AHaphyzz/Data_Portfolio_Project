-- -enabling local infile
SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;


#---------------CREATING TABLES------------#
CREATE TABLE IF NOT EXISTS encounter (
    id VARCHAR(10),
    start_date DATETIME NULL,
    stop_date DATETIME NULL,
    patient_id VARCHAR(250)NULL,
    organization_id VARCHAR(250) NULL,
    provider_id VARCHAR(250) NULL,
    payer_id VARCHAR(250) NULL,
    encounter_class TEXT NULL,
    description_code BIGINT NULL,
    descriptions TEXT NULL,
    base_encounter_cost DECIMAL(10, 2) NULL,
    total_claim_cost DECIMAL(10, 2) NULL,
    payer_coverage DECIMAL(10, 2) NULL,
    reason_code VARCHAR(50) NULL,
    reason_description TEXT NULL
);



#------------IMPORTING CSV FILE-----------#
LOAD DATA LOCAL INFILE 'C:/Users/USER/Desktop/SQL/PORTFOLIO_PROJECTS/sample_patient_data-csv/encounters.csv'
INTO TABLE encounter
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
( 
    @id,
    @start_date,
    @stop_date,
    @patient_id,
    @organization_id,
    @provider_id,
    @payer_id,
    @encounter_class,
    @description_code,
    @descriptions,
    @base_encounter_cost,
    @total_claim_cost,
    @payer_coverage,
    @reason_code,
    @reason_description
)
SET
    id = NULLIF(TRIM(@id), ''),
	start_date = STR_TO_DATE(NULLIF(REPLACE(REPLACE(TRIM(@start_date), 'T', ' '), 'Z', ''), ''),'%Y-%m-%d %H:%i:%s'),
    stop_date = STR_TO_DATE(NULLIF(REPLACE(REPLACE(TRIM(@stop_date), 'T', ' '), 'Z', ''), ''),'%Y-%m-%d %H:%i:%s'),
    patient_id = NULLIF(TRIM(@patient_id), ''),
    organization_id = NULLIF(TRIM(@organization_id), ''),
    provider_id = NULLIF(TRIM(@provider_id), ''),
    payer_id = NULLIF(TRIM(@payer_id), ''),
    encounter_class = NULLIF(TRIM(@encounter_class), ''),
    description_code = NULLIF(TRIM(@description_code), ''),
    descriptions = NULLIF(TRIM(@descriptions), ''),
    base_encounter_cost = NULLIF(TRIM(@base_encounter_cost), ''),
    total_claim_cost = NULLIF(TRIM(@total_claim_cost), ''),
    payer_coverage = NULLIF(TRIM(@payer_coverage), ''),
    reason_code = NULLIF(TRIM(@reason_code), ''),
    reason_description = NULLIF(TRIM(@reason_description), '');


CREATE TABLE IF NOT EXISTS organizations (
	id VARCHAR(100) NULL,
    org_name TEXT NULL,
    address VARCHAR(250) NULL,
    city TEXT NULL,
    state TEXT NULL,
    zip_code INT NULL,
    latitude DECIMAL(9,6) NULL,
    longitude DECIMAL(9,6) NULL,
    phone BIGINT NULL,
    revenue INT NULL,
    utilization INT NULL    
);

#------------IMPORTING CSV FILE-----------#
LOAD DATA LOCAL INFILE 'C:/Users/USER/Desktop/SQL/PORTFOLIO_PROJECTS/sample_patient_data-csv/organizations.csv'
INTO TABLE organizations
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    @id,
    @org_name,
    @address,
    @city,
    @state,
    @zip_code,
    @latitude,
    @longitude,
    @phone,
    @revenue,
    @utilization  
)
SET
    id = NULLIF(TRIM(@id), ''),
	org_name = NULLIF(TRIM(@org_name), ' '),
    address = NULLIF(TRIM(@address), ' '),
    city = NULLIF(TRIM(@city), ''),
    state = NULLIF(TRIM(@state), ''),
    zip_code = NULLIF(TRIM(@zip_code), ''),
    latitude = NULLIF(TRIM(@latitude), ''),
    longitude = NULLIF(TRIM(@longitude), ''),
    phone = NULLIF(TRIM(@phone), ''),
    revenue = NULLIF(TRIM(@revenue), ''),
    utilization = NULLIF(TRIM(@utilization), '')
;


-- -------CREATE provider TABLE ---------->
CREATE TABLE IF NOT EXISTS providers (
	id VARCHAR(50) NULL,
    organization_id VARCHAR(250) NULL,
    provider_name TEXT NULL,
    gender TEXT NULL,
    speciality TEXT NULL,
    address VARCHAR(250) NULL,
    city TEXT NULL,
    state TEXT NULL,
    zip_code INT NULL,
    latitude DECIMAL(9,6) NULL,
    longitude DECIMAL(9, 6) NULL,
    utilization INT NULL
);

LOAD DATA LOCAL INFILE 'C:/Users/USER/Desktop/SQL/PORTFOLIO_PROJECTS/sample_patient_data-csv/providers.csv'
INTO TABLE providers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    @id,
    @organization_id,
    @provider_name,
    @gender,
    @speciality,
    @address,
    @city,
    @state,
    @zip_code,
    @latitude,
    @longitude,
    @utilization
)
SET
    id = NULLIF(TRIM(@id), ''),
	organization_id = NULLIF(TRIM(@organization_id), ' '),
    provider_name = NULLIF(TRIM(@provider_name), ' '),
    gender = NULLIF(TRIM(@gender), ' '),
    speciality = NULLIF(TRIM(@speciality), ' '),
    address = NULLIF(TRIM(@address), ' '),
    city = NULLIF(TRIM(@city), ''),
    state = NULLIF(TRIM(@state), ''),
    zip_code = NULLIF(TRIM(@zip_code), ''),
    latitude = NULLIF(TRIM(@latitude), ''),
    longitude = NULLIF(TRIM(@longitude), ''),
    utilization = NULLIF(TRIM(@utilization), '')
;



CREATE TABLE IF NOT EXISTS patients (
	id VARCHAR(50) NULL,
    birth_date DATE NULL,
    death_date DATE NULL,
    ssn VARCHAR(250) NULL,
    drivers VARCHAR(250) NULL,
    passport VARCHAR(250) NULL,
    prefix TEXT NULL,
    first_name TEXT NULL,
    last_name TEXT NULL,
    suffix TEXT NULL,
    maiden_name TEXT NULL,
    marital_status TEXT NULL,
    race TEXT NULL,
    ethnicity TEXT NULL,
    gender TEXT NULL,
    birthplace VARCHAR(250) NULL,
    address VARCHAR(250) NULL,
    city VARCHAR(250) NULL,
    state VARCHAR(250) NULL,
    county VARCHAR(250) NULL,
    zip_code INT NULL,
    latitude DECIMAL(9,6) NULL,
    longitude DECIMAL(9,6) NULL,
    expenses DECIMAL(10,2) NULL,
    coverage DECIMAL(10,2) NULL
);

LOAD DATA LOCAL INFILE 'C:/Users/USER/Desktop/SQL/PORTFOLIO_PROJECTS/sample_patient_data-csv/patients.csv'
INTO TABLE patients
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
	id,
    birth_date,
    death_date,
    ssn,
    drivers,
    passport,
    prefix,
    first_name,
    last_name,
    suffix,
    maiden_name,
    marital_status,
    race,
    ethnicity,
    gender,
    birthplace,
    address,
    city,
    state,
    county,
    zip_code,
    latitude,
    longitude,
    expenses,
    coverage
);

LOAD DATA LOCAL INFILE 'C:/Users/USER/Desktop/SQL/PORTFOLIO_PROJECTS/sample_patient_data-csv/patients.csv'
INTO TABLE patients
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    @skip1, @skip2, @skip3, @skip4, @skip5,
    @skip6, @skip7, @skip8, @skip9, @skip10,
    @skip11, @skip12, @skip13, @skip14, @skip15,
    @skip16, @skip17, @skip18, @skip19, @skip20,
    @skip21, @skip22, @skip23,
    expenses,
    coverage
);


-- SETTING UP AND IMPORTING CONDITIONS TABLE
DROP TABLE conditions;

CREATE TABLE IF NOT EXISTS conditions (
	start_date DATE NULL,
    stop_date DATE NULL,
    patient_id VARCHAR(250) NULL,
    encounter_id VARCHAR(250) NULL,
    treatment_code VARCHAR(250) NULL,
    diagnosis TEXT NULL
);


LOAD DATA LOCAL INFILE 'C:/Users/USER/Desktop/SQL/PORTFOLIO_PROJECTS/sample_patient_data-csv/conditions.csv'
INTO TABLE conditions
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    start_date,
    stop_date,
    patient_id,
    encounter_id,
    treatment_code,
    diagnosis
);