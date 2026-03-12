 SELECT *
FROM [Portfolio Project2]..CovidDeaths$
WHERE continent is not NULL 
ORDER by 3,4;
--SELECT *
--FROM [PortfolioProject COVID EDA]..CovidVaccinations
--ORDER by 3,4

-- select the data we are going to be using 




SELECT Location, date, total_cases, new_cases, total_deaths, population 
FROM [Portfolio Project2]..CovidDeaths$
order by 1,2
-- Looking at the Total Cases vs Total Deaths 
-- how many cases they hvae in the entire country 
-- how many deaths do they hvae for their entire cases 
-- iof the 1000 casses who have been diagnosed and 10 people who died 
-- whats teh percentage of the people who died who had covid 




Select Location, date, total_cases, total_deaths, (total_deaths/total_cases)* 100 as DeathPercentage
FROM [Portfolio Project2]..CovidDeaths$
order by 1,2


Select Location, date,Population, total_cases,  (total_cases/population)* 100 as DeathPercentage
FROM [Portfolio Project2]..CovidDeaths$
Where location like '%states%'
order by 1,2


 -- Looking at total cases vs population 
 -- What percentage of population has gotten covid 

 Select Location, date,Population, total_cases,  (total_cases/population)* 100 as PercentofPopulationInfected
FROM [Portfolio Project2]..CovidDeaths$
-- Where location like '%states%'
order by 1,2



--Looking at countries with highest infesction rate compared to populations  
Select Location, Population, MAX(total_cases) as HigestInfectionCount , 
MAX((total_cases/population))* 100 as PercentofPopulationInfected
FROM [Portfolio Project2]..CovidDeaths$
-- Where location like '%states%'
Group by location, population
order by PercentofPopulationInfected desc;
-- what percentage of ur population got covid 

-- Shwoing the countries with the higest death count per population

SELECT Location, MAX(cast(Total_deaths as INT)) as TotalDeathCount 
FROM [Portfolio Project2]..CovidDeaths$
--where location like '%states%'
WHERE continent is not NULL
GROUP BY Location 
Order BY TotalDeathCount desc
;

-- Lets break things down by continent

SELECT continent, MAX(cast(Total_deaths as INT)) as TotalDeathCount 
FROM [Portfolio Project2]..CovidDeaths$
--where location like '%states%'
WHERE continent is not  NULL
GROUP BY continent 
Order BY TotalDeathCount desc
;

-- Showing the continent with the highest death count per population

SELECT continent, MAX(cast(Total_deaths as INT)) as TotalDeathCount 
FROM [Portfolio Project2]..CovidDeaths$
--where location like '%states%'
WHERE continent is not  NULL
GROUP BY continent 
Order BY TotalDeathCount desc
; 

-- GLOBAL NUMBERS 

 Select date,Population, total_cases,total_deaths,  (total_deaths/total_cases)* 100 as PercentofPopulationInfected
FROM [Portfolio Project2]..CovidDeaths$
-- Where location like '%states%'
 WHERE continent is not null 
 --GROUP BY date
