-- Data Cleaning

CREATE DATABASE PROJECT;
USE project;

CREATE TABLE housing_data(
UniqueID INT,
ParcelID VARCHAR(50),	
LandUse	VARCHAR(50),
PropertyAddress	VARCHAR(50),
SaleDate DATE,
SalePrice VARCHAR(10),
LegalReference VARCHAR(50),
SoldAsVacant VARCHAR(10),
OwnerName VARCHAR(50),
OwnerAddress VARCHAR(50),	
Acreage DOUBLE,
TaxDistrict VARCHAR(50),	
LandValue DOUBLE,
BuildingValue DOUBLE,	
TotalValue	DOUBLE,
YearBuilt Year,
Bedrooms INT,
FullBath INT,
HalfBath int
);

LOAD DATA LOCAL INFILE 'C:/Users/dell/OneDrive - Aakash Educational Services Ltd/Desktop/Housing_data.csv'
INTO TABLE housing_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';

SELECT * FROM Housing_data;
SELECT COUNT(*) FROM Housing_data;
DROP Table Housing_data;

-- STANDARDIZE DATE FORMAT

SELECT saledate
FROM Housing_data;

 -- Populate PropertyAddress data
 
SELECT PropertyAddress
FROM Housing_data;

SELECT PropertyAddress
FROM Housing_data
WHERE PropertyAddress is NULL;

SELECT *
FROM Housing_data
WHERE PropertyAddress is NULL;

SELECT *
FROM Housing_data
ORDER BY ParcelID;

SELECT a.parcelID,a.propertyAddress,b.parcelID,b.PropertyAddress, IFNULL(a.propertyAddress,b.prOPertyAddress)
FROM Housing_data AS a
JOIN Housing_data AS b
ON a.ParcelID=b.ParcelID
AND a.UniqueID <> b.UniqueID
WHERE a.PropertyADDRESS is NULL;

UPDATE housing_data a
JOIN housing_data b
ON a.ParcelID = b.ParcelID
AND a.UniqueID <> b.UniqueID
SET a.PropertyAddress = IFNULL(a.PropertyAddress, b.PropertyAddress)
WHERE a.PropertyAddress IS NULL;

SET SQL_SAFE_UPDATES = 0;

SELECT
Substring(PropertyAddress,1,CHARINDEX(',',PropertyAddress)-1) AS Address,
Substring(PropertyAddress,CHARINDEX(',',PropertyAddress)+1, Length(PropertyAddress)) AS Address
FROM Housing_data;

-- add column
-- update 

SELECT * FROM Housing_data;

-- Owner Address split
SELECT
SUBSTRING_INDEX(OwnerAddress, ',', 1) AS Address,
SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1) AS City,
SUBSTRING_INDEX(OwnerAddress, ',', -1) AS State
FROM housing_data;

-- Changing Y and N to Yes and No in SoldASvacant

SELECT DISTINCT Soldasvacant,count(soldasvacant)
FROM Housing_data
GROUP by soldasvacant
ORDER BY 2;

SELECT Soldasvacant,
CASE
WHEN soldasvacant='Y' THEN "Yes"
WHEN soldasvacant='N' THEN "No"
ELSE soldasvacant
END as newsoldasvacant
FROM Housing_data;

UPDATE Housing_data
SET soldasvacant=CASE
WHEN soldasvacant="Y" THEN "Yes"
WHEN soldasvacant="N" THEN "No"
ELSE soldasvacant
END;

SET SQL_SAFE_UPDATES = 0;

-- Remove Duplicates USING CTE

WITH RowNumCTE AS(
SELECT *,
row_number() OVER (PARTITION BY ParcelID,PropertyAddress,Saleprice,Saledate,LegalReference ORDER BY UniqueID) row_no
FROM Housing_data
) 
SELECT *
FROM RowNumCTE
WHERE Row_no>1
ORDER BY UNIQUEID;

DELETE FROM housing_data
WHERE UniqueID IN (
    WITH RowNumCTE AS (
        SELECT UniqueID,
        ROW_NUMBER() OVER (
            PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
            ORDER BY UniqueID
        ) AS row_no
        FROM housing_data
    )
    SELECT UniqueID
    FROM RowNumCTE
    WHERE row_no > 1
);

SET SQL_SAFE_UPDATES = 0;


-- DELETE Unused Columns

ALTER TABLE Housing_data
DROP Column OwnerAddress;

ALTER TABLE Housing_data
DROP Column PropertyAddress;

ALTER TABLE Housing_data
DROP Column TaxDistrict;

SELECT * FROM Housing_data;
