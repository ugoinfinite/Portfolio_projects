

select *
from dbo.covid_deaths
order by 3,4;

--select *
--from dbo.covid_vaccinations
--order by 3,4;

-- select the data we are going to be using

select location, date, total_cases, new_cases, total_deaths, population
from dbo.covid_deaths
order by 1,2

--Looking at Total cases vs total deaths
-- shows the chances of death when infected by covid
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from dbo.covid_deaths
where location like '%states%'
order by 1,2


--looking at total cases vs population
--- shows percentage of population that were infected by covid

select location, date, total_cases, population, (total_cases/population)*100 as PercentPopulationInfection
from dbo.covid_deaths
where location like '%states%'
order by 1,2

--looking at countries with highest percentage of infection rate by population.
select location, population, max(total_cases) as HighestInfectionCount, max(total_cases/population)*100 as PercentPopulationInfection
from dbo.covid_deaths
--where location like '%states%'
group by population, location
order by percentpopulationinfection desc

-- showing countries with the highest death count per population
select location, max(total_deaths) as HighestDeathCount
from dbo.covid_deaths
group by location
order by HighestDeathCount desc

--- SHOW CONTINENTS WITH HIGHEST DEATH COUNT PER POPULATION
select continent, max(cast(total_deaths as int)) as HighestDeathCount
from dbo.covid_deaths
where continent is not null
group by continent 
order by HighestDeathCount desc

-- showing global numbers
select sum(total_cases) as TotalCases, sum(cast(new_deaths as int)) as TotalDeaths, sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage --casted new_deaths as int due to it being a nvarchar
--total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from dbo.covid_deaths
--where location like '%states%'
where continent is not null
--group by date
order by 1,2

--Looking at total population vs population that has been vaccinated

select *
from dbo.covid_deaths dea
join dbo.covid_vaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date


--using cte to find the percentage of the population that has been vaccinated

with PopulationVsVacc (continent, location, date, population, new_vaccinations, VaccinationsByLocationAndDate)
as (
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(cast(vac.new_vaccinations as bigint)) over (partition by dea.location order by dea.location, dea.date) as VaccinationsByLocationAndDate --the (partiton by dea.location) was done to group the sum of new vaccinations count by location and date instead of continuously 
from dbo.covid_deaths dea
join dbo.covid_vaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--  order by 2,3
--bigint was addeds since the new_vaccinations column that was casted as int didnt have enough space
)
select *, (VaccinationsByLocationAndDate/population)*100
from PopulationVsVacc



-- using TEMP TABLE method to show percentage of population that has been vaccinated

drop table if exists #PercentOfPeopleVaccinated -- used toi bypass the error: "theres already an object with the same table name (#PercentOfPeopleVaccinated)
Create table #PercentOfPeopleVaccinated
(
continent nvarchar (255),
location nvarchar (255),
date datetime, 
population bigint,
new_vaccinations bigint,
VaccinationsByLocationAndDate bigint
)
insert into #PercentOfPeopleVaccinated
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(cast(vac.new_vaccinations as bigint)) over (partition by dea.location order by dea.location, dea.date) as VaccinationsByLocationAndDate --the (partiton by dea.location) was done to group the sum of new vaccinations count by location and date instead of continuously 
from dbo.covid_deaths dea
join dbo.covid_vaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--  order by 2,3
--bigint was addeds since the new_vaccinations column that was casted as int didnt have enough space

--select *,(cast(VaccinationsByLocationAndDate as decimal(18,6)) / cast(population as decimal(18,6))) * 100 as PercentVaccinated
--from #PercentOfPeopleVaccinated;
select *, (cast(VaccinationsByLocationAndDate as float)/population)*100 as PercentVaccinated
from #PercentOfPeopleVaccinated



--CREATE VIEW TO STORE DATA FOR LATER VISUALIZATIONS

create view PercentOfPeopleVaccinated as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(cast(vac.new_vaccinations as bigint)) over (partition by dea.location order by dea.location, dea.date) as VaccinationsByLocationAndDate --the (partiton by dea.location) was done to group the sum of new vaccinations count by location and date instead of continuously 
from dbo.covid_deaths dea
join dbo.covid_vaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null