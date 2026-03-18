### Global Layoffs Analysis

**Problem**

Global layoff data is often messy and unstructured, making it difficult to extract meaningful trends. The goal of this project was to uncover patterns—such as which industries were most impacted and how layoffs evolved over time—using SQL techniques beyond what spreadsheets can easily handle.

**Data**

The dataset consists of global layoff records, including company, industry, funding stage, location, and layoff counts over time.

**Approach**

* Wrote advanced SQL queries using **CTEs** and **window functions (DENSE_RANK)** to rank the top 5 companies by layoffs each year
* Built a **rolling total calculation** to track cumulative layoffs month-over-month
* Performed aggregations to analyze layoffs by **industry, funding stage, and geographic region**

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

This analysis aggregates the total number of job losses by sector, providing a clear picture of which industries faced the most significant volatility. The **Consumer** and **Retail** sectors lead the dataset, accounting for nearly 90,000 combined layoffs.

| Industry                 | Total Laid Off |
| :----------------------- | :------------- |
| **Consumer**       | 45,182         |
| **Retail**         | 43,613         |
| **Other**          | 36,289         |
| **Transportation** | 33,748         |
| **Finance**        | 28,344         |
| **Healthcare**     | 25,953         |
| **Food**           | 22,855         |
| **Real Estate**    | 17,565         |
| **Travel**         | 17,159         |
| **Hardware**       | 13,828         |
| **Education**      | 13,338         |
| **Sales**          | 13,216         |
| **Crypto**         | 10,693         |
| **Marketing**      | 10,258         |
| **Fitness**        | 8,748          |

> **Note:** Only the top 15 sectors are displayed for clarity. Full sectoral data is available via the SQL source code provided above.

---

2. **Time-Series & Cumulative Growth Analysis**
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

By utilizing a **CTE (Common Table Expression)** and **Window Functions**, I calculated the monthly layoff totals alongside a running cumulative sum (Rolling Total). This allows for the identification of "peak" periods and the acceleration of job losses over time.

| Month             | Monthly Layoffs | Rolling Total |
| :---------------- | :-------------- | :------------ |
| **2023-01** | 84,714          | 342,196       |
| **2022-11** | 53,451          | 247,153       |
| **2022-06** | 17,394          | 141,137       |
| **2020-04** | 26,710          | 36,338        |

**Key Trend Observation:**

* **Acceleration:** The data shows a massive spike in late 2022 and early 2023. While 2020 saw an initial pandemic-related surge (~36k total), the "Tech Right-Sizing" of **January 2023** alone accounted for over **84,000 layoffs**, nearly doubling the previous record month.
* **Cumulative Impact:** By March 2023, the global tech industry reached a cumulative total of over **383,000** layoffs tracked in this dataset.

---

4. **Annual Top-Tier Ranking (Competitive Benchmarking)**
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


The following sections isolate the top five companies with the highest total layoffs for each fiscal year, determined using the `DENSE_RANK()` window function. 

<details>
<summary><b> View 2023 Rankings (Global Tech Consolidation)</b></summary>

| Company | Year | Total Laid Off | Rank |
| :--- | :--- | :--- | :--- |
| **Google** | 2023 | 12,000 | 1 |
| **Microsoft** | 2023 | 10,000 | 2 |
| **Ericsson** | 2023 | 8,500 | 3 |
| **Amazon** | 2023 | 8,000 | 4 |
| **Salesforce** | 2023 | 8,000 | 4 |
| **Dell** | 2023 | 6,650 | 5 |

</details>

<details>
<summary><b> View 2022 Rankings (Post-Pandemic Scaling)</b></summary>

| Company | Year | Total Laid Off | Rank |
| :--- | :--- | :--- | :--- |
| **Meta** | 2022 | 11,000 | 1 |
| **Amazon** | 2022 | 10,150 | 2 |
| **Cisco** | 2022 | 4,100 | 3 |
| **Peloton** | 2022 | 4,084 | 4 |
| **Carvana** | 2022 | 4,000 | 5 |
| **Philips** | 2022 | 4,000 | 5 |

</details>

<details>
<summary><b> View 2021 Rankings (High-Stakes Pivots)</b></summary>

| Company | Year | Total Laid Off | Rank |
| :--- | :--- | :--- | :--- |
| **Bytedance** | 2021 | 3,600 | 1 |
| **Katerra** | 2021 | 2,434 | 2 |
| **Zillow** | 2021 | 2,000 | 3 |
| **Instacart** | 2021 | 1,877 | 4 |
| **WhiteHat Jr** | 2021 | 1,800 | 5 |

</details>

<details>
<summary><b> View 2020 Rankings (Initial Pandemic Response)</b></summary>

| Company | Year | Total Laid Off | Rank |
| :--- | :--- | :--- | :--- |
| **Uber** | 2020 | 7,525 | 1 |
| **Booking.com** | 2020 | 4,375 | 2 |
| **Groupon** | 2020 | 2,800 | 3 |
| **Swiggy** | 2020 | 2,250 | 4 |
| **Airbnb** | 2020 | 1,900 | 5 |

</details>
