-- View original table
SELECT *
FROM layoffs;

SELECT * 
FROM world_layoffs.layoffs; 

-- Create staging table
CREATE TABLE world_layoffs.layoffs_staging 
LIKE world_layoffs.layoffs;

SELECT * 
FROM world_layoffs.layoffs_staging;

-- Copy data
INSERT INTO layoffs_staging 
SELECT *
FROM world_layoffs.layoffs;

SELECT *
FROM world_layoffs.layoffs_staging;

-- Check duplicates
SELECT *,
		ROW_NUMBER() OVER (
			PARTITION BY company, industry, total_laid_off, percentage_laid_off,`date`) AS row_num
	FROM 
		world_layoffs.layoffs_staging;
        
        
	-- View duplicate rows
        WITH duplicate_cte AS 
        (
        SELECT *,
        ROW_NUMBER() OVER (
			PARTITION BY company, location,
            industry, total_laid_off, percentage_laid_off,`date`,stage 
            , country , funds_raised_millions) AS row_num
	FROM world_layoffs.layoffs_staging
        )
        SELECT * 
        FROM duplicate_cte
        WHERE row_num > 1;
	
    -- Create second staging table
        SELECT *
        FROM layoffs_staging
        WHERE company = 'Casper';
        
         WITH duplicate_cte AS 
        (
        SELECT *,
        ROW_NUMBER() OVER (
			PARTITION BY company, location,
            industry, total_laid_off, percentage_laid_off,`date`,stage 
            , country , funds_raised_millions) AS row_num
	FROM 
		world_layoffs.layoffs_staging
        )
        DELETE 
        FROM duplicate_cte
        WHERE row_num > 1;
        
-- CREATE SECOND STAGING TABLE
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
   `row_num` INT
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



SELECT *
        FROM layoffs_staging2
        WHERE row_num >1;
        

-- INSERT DATA WITH ROW NUMBERS
INSERT INTO layoffs_staging2
SELECT *,
        ROW_NUMBER() OVER (
			PARTITION BY company, location,
            industry, total_laid_off, percentage_laid_off,`date`,stage 
            , country , funds_raised_millions) AS row_num
	FROM world_layoffs.layoffs_staging;

-- CHECK DUPLICATES
SELECT *
FROM layoffs_staging2
WHERE row_num>1;
 
-- DELETE DUPLICATES
DELETE
        FROM layoffs_staging2
        WHERE row_num >1;
        
        
SELECT *
        FROM layoffs_staging2;
        
        
--------------------------------------------        
--------------------------------------------        
        --- STANDARDIZING DATA -----
--------------------------------------------
--------------------------------------------
---------------
-- REMOVE SPACES FROM COMPANY NAMES
SELECT company ,TRIM(company)
FROM layoffs_staging2;  

UPDATE layoffs_staging2
SET company = TRIM(company);

-- STANDARDIZE CRYPTO INDUSTRY
SELECT DISTINCT industry
FROM layoffs_staging2; 

UPDATE layoffs_staging2
SET industry  = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- STANDARDIZE COUNTRY NAMES
SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
ORDER BY 1;  


UPDATE layoffs_staging2
SET country =  TRIM(TRAILING '.' FROM country)
WHERE industry LIKE 'United States%';

-- CONVERT DATE
SELECT `date`
FROM layoffs_staging2;  

UPDATE layoffs_staging2 
SET `date`= STR_TO_DATE(`date` , '%m/%d/%Y');

ALTER TABLE layoffs_staging2 
MODIFY COLUMN `date` DATE;

------------------------------------
------------
------ HANDLE NULLS
------------------------------------
-----------------

-- REPLACE BLANK INDUSTRIES WITH NULL
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = ' ';

-- CHECK NULL INDUSTRIES
SELECT *
FROM layoffs_staging2 
WHERE industry IS NULL
OR industry = ' ';

-- CHECK BALLY RECORDS
SELECT *
FROM layoffs_staging2 
WHERE company = 'Bally%';


-- FIND MATCHING INDUSTRIES
SELECT *
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
   ON t1.company = t2.company
   AND t1.location = t2.location
WHERE (t1.industry IS NULL OR t1.industry =' ') 
AND t2.industry IS NOT NULL;

-- FILL MISSING INDUSTRIES
UPDATE layoffs_staging2 t1
     JOIN layoffs_staging2 t2
     ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL OR t1.industry = ' ')
AND t2.industry  IS NOT NULL ;

-----------------------------------------------
------------------------
----- REMOVE USELESS ROWS
-----------------------------------------------
-------------------------
     
SELECT *
FROM layoffs_staging2 
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

DELETE
FROM layoffs_staging2 
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

----------------------------------------
---------------------
---- DROP HELPER COLUMN
----------------------------------------
-----------------

ALTER TABLE layoffs_staging2 
DROP COLUMN row_num;

-- FINAL CLEANED DATA
SELECT *
FROM layoffs_staging2 ;











