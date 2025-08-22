select * from project_sql.dbo.Sheet1

select * from project_sql.dbo.Sheet2

--calculating the number of rows in the database

select count(*) from project_sql..sheet1
select count(*) from project_sql..sheet2

--  showing the dataset for jharkhand and bihar

select * from project_sql..sheet1 where state in ('Jharkhand','Bihar')

--calculating the population of india

select sum(population) as Population from project_sql..Sheet2

--showing the average growth

select state,AVG(growth)*100 avg_growth from project_sql..Sheet1 group by state;

--average sex ratio

select state,round(AVG(sex_ratio),0) avg_sex_ratio from project_sql..Sheet1 group by state;

--average literacy rate

select state,round(AVG(literacy),0) avg_literacy_ratio from project_sql..Sheet1 
group by state having round(avg(literacy),0)>90 order by avg_literacy_ratio desc;


--top 3 states having highest growth ratio 

select top 3 state,AVG(growth)*100 avg_growth from project_sql..Sheet1 group by state order by avg_growth desc ;


-- bottom 3 states having lowest sex ratio

select top 3 state,round(AVG(sex_ratio),0) avg_sex_ratio from project_sql..Sheet1 group by state order by avg_sex_ratio asc;


--top and bottom 3 states as per literacy

drop table if exists #topstates;
 create table #topstates
 ( state nvarchar(255),
 topstate float

 )

 insert  into #topstates
 select state,round(AVG(literacy),0) avg_literacy_ratio from project_sql..Sheet1 
 group by state order by avg_literacy_ratio desc;
  
select top 3 * from #topstates order by #topstates.topstate desc;

drop table if exists #bottomstates;
 create table #bottomstates
 ( state nvarchar(255),
 bottomstate float

 )

 insert  into #bottomstates
 select state,round(AVG(literacy),0) avg_literacy_ratio from project_sql..Sheet1 
 group by state order by avg_literacy_ratio asc;
  
select top 3 * from #bottomstates order by #bottomstates.bottomstate asc;

--union operator
select * from(

select top 3 * from #topstates order by #topstates.topstate desc) a
union

select * from(
select top 3 * from #bottomstates order by #bottomstates.bottomstate asc) b;

--joining table

select d.state,sum(d.males),sum(d.females) from 
(select c.district,c.state,round(c.population/(c.sex_ratio+1),0) males, round((c.population*c.sex_ratio)/(c.sex_ratio+1),0) females from 
(select a.district,a.state,a.sex_ratio/1000 sex_ratio,b.population from project_sql..sheet1 a inner join project_sql..sheet2 b on a.district=b.district) c)d
group by d.state;

--total literacy rate


select c.state,sum(literate_people) total_literate_people,sum(illiterate_people) total_illiterate_people from
(select d.district,d.state,round(d.literacy_rate*d.population,0) literate_people,
round((1-d.literacy_rate)* d.population,0) illiterate_people from
(select a.district,a.state,a.literacy/100 literacy_rate,b.population from project_sql..sheet1 a inner join project_sql..sheet2 b on a.district=b.district)d)c

group by c.state

--population in previous census



select sum(m.previous_census_population) previous_census_population,sum(m.current_census_population) current_census_population from
(select e.state,sum(e.previous_census_population) previous_census_population ,sum(e.current_census_population) current_census_population from
(select d.district,d.state,round(d.population/(1+d.growth),0) previous_census_population,population current_census_population from
(select a.district,a.state,a.growth growth,b.population from project_sql..sheet1 a inner join project_sql..sheet2 b on a.district=b.district)d)e
group by e.state)m


--the population and area relations


select (p.total_area/p.previous_census_population) as previous_census_population_vs_area, (p.total_area/p.current_census_population) as current_census_population_vs_area from
(select q.*,r.total_area from(

select'1' as keyy,n.* from
(select sum(m.previous_census_population) previous_census_population,sum(m.current_census_population) current_census_population from
(select e.state,sum(e.previous_census_population) previous_census_population ,sum(e.current_census_population) current_census_population from
(select d.district,d.state,round(d.population/(1+d.growth),0) previous_census_population,population current_census_population from
(select a.district,a.state,a.growth growth,b.population from project_sql..sheet1 a inner join project_sql..sheet2 b on a.district=b.district)d)e
group by e.state)m)n) q inner join (

select '1' as keyy,z.* from(
select sum(area_km2) total_area from project_sql..Sheet2)z) r on q.keyy=r.keyy)p


--this is how we can use window function



select x.*from
(select district,state,literacy,rank() over(partition by state order by literacy desc) rnk from project_sql..Sheet1)x

where x.rnk in (1,2,3) order by state

