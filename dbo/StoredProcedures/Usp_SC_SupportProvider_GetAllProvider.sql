  
      
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAllProvider]        
-- =============================================        
/*       
 Author  : Hrishikesh Nangare       
 Create date : 1-10-2024        
 Description : Get All Support Provider        
 Parameters : Exec [Usp_SC_SupportProvider_GetAllProvider]       
 @PageStart=1, @PageSize=1000, @CountryID=1, @StateID=0, @CityID=0,@Name=null, @IsVerified=null,@IsIncludeInactive=1, @IsRangamUser=1      
      
*/      
-- =============================================        
      
@PageStart INT = 1,                      
@PageSize INT = 10,                      
@SortColumn VARCHAR(250) = 'SupportProviderName',                      
@SortOrder NVARCHAR(10) = 'ASC',         
@CountryID INT = 0,      
@StateID INT = 0,      
@CityID INT = 0,      
@Name VARCHAR(100) = NULL,      
@IsVerified bit = 0,      
@IsIncludeInactive bit,      
@IsRangamUser AS BIT       
AS        
     BEGIN        
         BEGIN TRY        
            SET NOCOUNT ON;        
   DECLARE @FirstRecord INT;      
         
   SET @FirstRecord = CASE WHEN @PageStart <= 1 THEN 0                     
    ELSE (@PageStart - 1) * @PageSize                     
   END;       
         
   IF(@CountryID = 0)          
   BEGIN          
    SET @CountryID=0          
   END         
      
   IF(@StateID = 0)          
   BEGIN          
    SET @StateID=0          
   END       
      
   IF(@CityID = 0)          
   BEGIN          
    SET @CityID=0          
   END       
      
   IF(@Name = '' OR @Name = NULL)          
   BEGIN          
    SET @Name=NULL          
   END       
              
   DECLARE @DATA TABLE (      
    SupportProviderID INT NOT NULL,      
    SupportProviderCode VARCHAR(20),      
    SupportProviderName VARCHAR(100),      
    SupportProviderWebsiteID INT NOT NULL,      
    WebsiteText VARCHAR(255),      
    IsActive BIT,      
    IsVerify BIT,      
    VerifyBy VARCHAR(100),      
    CreatedBy VARCHAR(100),      
    CreatedDate DATETIME,      
    VerifyDate DATETIME,      
    StateName VARCHAR(100),      
    CityName VARCHAR(100),      
    ZIPCode VARCHAR(10),      
    Address VARCHAR(MAX),      
    UserID INT,      
    PointOfContact VARCHAR(100)      
   )        
              
   INSERT INTO @DATA      
    SELECT DISTINCT      
     spm.SupportProviderID,        
     spm.SupportProviderCode,        
     spm.SupportProviderName,  
     spw.SupportProviderWebsiteID,      
     spw.WebsiteText,      
     spm.IsActive,        
     spm.IsVerify,      
     (      
      SELECT TOP 1 DisplayUserName FROM UserMaster WITH (NOLOCK) WHERE UserID = spm.VerifyBy      
     ) AS VerifyBy,      
     CASE WHEN spm.CreatedBy = 0 OR spm.CreatedBy = NULL      
      --THEN 'Self'      
      THEN ISNULL((SELECT TOP 1 ContactPersonName FROM SupportProviderContactTxn WITH (NOLOCK)      
         WHERE SupportProviderID = spm.SupportProviderID), spm.SupportProviderID)      
      ELSE ISNULL((SELECT TOP 1 DisplayUserName FROM UserMaster WITH (NOLOCK) WHERE UserID = spm.CreatedBy), spm.SupportProviderName)      
     END AS CreatedBy,      
     spm.CreatedDate,      
     spm.VerifyDate VerifiedDate,       
     vwa.StateName AS StateName,      
     vwa.CityName AS CityName,      
     vwa.ZIPCode AS Zipcode,      
     vwa.FullAddress AS Address,      
     spm.RCIUserID AS UserID,      
     um.DisplayUserName AS PointOfContact      
    FROM SupportProviderMaster spm WITH (NOLOCK)        
    INNER  JOIN SupportProviderWebsite spw       
    ON spw.SupportProviderID = spm.SupportProviderID  
    LEFT JOIN SupportProviderContactTxn ct WITH (NOLOCK)       
    ON ct.SupportProviderID = spm.SupportProviderID      
 LEFT JOIN SupportProviderAddressTxn spat    
 ON spat.SupportProviderID = spm.SupportProviderID     
    LEFT JOIN vw_AddressDetail vwa WITH (NOLOCK)       
    ON vwa.AddressID = spat.AddressID       
    LEFT JOIN UserMaster um WITH (NOLOCK)       
    on spm.RCIUserID = um.UserID      
    WHERE       
    --((@IsRangamUser = 1 AND 1=1) OR (spm.IsActive = 1 AND spm.IsVerify=1))           
    --AND 
	((@CountryID =0 AND 1=1) OR (@CountryID > 0 AND vwa.CountryID = @CountryID))      
    AND ((@StateID =0 AND 1=1) OR (@StateID > 0 AND vwa.StateID = @StateID))      
    AND ((@CityID =0 AND 1=1) OR (@CityID > 0 AND vwa.CityID=@CityID))      
    AND ((@Name IS NULL AND 1=1) OR (@Name IS NOT NULL AND spm.SupportProviderName LIKE '%' + @Name + '%'))      
    AND ((@IsVerified IS NULL AND 1=1) OR (ISNULL(spm.IsVerify,0) = @IsVerified))      
    AND ((@IsIncludeInactive=1 AND 1=1) OR (spm.IsActive=1))          
          
   SELECT * FROM       
   (      
    SELECT ROW_NUMBER() over (ORDER BY SupportProviderID  ASC) AS RowNum,       
    Count(*) over () AS TotalCount,      
    SupportProviderID,      
    SupportProviderCode,      
    SupportProviderName,      
    SupportProviderWebsiteID,      
    WebsiteText,      
    IsActive,      
    IsVerify,      
    VerifyBy,      
    CreatedBy,      
    CreatedDate,      
    VerifyDate AS VerifiedDate,      
    StateName,      
    CityName,      
    Address,      
    UserID,      
    PointOfContact      
    FROM @DATA      
   )AS T      
   ORDER BY     
    CASE WHEN @SortColumn = 'SupportProviderName' AND @SortOrder ='ASC' THEN SupportProviderName END ASC,                      
    CASE WHEN @SortColumn = 'SupportProviderName'  AND @SortOrder ='DESC' THEN SupportProviderName END DESC,      
    CASE WHEN @SortColumn = 'WebsiteText' AND @SortOrder ='ASC' THEN WebsiteText END ASC,                      
    CASE WHEN @SortColumn = 'WebsiteText'  AND @SortOrder ='DESC' THEN WebsiteText END DESC,      
    CASE WHEN @SortColumn = 'IsActive' AND @SortOrder ='ASC' THEN IsActive END ASC,                      
    CASE WHEN @SortColumn = 'IsActive'  AND @SortOrder ='DESC' THEN IsActive END DESC,          
    CASE WHEN @SortColumn = 'CreatedDate' AND @SortOrder ='ASC' THEN CreatedDate END ASC,                      
    CASE WHEN @SortColumn = 'CreatedDate'  AND @SortOrder ='DESC' THEN CreatedDate END DESC,      
    CASE WHEN @SortColumn = 'VerifiedDate' AND @SortOrder ='ASC' THEN VerifiedDate END ASC,                      
    CASE WHEN @SortColumn = 'VerifiedDate'  AND @SortOrder ='DESC' THEN VerifiedDate END DESC      
    --CASE WHEN @SortColumn = 'CountryName' AND @SortOrder ='ASC' THEN CountryName END ASC,                      
    --CASE WHEN @SortColumn = 'CountryName'  AND @SortOrder ='DESC' THEN CountryName END DESC,      
    --CASE WHEN @SortColumn = 'StateName' AND @SortOrder ='ASC' THEN StateName END ASC,                      
    --CASE WHEN @SortColumn = 'StateName'  AND @SortOrder ='DESC' THEN StateName END DESC,      
    --CASE WHEN @SortColumn = 'CityName' AND @SortOrder ='ASC' THEN CityName END ASC,                      
    --CASE WHEN @SortColumn = 'CityName'  AND @SortOrder ='DESC' THEN CityName END DESC      
      
   Offset @FirstRecord ROWS                    
   FETCH NEXT @PageSize ROWS ONLY                    
   OPTION(RECOMPILE);      
         END TRY        
         BEGIN CATCH        
             EXEC dbo.Usperrorhandling;        
         END CATCH;        
     END;

GO

