-- create table covid_deaths
CREATE TABLE covid_deaths (
    iso_code VARCHAR(10),
    continent VARCHAR(50),
    location VARCHAR(100),
    date DATE, -- Menggunakan tipe data DATE untuk kolom tanggal
    population BIGINT,
    
    -- Cases --
    total_cases FLOAT,
    new_cases FLOAT,
    new_cases_smoothed FLOAT,
    total_cases_per_million FLOAT,
    new_cases_per_million FLOAT,
    new_cases_smoothed_per_million FLOAT,
    
    -- Deaths --
    total_deaths FLOAT,
    new_deaths FLOAT,
    new_deaths_smoothed FLOAT,
    total_deaths_per_million FLOAT,
    new_deaths_per_million FLOAT,
    new_deaths_smoothed_per_million FLOAT,
    
    -- Metrik lainnya
    reproduction_rate FLOAT,
    icu_patients FLOAT,
    icu_patients_per_million FLOAT,
    hosp_patients FLOAT,
    hosp_patients_per_million FLOAT,
    weekly_icu_admissions FLOAT,
    weekly_icu_admissions_per_million FLOAT,
    weekly_hosp_admissions FLOAT,
    weekly_hosp_admissions_per_million FLOAT
);  

-- add primary key
ALTER TABLE covid_deaths
    ADD PRIMARY KEY (iso_code, date);

-- create table covid vaccinations
CREATE TABLE covid_vaccinations (
 iso_code VARCHAR(10),
    continent VARCHAR(50),
    location VARCHAR(100),
    date DATE, -- Menggunakan tipe data DATE
    
    -- Testing --
    total_tests BIGINT,
    new_tests BIGINT,
    total_tests_per_thousand FLOAT,
    new_tests_per_thousand FLOAT,
    new_tests_smoothed FLOAT,
    new_tests_smoothed_per_thousand FLOAT,
    positive_rate FLOAT,
    tests_per_case FLOAT,
    tests_units VARCHAR(50),
    
    -- Vaccinations detail --
    total_vaccinations BIGINT,
    people_vaccinated BIGINT,
    people_fully_vaccinated BIGINT,
    total_boosters BIGINT,
    new_vaccinations BIGINT,
    new_vaccinations_smoothed FLOAT,
    total_vaccinations_per_hundred FLOAT,
    people_vaccinated_per_hundred FLOAT,
    people_fully_vaccinated_per_hundred FLOAT,
    total_boosters_per_hundred FLOAT,
    new_vaccinations_smoothed_per_million FLOAT,
    new_people_vaccinated_smoothed BIGINT,
    new_people_vaccinated_smoothed_per_hundred FLOAT,
    
    -- Social-Economy Factors --
    stringency_index FLOAT,
    population_density FLOAT,
    median_age FLOAT,
    aged_65_older FLOAT,
    aged_70_older FLOAT,
    gdp_per_capita FLOAT,
    extreme_poverty FLOAT,
    cardiovasc_death_rate FLOAT,
    diabetes_prevalence FLOAT,
    female_smokers FLOAT,
    male_smokers FLOAT,
    handwashing_facilities FLOAT,
    hospital_beds_per_thousand FLOAT,
    life_expectancy FLOAT,
    human_development_index FLOAT,
    excess_mortality_cumulative_absolute FLOAT,
    excess_mortality_cumulative FLOAT,
    excess_mortality FLOAT,
    excess_mortality_cumulative_per_million FLOAT
);

-- add primary key 
ALTER TABLE covid_vaccinations
    ADD PRIMARY KEY (iso_code, date);
   
-- add foreign key
ALTER TABLE covid_vaccinations
    ADD CONSTRAINT fk_location_date
    FOREIGN KEY (iso_code, date)
    REFERENCES covid_deaths (iso_code, date)
    ON DELETE CASCADE;

-- connect data covid deaths
COPY covid_deaths 
FROM 'J:\projek\COVID-19\Dataset\CovidDeaths_clean.csv'
WITH (
    FORMAT csv,
    HEADER true,
    DELIMITER ','
);

--connect data covid vaccinations
COPY covid_vaccinations 
FROM 'J:\projek\COVID-19\Dataset\CovidVaccinations_clean.csv'
WITH (
    FORMAT csv,
    HEADER true,
    DELIMITER ','
);

-- looking data with limit
select * from covid_deaths limit 5;
select * from covid_vaccinations limit 5;

-- integritas fk
SELECT * 
FROM covid_vaccinations v
LEFT JOIN covid_deaths d
ON v.iso_code = d.iso_code AND v.date = d.date
WHERE d.iso_code IS NULL;