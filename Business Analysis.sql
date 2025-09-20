-- Netflix Project

CREATE TABLE netflix
(
    show_id      VARCHAR(6),
    type         VARCHAR(10),
    title        VARCHAR(150),
    director     VARCHAR(208),
    cast         VARCHAR(1000),
    country      VARCHAR(150),
    date_added   VARCHAR(50),
    release_year INT,
    rating       VARCHAR(10),
    duration     VARCHAR(15),
    listed_in    VARCHAR(25),
    description  VARCHAR(250)
);

--Business Problems 
SELECT * FROM NETFLIX;
SELECT Count(*) FROM NETFLIX;

--1. Count the number of Movies vs TV Shows
SELECT type, count(*) 
FROM NETFLIX
GROUP BY TYPE;

--2. Find the most common rating for movies and TV shows
SELECT TYPE,RATING 
from(
	SELECT TYPE , RATING ,COUNT(*) ,
	RANK() OVER (PARTITION BY TYPE  ORDER BY count(*) DESC) as rnk
    FROM NETFLIX 
    group by type ,rating
) as t1
where rnk=1



--3.Find content added in the last 5 years

select current_date - interval '5 days'

select TITLE,TYPE,date_added
FROM NETFLIX 
WHERE 
	TO_DATE(date_added,'Month DD,YYYY') >= current_date - interval '5 years'



-- 4 List all movies released in a specific year (e.g., 2020)

Select type , title ,release_year
from netflix
where
release_year=2020
and
type='Movie'

-- 5. Identify the longest movie
Select title , type ,duration
		from netflix
		where type='Movie'
		and
		duration=(select max(duration) from netflix) 
-- we can not add aggregate functions in where clause but we can add a subquery that has aggregate functions

--.6 Find the top 5 countries with the most content on Netflix

select  unnest(string_to_array(country,',')) as new_country,
count(show_id) as total_content 
from netflix
group by new_country
order by total_content desc limit 5;

--select unnest(string_to_array(country,',')) as new_country
--from netflix



--7. Find all the movies/TV shows by director 'Rajiv Chilaka'!
SELECT * FROM NETFLIX;
Select title, show_id, type 
from netflix
where director='Rajiv Chilaka';

--8. List all TV shows with more than 5 seasons
select type,title,duration
from netflix
where 
	type='TV Show'
	and
	duration> '5 Seasons'


-- 9. Count the number of content items in each genre

SELECT DISTINCT(UNNEST(STRING_TO_ARRAY(listed_in, ','))) , COUNT(show_id)
FROM netflix
group by unnest;


--10.Find each year and the average numbers of content release in India on netflix. 
--    return top 5 year with highest avg content release!

SELECT * FROM NETFLIX;

select count(show_id) from netflix
where country='India'

SELECT 
	EXTRACT (YEAR FROM TO_DATE(date_added,'Month DD,YYYY')) as year_release_on_netflix,
	COUNT(show_id) as total_content_in_that_year,
	count(show_id)::numeric/(select count(show_id) from netflix where country='India')::numeric *100 as avg_of_year
FROM NETFLIX
WHERE country='India'
GROUP BY 1


--11. List all movies that are documentaries


SELECT * FROM NETFLIX;
select type,title,listed_in
from netflix
where type='Movie'
and listed_in='Documentaries'

--12. Find all content without a director
select type,title
from netflix
where director is null;





-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!

SELECT TYPE,CASTS,DATE_ADDED
FROM NETFLIX
WHERE CASTS ILIKE '%salman khan%'
and 
TYPE='Movie'
AND
to_date(DATE_ADDED,'Month DD,YYYY')>= CURRENT_DATE-INTERVAL'10 YEARS'


--14. Find the top 10 actors who have appeared in the highest number
--of movies produced in India.

SELECT * FROM NETFLIX;

SELECT UNNEST(STRING_TO_ARRAY(CASTS,',')),COUNT(*) as total_movies
FROM NETFLIX
WHERE TYPE='Movie'
AND
COUNTRY ilike '%india%'
group by 1
order by 2 desc
limit 10


--15.
--Categorize the content based on the
--presence of the keywords 'kill' and 'violence' in 
--the description field. Label content containing these 
--keywords as 'Bad' and all other 
--content as 'Good'. Count how many items fall into each category.
WITH new_table
AS
(
SELECT
*,
	CASE
	WHEN 
		DESCRIPTION ILIKE '%kill%'OR
		DESCRIPTION ILIKE  '%violence%' THEN 'Bad_Content'
		ELSE 'Good Content'
	END CATEGORY
FROM netflix
)

Select count(*),category 
from new_table
group by 2




