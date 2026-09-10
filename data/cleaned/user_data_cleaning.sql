USE `netflix user data`;
-- discover data
SHOW TABLES;
SELECT * FROM `netflix user data` LIMIT 10;
SHOW COLUMNS FROM `netflix user data`;
-- Backup 
CREATE TABLE `netflix_backup` AS SELECT * FROM `netflix user data`;
-- rename Customer ID (مشكلة BOM في الإنكودينج)
ALTER TABLE `netflix user data`
CHANGE COLUMN `ï»¿Customer ID` `Customer_ID` VARCHAR(50);
------
SET @old_name = (
    SELECT COLUMN_NAME 
    FROM information_schema.columns 
    WHERE TABLE_SCHEMA = DATABASE() 
      AND TABLE_NAME = 'netflix user data' 
      AND ORDINAL_POSITION = 1
);
SELECT @old_name;
SHOW COLUMNS FROM `netflix user data`;

-- nulls 
SELECT
    SUM(`Customer_ID` IS NULL OR `Customer_ID` = '') AS null_customer_id,
    SUM(`Device Used Most Often` IS NULL OR `Device Used Most Often` = '') AS null_device,
    SUM(`Genre Preference` IS NULL OR `Genre Preference` = '') AS null_genre,
    SUM(`Region` IS NULL OR `Region` = '') AS null_region,
    SUM(`Payment History (On-Time/Delayed)` IS NULL OR `Payment History (On-Time/Delayed)` = '') AS null_payment,
    SUM(`Subscription Plan` IS NULL OR `Subscription Plan` = '') AS null_plan,
    SUM(`Churn Status (Yes/No)` IS NULL OR `Churn Status (Yes/No)` = '') AS null_churn,
    SUM(`Subscription Length (Months)` IS NULL) AS null_sub_length,
    SUM(`Customer Satisfaction Score (1-10)` IS NULL) AS null_satisfaction,
    SUM(`Daily Watch Time (Hours)` IS NULL) AS null_watch_time,
    SUM(`Engagement Rate (1-10)` IS NULL) AS null_engagement,
    SUM(`Support Queries Logged` IS NULL) AS null_support,
    SUM(`Age` IS NULL) AS null_age,
    SUM(`Monthly Income ($)` IS NULL) AS null_income,
    SUM(`Promotional Offers Used` IS NULL) AS null_promo,
    SUM(`Number of Profiles Created` IS NULL) AS null_profiles
FROM `netflix user data`;

-- duplicates
SELECT `Customer_ID`, COUNT(*)
FROM `netflix user data`
GROUP BY `Customer_ID`
HAVING COUNT(*) > 1;

SELECT `Customer_ID`, COUNT(*)
FROM `netflix user data`
GROUP BY `Customer_ID`
HAVING COUNT(*) >= 1;

-- Standardizing Text
SET SQL_SAFE_UPDATES = 0;
UPDATE `netflix user data`
SET `Region` = TRIM(`Region`),
    `Subscription Plan` = TRIM(`Subscription Plan`),
    `Device Used Most Often` = TRIM(`Device Used Most Often`),
    `Genre Preference` = TRIM(`Genre Preference`),
    `Payment History (On-Time/Delayed)` = TRIM(`Payment History (On-Time/Delayed)`),
    `Churn Status (Yes/No)` = TRIM(`Churn Status (Yes/No)`);

-- Categorical Consistency
SELECT DISTINCT `Device Used Most Often` FROM `netflix user data`;
SELECT DISTINCT `Region` FROM `netflix user data`;
SELECT DISTINCT `Genre Preference` FROM `netflix user data`;
SELECT DISTINCT `Payment History (On-Time/Delayed)` FROM `netflix user data`;
SELECT DISTINCT `Subscription Plan` FROM `netflix user data`;
SELECT DISTINCT `Churn Status (Yes/No)` FROM `netflix user data`;

-- Range Checks
SELECT
    SUM(`Customer Satisfaction Score (1-10)` < 1 OR `Customer Satisfaction Score (1-10)` > 10) AS bad_satisfaction,
    SUM(`Engagement Rate (1-10)` < 1 OR `Engagement Rate (1-10)` > 10) AS bad_engagement,
    SUM(`Age` < 10 OR `Age` > 100) AS bad_age,
    SUM(`Daily Watch Time (Hours)` < 0 OR `Daily Watch Time (Hours)` > 24) AS bad_watch_time,
    SUM(`Monthly Income ($)` < 0) AS bad_income,
    SUM(`Subscription Length (Months)` < 1) AS bad_sub_length,
    SUM(`Support Queries Logged` < 0) AS bad_support,
    SUM(`Promotional Offers Used` < 0) AS bad_promo,
    SUM(`Number of Profiles Created` < 1) AS bad_profiles
FROM `netflix user data`;

-- Income_Category
SET SQL_SAFE_UPDATES = 0;
ALTER TABLE `netflix user data`
ADD COLUMN Income_Category VARCHAR(50);
 
UPDATE `netflix user data`
SET Income_Category = CASE
    WHEN `Monthly Income ($)` < 4000 THEN 'Low Income'
    WHEN `Monthly Income ($)` BETWEEN 4000 AND 7500 THEN 'Medium Income'
    ELSE 'High Income'
END;
 
SET SQL_SAFE_UPDATES = 1;

-- Data Type Validation
SHOW COLUMNS FROM `netflix user data`;
 
-- Final Verification
SELECT COUNT(*) AS total_rows FROM `netflix user data`;
SELECT COUNT(*) AS backup_rows FROM `netflix_backup`;   
 
SELECT * FROM `netflix user data` LIMIT 10;



