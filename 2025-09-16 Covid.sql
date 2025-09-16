SET SQL_SAFE_UPDATES = 0;

UPDATE coviddeaths
SET total_cases = NULLIF(TRIM(total_cases), '\\N'),
total_deaths = NULLIF(TRIM(total_deaths), '\\N'),
continent = NULLIF(TRIM(continent), '\\N'),
date = NULLIF(TRIM(date), '\\N'),
population = NULLIF(TRIM(population), '\\N');

SELECT *
FROM Covid_Data.coviddeaths
ORDER BY 3,4;

SELECT *
FROM Covid_Data.covidvaccinations
ORDER BY 3,4;

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM Covid_Data.coviddeaths
ORDER BY 1,2;

-- Total Cases vs Total Deaths

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS death_percentage
FROM Covid_Data.coviddeaths
WHERE location LIKE '%australia%'
ORDER BY 1,2;

-- Total Cases vs Population

SELECT location, date, total_cases, population, (total_cases/population)*100 AS total_cases_per_capita
FROM Covid_Data.coviddeaths
WHERE location LIKE '%australia%'
ORDER BY 1,2;

        -- Then, alter the column
ALTER TABLE Covid_Data.coviddeaths
CHANGE COLUMN total_cases total_cases INT;

-- Highest Infection Rates Per Capita

SELECT location, population, MAX(total_cases) AS highest_infection_count, MAX((total_cases/population))*100 AS total_cases_per_capita
FROM Covid_Data.coviddeaths
GROUP BY location, population
ORDER BY 4 desc;

-- Highest Death Count Per Capita

SELECT location, MAX(cast(total_deaths as float)) AS highest_death_count
FROM Covid_Data.coviddeaths
WHERE continent is null
GROUP BY location
ORDER BY 2 desc;

SELECT continent, MAX(cast(total_deaths as float)) AS highest_death_count
FROM Covid_Data.coviddeaths
WHERE continent is not null
GROUP BY continent
ORDER BY 2 desc;

-- Global Statistics

SELECT STR_TO_DATE(date, '%d/%m/%Y'), SUM(new_cases) AS total_cases, SUM(new_deaths) AS total_deaths, SUM(new_deaths)/SUM(new_cases)*100 AS death_percentage
FROM Covid_Data.coviddeaths
WHERE continent is not null
GROUP BY date
order by 1,2;

SELECT SUM(new_cases) AS total_cases, SUM(new_deaths) AS total_deaths, SUM(new_deaths)/SUM(new_cases)*100 AS death_percentage
FROM Covid_Data.coviddeaths
WHERE continent is not null
order by 1,2;

SELECT *
FROM Covid_Data.coviddeaths
ORDER BY 3,4;

SELECT *
FROM Covid_Data.covidvaccinations
ORDER BY 3,4;

SELECT STR_TO_DATE(date, '%Y-%m-%d')
FROM Covid_Data.covidvaccinations;

WITH pop_vs_vac (continent, location, date, population, new_vaccinations, rolling_vaccinations)
AS 
(
SELECT dea.continent, dea.location, STR_TO_DATE(dea.date, '%d/%m/%Y') AS date, dea.population, CAST(vac.new_vaccinations as float) AS new_vaccinations, 
SUM(CAST(vac.new_vaccinations AS float)) OVER (PARTITION BY dea.location ORDER BY dea.location, STR_TO_DATE(dea.date, '%d/%m/%Y')) AS rolling_vaccinated
FROM Covid_Data.coviddeaths dea 
JOIN Covid_Data.covidvaccinations vac
	ON dea.location = vac.location
    AND STR_TO_DATE(dea.date, '%d/%m/%Y') = STR_TO_DATE(vac.date, '%Y-%m-%d')
WHERE dea.continent is not null
-- ORDER BY 2,3
)
SELECT *, (rolling_vaccinations/population)*100
FROM pop_vs_vac;


DROP TEMPORARY TABLE IF EXISTS percent_population_vaccinated;
CREATE TEMPORARY TABLE percent_population_vaccinated
(
continent varchar(255), 
location varchar(255), 
date datetime,
population numeric,
new_vaccinations numeric,
rolling_vaccinations numeric
);

INSERT INTO percent_population_vaccinated 
SELECT dea.continent, dea.location, STR_TO_DATE(dea.date, '%d/%m/%Y') AS date, dea.population, CAST(vac.new_vaccinations as float) AS new_vaccinations, 
SUM(CAST(vac.new_vaccinations AS float)) OVER (PARTITION BY dea.location ORDER BY dea.location, STR_TO_DATE(dea.date, '%d/%m/%Y')) AS rolling_vaccinated
FROM Covid_Data.coviddeaths dea 
JOIN Covid_Data.covidvaccinations vac
	ON dea.location = vac.location
    AND STR_TO_DATE(dea.date, '%d/%m/%Y') = STR_TO_DATE(vac.date, '%Y-%m-%d');
-- WHERE dea.continent is not null
-- ORDER BY 2,3

SELECT *, (rolling_vaccinations/population)*100
FROM percent_population_vaccinated;

CREATE VIEW percent_population_vaccinated AS
SELECT dea.continent, dea.location, STR_TO_DATE(dea.date, '%d/%m/%Y') AS date, dea.population, CAST(vac.new_vaccinations as float) AS new_vaccinations, 
SUM(CAST(vac.new_vaccinations AS float)) OVER (PARTITION BY dea.location ORDER BY dea.location, STR_TO_DATE(dea.date, '%d/%m/%Y')) AS rolling_vaccinated
FROM Covid_Data.coviddeaths dea 
JOIN Covid_Data.covidvaccinations vac
	ON dea.location = vac.location
    AND STR_TO_DATE(dea.date, '%d/%m/%Y') = STR_TO_DATE(vac.date, '%Y-%m-%d')
WHERE dea.continent is not null;
-- ORDER BY 2,3

