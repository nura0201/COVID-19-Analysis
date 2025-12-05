-- Total & rata-rata per negara
SELECT iso_code, SUM(total_deaths)
FROM covid_deaths
GROUP BY iso_code
ORDER BY SUM(total_deaths) DESC;