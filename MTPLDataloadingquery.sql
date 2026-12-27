CREATE DATABASE IF NOT EXISTS mtpl;
USE mtpl;
SET GLOBAL local_infile = 1;

-- Frequency table: one row per policy
DROP TABLE IF EXISTS freq;
CREATE TABLE freq (
  IDpol      INT PRIMARY KEY,
  ClaimNb    INT,
  Exposure   DECIMAL(10,6),
  VehPower   INT,
  VehAge     INT,
  DrivAge    INT,
  BonusMalus INT,
  VehBrand   VARCHAR(10),
  VehGas     VARCHAR(20),
  Area       VARCHAR(5),
  Density    INT,
  Region     VARCHAR(50)
);

LOAD DATA LOCAL INFILE 'C:/Users/YourUser/Downloads/freMTPL2freq.csv'
INTO TABLE freq
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@id, ClaimNb, Exposure, VehPower, VehAge, DrivAge, BonusMalus,
 VehBrand, VehGas, Area, Density, Region)
SET IDpol = @id + 0;

SHOW WARNINGS LIMIT 10;

-- Severity table: one row per claim
DROP TABLE IF EXISTS sev;
CREATE TABLE sev (
  IDpol       INT,
  ClaimAmount DECIMAL(14,2),
  INDEX (IDpol)
);

LOAD DATA LOCAL INFILE 'C:/Users/YourUser/Downloads/freMTPL2sev.csv'
INTO TABLE sev
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@id, ClaimAmount)
SET IDpol = @id + 0;

SHOW WARNINGS LIMIT 10;

-- Row counts
SELECT COUNT(*) AS freq_rows FROM freq;
SELECT COUNT(*) AS sev_rows FROM sev;