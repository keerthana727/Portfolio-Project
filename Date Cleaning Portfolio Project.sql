/*

Cleaning Data in SQL Queries

*/

Select *
From portfolioProject..NashvilleHousing


-- Standarize Date Format

Select saleDateConverted, CONVERT(Date, SaleDate)
From portfolioProject..NashvilleHousing

Update NashvilleHousing
SET SaleDate = CONVERT(Date, SaleDate)

ALTER TABLE NashvilleHousing
ADD saleDateConverted Date;

Update NashvilleHousing
SET saleDateConverted = CONVERT(Date, SaleDate)


-- Populate Property Address data

Select *
From portfolioProject..NashvilleHousing
-- Where PropertyAddress is NULL
order by ParcelID

Select a.parcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress)
From portfolioProject..NashvilleHousing a
JOIN portfolioProject..NashvilleHousing b
    on a.ParcelID = b.ParcelID
    AND a.[UniqueID ] <> b.[UniqueID ]
Where a.PropertyAddress is NULL

update a
SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
From portfolioProject..NashvilleHousing a
JOIN portfolioProject..NashvilleHousing b
    on a.ParcelID = b.ParcelID
    AND a.[UniqueID ] <> b.[UniqueID ]
Where a.PropertyAddress is NULL



-- Breaking out Address into Individual Columns( Address, Cit, State)


Select PropertyAddress
From portfolioProject..NashvilleHousing

SELECT 
SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress)-1 ) as Address
,SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress)+1 , LEN(PropertyAddress)) as Address
From portfolioProject..NashvilleHousing

ALTER TABLE NashvilleHousing
ADD PropertySplitAddress Nvarchar(255);

Update NashvilleHousing
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress)-1 ) 


ALTER TABLE NashvilleHousing
ADD PropertySplitCity Nvarchar(255);

Update NashvilleHousing
SET PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress)+1 , LEN(PropertyAddress)) 

Select *
From portfolioProject..NashvilleHousing





Select OwnerAddress
From portfolioProject..NashvilleHousing


Select
PARSENAME(REPLACE(OwnerAddress,',', '.') ,3),
PARSENAME(REPLACE(OwnerAddress,',', '.') ,2),
PARSENAME(REPLACE(OwnerAddress,',', '.') ,1)
From portfolioProject..NashvilleHousing

ALTER TABLE NashvilleHousing
ADD OwnerSplitAddress Nvarchar(255);

Update NashvilleHousing
SET OwnerSplitAddress  = PARSENAME(REPLACE(OwnerAddress,',', '.') ,3)

ALTER TABLE NashvilleHousing
ADD OwnerSplitCity Nvarchar(255);


Update NashvilleHousing
SET OwnerSplitCity  = PARSENAME(REPLACE(OwnerAddress,',', '.') ,2)


ALTER TABLE NashvilleHousing
ADD OwnerSplitState Nvarchar(255);

Update NashvilleHousing
SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress,',', '.') ,1)



-- Change Y and N to Yes and No in "Sold as Vacant" Field

Select Distinct(SoldAsVacant), Count(SoldAsVacant)
From portfolioProject..NashvilleHousing
Group by SoldAsVacant
order by 2



Select SoldAsVacant
, CASE When SoldAsVacant = 'Y' THEN 'Yes'
       When SoldAsVacant = 'N' THEN 'NO'
       Else SoldAsVacant
       END
From portfolioProject..NashvilleHousing

UPDATE NashvilleHousing
SET SoldAsVacant = CASE When SoldAsVacant = 'Y' THEN 'Yes'
       When SoldAsVacant = 'N' THEN 'NO'
       Else SoldAsVacant
       END



-- Remove Duplicates

WITH RowNumCTE AS(
Select *,
     ROW_NUMBER() OVER (
     PARTITION BY ParcelID,
                  PropertyAddress,
                  SalePrice,
                  SaleDate,
                  LegalReference
                  ORDER BY 
                      UniqueID
                      ) row_num
From portfolioProject..NashvilleHousing
)
select *
From RowNumCTE
Where row_num > 1
order by PropertyAddress


select *
From portfolioProject..NashvilleHousing


-- Delete Unused Columns

Select *
From portfolioProject..NashvilleHousing


ALTER TABLE portfolioProject..NashvilleHousing
DROP COLUMN OwnerAddress, TaxDistrict, PropertyAddress

ALTER TABLE portfolioProject..NashvilleHousing
DROP COLUMN SaleDate
