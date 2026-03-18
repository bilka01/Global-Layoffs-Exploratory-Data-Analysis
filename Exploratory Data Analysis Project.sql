-- 1. INITIAL DATA EXPLORATION
--------------------------------------------------------------------------------

-- View the full dataset to understand the schema
SELECT * FROM layoffs_staging2;

-- Identify the maximum scale of layoffs and the date range of the dataset
SELECT MAX(total_laid_off), MAX(percentage_laid_off) 
FROM layoffs_staging2;

SELECT MIN(`date`), MAX(`date`)
FROM layoffs_staging2;


-- 2. DISCOVERY: COMPANIES WITH 100% LAYOFFS
--------------------------------------------------------------------------------

-- Identifying companies that went completely out of business (percentage = 1)
-- Ordered by total impact and funding raised to see the scale of failed startups
SELECT * FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

SELECT * FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC;


-- 3. CATEGORICAL AGGREGATIONS (SUMMARIES)
--------------------------------------------------------------------------------

-- Total layoffs by Company
SELECT company, SUM(total_laid_off) AS sum_of_total_laid_off
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

-- Total layoffs by Industry
SELECT industry, SUM(total_laid_off) AS total_off
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

-- Total layoffs by Country
SELECT country, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

-- Total layoffs by Year
SELECT YEAR(`date`) AS `year`, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 1 DESC;

-- Total layoffs by Company Stage (e.g., Post-IPO, Series B)
SELECT stage, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC;


-- 4. TIME-SERIES ANALYSIS
--------------------------------------------------------------------------------

-- Monthly breakdown of layoffs to identify peaks in the timeline
SELECT SUBSTRING(`date`, 1, 7) AS `MONTH`, SUM(total_laid_off) AS sum_total_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC;

-- Using a CTE and Window Function to calculate a Monthly Rolling Total
WITH Rolling_total AS (
    SELECT SUBSTRING(`date`, 1, 7) AS `MONTH`, SUM(total_laid_off) AS total_off
    FROM layoffs_staging2
    WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
    GROUP BY `MONTH`
)
SELECT `MONTH`, total_off, 
       SUM(total_off) OVER(ORDER BY `MONTH`) AS rolling_total
FROM Rolling_total;


-- 5. ADVANCED RANKING (TOP 5 PER YEAR)
--------------------------------------------------------------------------------

-- Utilizing multi-level CTEs and DENSE_RANK to identify the top 5 companies 
-- with the highest layoffs for each individual year.
WITH Company_Year (company, years, total_laid_off) AS (
    SELECT company, YEAR(`date`), SUM(total_laid_off) 
    FROM layoffs_staging2
    GROUP BY company, YEAR(`date`)
),
Company_Year_Rank AS (
    SELECT *, 
           DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
    FROM Company_Year
    WHERE years IS NOT NULL
)
SELECT * FROM Company_Year_Rank
WHERE Ranking <= 5;