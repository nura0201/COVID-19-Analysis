-- cek file vacc apakah sudah match dengan file di excel
SELECT * FROM covid_vaccinations

/* Join Deaths and vaccinations tables*/
-- join based on location and date
SELECT deaths.continent, 
deaths.location, 
deaths.date, 
deaths.population, 
vaccinations.new_vaccinations
FROM covid_deaths as deaths
JOIN covid_vaccinations as vaccinations
  ON deaths.location = vaccinations.location
  AND deaths.date = vaccinations.date
WHERE deaths.continent is not null
ORDER BY 1, 2, 3;
-- 1 continent, 2 location, 3 date

-- Total Population vs vaccinations
WITH PopvsVac (
    Continent, 
    Location, 
    Date, 
    Population, 
    New_Vaccinations, 
    RollingPeopleVaccinated
) 
AS 
(
-- 1. Definisikan RollingPeopleVaccinated di CTE
    SELECT 
        deaths.continent, 
        deaths.location, 
        deaths.date, 
        deaths.population, 
        vaccinations.new_vaccinations, 
        SUM(CAST(vaccinations.new_vaccinations AS BIGINT)) 
        OVER (
            PARTITION BY deaths.location 
            ORDER BY deaths.location, deaths.date
        ) AS RollingPeopleVaccinated
    FROM 
        covid_deaths AS deaths
    JOIN 
        covid_vaccinations AS vaccinations
        ON deaths.location = vaccinations.location
        AND deaths.date = vaccinations.date
    WHERE 
        deaths.continent IS NOT NULL
        -- Tambahkan filter logis untuk data yang bersih
        AND deaths.total_cases >= deaths.total_deaths
)
-- 2. Gunakan hasil CTE untuk menghitung persentase
SELECT 
    *, 
    -- Gunakan NULLIF untuk mencegah 'division by zero' jika populasi 0 (walaupun kecil kemungkinannya)
    (RollingPeopleVaccinated * 100.0) / NULLIF(Population, 0) AS PercentPopulationVaccinated
FROM 
    PopvsVac
ORDER BY 2, 3;

/* Total Population vs Vaccinations USING Temp Table */
create Table PercentPopulationVaccinated
(
  continent VARCHAR(255),
  location VARCHAR(255),
  date DATE,
  population NUMERIC, 
  new_vaccinations NUMERIC,
  RollingPeopleVaccinated NUMERIC
);

Insert into PercentPopulationVaccinated
SELECT deaths.continent, deaths.location, deaths.date, deaths.population, vaccinations.new_vaccinations
, SUM(cast(vaccinations.new_vaccinations as bigint)) OVER (Partition by deaths.location ORDER BY deaths.location, deaths.date) as RollingPeopleVaccinated
FROM covid_deaths as deaths
JOIN covid_vaccinations as vaccinations
  ON deaths.location = vaccinations.location
  AND deaths.date = vaccinations.date;

SELECT *, (RollingPeopleVaccinated/population)*100
FROM PercentPopulationVaccinated;

/* Creating View to store data for later visualizations */
CREATE VIEW PercentPopulationVaccinated_ as
SELECT deaths.continent, deaths.location, deaths.date, deaths.population, vaccinations.new_vaccinations
, SUM(cast(vaccinations.new_vaccinations as bigint)) OVER (Partition by deaths.location ORDER BY deaths.location, deaths.date) as RollingPeopleVaccinated
-- , (RollingPeopleVaccinated/population)*100
FROM covid_deaths as deaths
JOIN covid_vaccinations as vaccinations
  ON deaths.location = vaccinations.location
  AND deaths.date = vaccinations.date
WHERE deaths.continent is not null;

-- Total Population vs vaccinations final
CREATE OR REPLACE VIEW PercentPopulationVaccinated_View AS
WITH RollingSumData AS 
(
    -- Langkah 1: Hitung Rolling Sum (Running Total) terlebih dahulu
    SELECT 
        d.continent, 
        d.location, 
        d.date, 
        d.population, 
        d.total_cases,
        d.total_deaths,
        v.new_vaccinations, 
        SUM(CAST(v.new_vaccinations AS BIGINT)) 
        OVER (
            PARTITION BY d.location 
            ORDER BY d.date
        ) AS RollingPeopleVaccinated
    FROM 
        covid_deaths AS d
    JOIN 
        covid_vaccinations AS v
        ON d.location = v.location AND d.date = v.date
    WHERE 
        d.continent IS NOT NULL
        AND d.total_cases >= d.total_deaths 
)
-- Langkah 2: Hitung Persentase menggunakan kolom yang sudah dihitung (RollingPeopleVaccinated)
SELECT 
    *, 
    -- RollingPeopleVaccinated di sini sudah menjadi kolom biasa, sehingga tidak menimbulkan error
    (RollingPeopleVaccinated * 100.0) / NULLIF(Population, 0) AS PercentPopulationVaccinated
FROM 
    RollingSumData;

--drop tabel dan view temp karna tidak diperlukan lagi
DROP TABLE PercentPopulationVaccinated;
DROP VIEW PercentPopulationVaccinated_;



