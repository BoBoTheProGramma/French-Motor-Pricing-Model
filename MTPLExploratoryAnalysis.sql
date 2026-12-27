-- Match policies from severity table that have claims to the frequency table. 
SELECT sev.IDpol, ClaimAmount 
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol;

-- Shows me all policies with claims and their frequencies, severities, and pure premiums.
SELECT freq.IDpol,freq.ClaimNb, ClaimNb/Exposure As Frequency, AVG(ClaimAmount) As Severity, (AVG(ClaimAmount) * (ClaimNb/Exposure)) AS Pure_Premium
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP By freq.IDpol;

-- Shows me policies that have higher frequencies and their claim amounts
SELECT freq.IDpol,freq.ClaimNb, SUM(ClaimAmount) AS Total_Claims, ClaimNb/Exposure As Frequency, AVG(ClaimAmount) As Severity
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY freq.IDpol
HAVING freq.ClaimNb > 1;

-- Data Validation: Can I trust the ClaimNb column?

Select freq.IDpol, ClaimNb, count(sev.IDpol) AS My_ClaimNb
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY freq.IDpol
HAVING freq.ClaimNb > 1;

-- Exploratory Analysis

-- What was the highest claim amounts incurred and what are the details?
SELECT *
FROM freq
RIGHT JOIN sev
ON freq.IDpol = sev.IDpol
ORDER BY ClaimAmount DESC
LIMIT 100;

-- What was the highest claim numbers incurred and what are the details?
SELECT freq.IDpol, ClaimNb, DrivAge, AVG(Exposure)
FROM freq
RIGHT JOIN sev
ON freq.IDpol = sev.IDpol
GROUP BY freq.IDpol
ORDER BY ClaimNb DESC;

-- Seems like younger drivers tend to have the worst accidents while older drivers tend to be repeat offenders. Interesting.

-- Let's go further into age shall we



SELECT  DrivAge, SUM(ClaimNb), SUM(ClaimAmount)
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY DrivAge
ORDER BY SUM(ClaimAmount) DESC, SUM(ClaimNb) DESC;
-- The data here is clearly being affected by outliers. Although it is still true that younger people tend to create those outliers. Should we factor that into the data?
-- What About Vehicle Age
SELECT  VehAge, SUM(ClaimNb), SUM(ClaimAmount)
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY VehAge
ORDER BY SUM(ClaimNb) DESC, SUM(ClaimAmount) DESC;

-- Lower vehicle ages tend to lead to more accidents, while vehicleage has more nonlinear effects on claim amounts. Could be attributed to outliers
-- What About Area?
SELECT  Area, SUM(ClaimAmount)
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY Area
ORDER BY SUM(ClaimAmount) DESC;

SELECT  Area, SUM(ClaimNb)
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY Area
ORDER BY SUM(ClaimNb) DESC;

-- The more recent the letter is in the alphabet, the more urban the area is. In terms of both frequency and severity, the medians of these areas attract the highest volume.

-- Let's go even further, what regions are the culprits?
SELECT  Region, SUM(ClaimAmount), SUM(ClaimNb), Sum(Density)
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY Region
ORDER BY SUM(ClaimAmount) DESC, SUM(ClaimNb) DESC, Sum(Density);

-- Regions tend to have a linear affect on frequency and severity. Density is less linear, although lesser densities do have tendencies to produce less and higher densities have tendencies to produce more. Thus for the regional variables, region will have the highest pooling effect of the three in my eventual pricing model, followed by area, then by density.


-- What about vehicle power?

SELECT  VehPower, SUM(ClaimAmount), SUM(ClaimNb)
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY VehPower
ORDER BY SUM(ClaimAmount) DESC, SUM(ClaimNb) DESC;

-- Vehicle power also has non linear behavior but generally lower powered vehicles have higher chances of getting both claims and accidents.


-- What about brand?
SELECT  VehBrand, SUM(ClaimAmount), SUM(ClaimNb)
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY VehBrand
ORDER BY SUM(ClaimAmount) DESC, SUM(ClaimNb) DESC;




-- B2 is the most riskiest brand and B14 is the most riskiest brand.

-- What about gas?
SELECT  VehGas, SUM(ClaimAmount), SUM(ClaimNb)
FROM sev
LEFT JOIN freq
ON freq.IDpol = sev.IDpol
GROUP BY VehGas
ORDER BY SUM(ClaimAmount) DESC, SUM(ClaimNb) DESC;

-- Regular Gas seems to be more costly, but this effect is pretty marginal, especially on the frequency side.

-- If we separate the variables into three categories, age, car type, and location, what can be ascertained? 
-- My assumption is that the car type variables(brand, gas, and power) have some predictive power.
-- Simply because power could be an indicator of driving skill, thus higher skilled drivers are less costly and gravitate to higher power and vice versa.
-- Brand is another thing, maybe certain types of drivers gravitate to certain brands. Gas is possibly the weakest variable for predictive power however.
-- Location has high predictive power, as drivers will be exposed to more risks at certain locations that make them costly to insure.
-- DrivAge is very polarizing, as younger drivers tend to score high on severity while older drivers tend to score high on frequency. However this isn't completely linear.
-- VehAge is actually pretty consistent for frequency, newer vehicles are more likely to get into accidents. Severity is less linear.

-- Preparing the model
SELECT freq.IDpol, ClaimNb, SUM(Exposure) As Exposure, VehPower, VehAge, BonusMalus, VehBrand, VehGas, Area, Density, Region, SUM(ifnull(ClaimAmount, 0)) As ClaimAmount,
	CASE
		WHEN DrivAge BETWEEN 18 AND 25 THEN "18-25"
        WHEN DrivAge BETWEEN 26 AND 35 THEN "26-35"
        WHEN DrivAge BETWEEN 36 AND 45 THEN "36-45"
        WHEN DrivAge BETWEEN 46 AND 55 THEN "46-55"
        WHEN DrivAge BETWEEN 56 AND 65 THEN "56-65"
        WHEN DrivAge BETWEEN 66 AND 75 THEN "66-75"
        WHEN DrivAge BETWEEN 76 AND 85 THEN "76-85"
        WHEN DrivAge BETWEEN 86 AND 100 THEN "86-99"
	END As Age_Group
FROM freq
LEFT JOIN sev
ON freq.IDpol = sev.IDpol
GROUP BY freq.IDpol;


