### Global Layoffs Analysis

**Problem**

Global layoff data is often messy and unstructured, making it difficult to extract meaningful trends. The goal of this project was to uncover patterns—such as which industries were most impacted and how layoffs evolved over time—using SQL techniques beyond what spreadsheets can easily handle.

**Data**

The dataset consists of global layoff records, including company, industry, funding stage, location, and layoff counts over time.

**Approach**

- Wrote advanced SQL queries using **CTEs** and **window functions (DENSE_RANK)** to rank the top 5 companies by layoffs each year
- Built a **rolling total calculation** to track cumulative layoffs month-over-month
- Performed aggregations to analyze layoffs by **industry, funding stage, and geographic region**

**Key Insights**

The analysis reveals a clear timeline of the tech industry's “right-sizing” period, highlighting when layoffs peaked and which sectors were most affected. It also identifies specific industries and company stages under the greatest pressure, providing a deeper understanding of macro-level workforce trends.

1. **Market Sector Impact Analysis**
    
    In order to understand the industries that were most affected by economic changes, I used categorical aggregation to determine total job loss. This type of analysis helps to give a broad overview of market volatility, helping stakeholders understand the industries that were affected the most.
    

```sql
SELECT industry, SUM(total_laid_off) AS total_off
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;
```

[Untitled](https://www.notion.so/327384bee16f8047b79fffcdd8c1759f?pvs=21)

1. **Time-Series & Cumulative Growth Analysis**
    
    I used a Monthly Rolling Total with a Common Table Expression (CTE) and Window Functions to measure the momentum of layoffs. This type of time-series analysis will show us if the rate of layoffs is speeding up or slowing down, which is important in macro-economic forecasting.
    
    ```sql
    WITH Rolling_total AS (
      SELECT SUBSTRING(`date`, 1, 7) AS `MONTH`, SUM(total_laid_off) AS total_off
      FROM layoffs_staging2
      WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
      GROUP BY `MONTH`
    )
    SELECT `MONTH`, sum_total_off, 
           SUM(sum_total_off) OVER(ORDER BY `MONTH`) AS rolling_total
    FROM Rolling_total;
    ```
    

[rolling total.csv](https://www.notion.so/327384bee16f807dbc0bf0943fa6d8a1?pvs=21)

1. **Annual Top-Tier Ranking (Competitive Benchmarking)**
    
    By utilizing multi-level CTEs and the DENSE_RANK() function, I created a ranking system to specifically identify the top five companies with the highest number of layoffs for a particular year. This complex SQL statement enables detailed benchmarking by identifying the key companies contributing to the layoff trends during their respective financial years.
    
    ```sql
    WITH Company_Year (company, years, total_laid_off) AS (
    	SELECT company, YEAR (`date`)  , SUM(total_laid_off) 
    	FROM layoffs_staging2
    	GROUP BY company, YEAR (`date`)
    ),
    Company_Year_Rank AS (
    	SELECT *,
    	DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC)  AS Ranking
    	FROM Company_Year
    	WHERE years IS NOT NULL
    )
    SELECT * 
    FROM Company_Year_Rank
    WHERE Ranking <= 5;
    ```
    

[Annual Top-Tier Ranking.csv](https://www.notion.so/327384bee16f801cbd7ffa8c1083e76c?pvs=21)