order by 1,2  ;
 
 
 -- GLOBAL NUMBERS 
 --ON each the the total acress the world of covid cases 
 -- new_deaths is in VARCHAR we need it in int hence the cast 
 -- this is the account per day
 
  Select  date, SUM(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths ,SUM(cast(new_deaths as int))/SUM(New_cases)*100 as DeathPercentage
FROM [Portfolio Project2]..CovidDeaths$
-- Where location like '%states%'
 WHERE continent is not null 
 GROUP BY date
order by 1,2  ;
 
 
 
 
 
 
 
 
 Select    SUM(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths ,SUM(cast(new_deaths as int))/SUM(New_cases)*100 as DeathPercentage
FROM [Portfolio Project2]..CovidDeaths$
-- Where location like '%states%'
 WHERE continent is not null 
-- GROUP BY date
order by 1,2  ;
 
 

 -- Looking at total population vs vaccination 
 SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
 FROM [Portfolio Project2]..CovidDeaths$ AS dea
 JOIN  [Portfolio Project2]..CovidVaccinations$ AS vac
	ON dea.location = vac.location
	and dea.date = vac.date
	WHERE dea.continent is not null
	order by 2,3


  SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
  ,SUM(Cast(vac.new_vaccinations as int)) OVER (Partition By dea.Location)
 FROM [Portfolio Project2]..CovidDeaths$ AS dea
 JOIN  [Portfolio Project2]..CovidVaccinations$ AS vac
	ON dea.location = vac.location
	and dea.date = vac.date
	WHERE dea.continent is not null
	order by 2,3

	 SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
  ,SUM(CONVERT(int,vac.new_vaccinations )) 
  OVER (Partition By dea.Location ORDER by dea.location, dea.Date) as Rolling_people_vaccinated
  --,(Rolling_people_vaccinated/population)*100
 FROM [Portfolio Project2]..CovidDeaths$ AS dea
 JOIN  [Portfolio Project2]..CovidVaccinations$ AS vac
	ON dea.location = vac.location
	and dea.date = vac.date
	WHERE dea.continent is not null
	order by 2,3


	-- TOtal population vs the vaccinations 
	-- use teh rolliing people vaaccinated and max number divide by population to konow how many 
	-- people are vaccinated 

	-- USE A CTE 

	WITH PopvsVac (Continent, Location, Date , Population, New_Vaccinations, Rolling_people_vaccinated)
	as

    (
	 SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
  ,SUM(CONVERT(int,vac.new_vaccinations )) 
  OVER (Partition By dea.Location ORDER by dea.location, dea.Date) as Rolling_people_vaccinated
  --,(Rolling_people_vaccinated/population)*100
 FROM [Portfolio Project2]..CovidDeaths$ AS dea
 JOIN  [Portfolio Project2]..CovidVaccinations$ AS vac
	ON dea.location = vac.location
	and dea.date = vac.date
	WHERE dea.continent is not null
	--order by 2,3
	)
	SELECT * , (Rolling_people_vaccinated/Population)*100
	FROM PopvsVac

	;


	-- Temp table

	IF OBJECT_ID('tempdb..#PercentPopulationVaccinated') IS NOT NULL
    DROP TABLE #PercentPopulationVaccinated;
	-- This code checks whether the temporary table already exists in SQL Server.
											
							--If it exists, SQL deletes it before creating a new one.

								--Why?

							-- Because SQL Server will throw this error if you try to create a table that already exists:
CREATE Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric, 
New_vaccinations numeric, 
Rolling_people_vaccinated numeric
)


Insert INTO #PercentPopulationVaccinated

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
  ,SUM(CONVERT(int,vac.new_vaccinations )) 
  OVER (Partition By dea.Location ORDER by dea.location, dea.Date) as Rolling_people_vaccinated
  --,(Rolling_people_vaccinated/population)*100
 FROM [Portfolio Project2]..CovidDeaths$ AS dea
 JOIN  [Portfolio Project2]..CovidVaccinations$ AS vac
	ON dea.location = vac.location
	and dea.date = vac.date
	--WHERE dea.continent is not null
	--order by 2,3
	
SELECT * , (Rolling_people_vaccinated/Population)*100
FROM #PercentPopulationVaccinated


-- Create a view to streo data for later visualization 

--- Step 1: Drop it from master database where it accidentally went
USE master;
GO
IF OBJECT_ID('dbo.PercentPopulationVaccinated', 'V') IS NOT NULL
    DROP VIEW dbo.PercentPopulationVaccinated;
GO

-- Step 2: Switch to your correct database and recreate it there
USE [Portfolio Project2];
GO

CREATE VIEW dbo.PercentPopulationVaccinated
AS
SELECT 
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CONVERT(int, vac.new_vaccinations))
        OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date)
        AS RollingPeopleVaccinated
FROM [Portfolio Project2]..CovidDeaths$ AS dea
JOIN [Portfolio Project2]..CovidVaccinations$ AS vac
    ON dea.location = vac.location
   AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;
GO

-- Step 3: Confirm it worked
SELECT * FROM dbo.PercentPopulationVaccinated;