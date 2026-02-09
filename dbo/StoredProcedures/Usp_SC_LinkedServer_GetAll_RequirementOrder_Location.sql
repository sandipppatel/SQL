  
CREATE PROCEDURE[dbo].[Usp_SC_LinkedServer_GetAll_RequirementOrder_Location]    
-- =============================================    
-- Author  : Haresh Kyada    
-- Create date : 23 NOV 2023    
-- Description : Get all status with count for Candidate search job page    
-- EXEC Usp_SC_LinkedServer_GetAll_RequirementOrder_Location 'Developer',1,null,NULL,NULL   
-- =============================================
/* --Update History          
-------------------------------------------------------------------------------          
--Sr.No      Updated date    Updated By   Description           
-- 1.        7 Nov 2025    Ravisha    Added condition when @RegionName does not have value   
          emea and has value equal to clientname then get that client id and show that client's data  
*/ 
@Keywords NVARCHAR(500) = '""'    
,@CountryName  VARCHAR(150) = NULL      
,@CityIDs VARCHAR(2000) = NULL    
,@StateIDs VARCHAR(2000) = NULL    
,@ZipCodeIds AS NVARCHAR(2000) = NULL    
,@ClientID INT=0     
,@CompanyID INT=0    
,@RegionName VARCHAR(50) = NULL    
 AS    
 BEGIN    
    BEGIN TRY    
  SET NOCOUNT ON;                 
  
  CREATE TABLE #BasicSearchRequirement (RequirementID INT);      
  CREATE TABLE #BasicKeywordsRequirement (RequirementID INT);      
  CREATE TABLE #BasicCountryRequirement (RequirementID INT);      
    
  IF @RegionName is null      
  BEGIN      
    SET @RegionName = ''       
  END     
    
  declare @emea varchar(50),@RegionClientID INT = NULL;      
     Set @emea = (Select top 1 keyvalue FROM appconfig where keytext='KeyWord.EMEARegion')    
  
  IF (LOWER(@RegionName) != LOWER(@emea) )  
  BEGIN  
	 IF EXISTS (SELECT 1 FROM ClientMaster WITH(NOLOCK) WHERE LOWER(ClientName) = LOWER(@RegionName) AND IsActive = 1)   
	 BEGIN  
		SET @RegionClientID = (SELECT ClientID FROM ClientMaster WITH(NOLOCK) WHERE LOWER(ClientName) = LOWER(@RegionName) AND IsActive = 1)   
	 END  
  END
  --====== Default OPEN AND PIPELINE====================================================      
  INSERT INTO #BasicSearchRequirement(RequirementID)    
  SELECT DISTINCT RM.RequirementID    
  FROM RequirementMaster RM WITH (NOLOCK)    
  INNER JOIN ClientMaster CM WITH (NOLOCK)    
   ON CM.ClientID = RM.ClientID    
  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)    
   ON RST.RequirementID = RM.RequirementID    
  WHERE RM.CompanyID=@CompanyID AND IsDisplayOnRangamSite = 1 AND ---StatusID IN (1, 10)  
  ( StatusID  = 1   
       OR (StatusID = 10 and  
            CAST(RM.CreatedDate as date) > DATEADD(month,-6, getdate())    )  
       ) ------ Open Status/Pipeline    
  AND (@ClientID>0 AND CM.ClientID=@ClientID OR (@ClientID=0 AND 1=1)) -- Open Status/Pipeline     
    AND (    
    LOWER(@RegionName) != LOWER(@emea) -- allow all for non-EMEA    
    OR (    
        LOWER(@RegionName) = LOWER(@emea)    
        AND RM.CountryID NOT IN (1, 2, 6, 4, 33, 34, 35)    
    )    
)
  --- Below Code to check when regionName has clientname like 'pfizer'
 AND (      
  (@RegionClientID IS NULL AND 1 = 1   )   
    OR (      
        @RegionClientID IS NOT NULL   
        AND CM.ClientID = @RegionClientID  
    )      
   )  
    
  --==========================================================        
 --By Location        
 --==========================================================        
 IF (@CountryName IS NOT NULL )      
  BEGIN      
   IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL      
    BEGIN           
     INSERT INTO #BasicCountryRequirement      
     SELECT RM.RequirementID      
     FROM RequirementMaster RM WITH (NOLOCK)      
     INNER JOIN #BasicSearchRequirement tmp       
      ON tmp.RequirementID=RM.RequirementID      
     INNER JOIN RequirementLocation RL WITH (NOLOCK)      
      ON RM.RequirementID = RL.RequirementID      
     INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)      
      ON RL.AddressID=RLOC.AddressID      
     WHERE RLOC.CountryName=@CountryName      
    END      
  ELSE      
   BEGIN      
    INSERT INTO #BasicCountryRequirement      
    SELECT RM.RequirementID      
    FROM RequirementMaster RM WITH (NOLOCK)      
    INNER JOIN #BasicSearchRequirement tmp       
     ON tmp.RequirementID=RM.RequirementID      
    INNER JOIN RequirementLocation RL WITH (NOLOCK)      
     ON RM.RequirementID = RL.RequirementID      
    INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)      
     ON RL.AddressID=RLOC.AddressID      
    INNER JOIN (      
     SELECT ZIPCodeID      
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH(NOLOCK)      
     WHERE ZCM.CountryName=@CountryName AND ZCM.StateName IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, '#'))      
     UNION       
     SELECT ZIPCodeID      
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH(NOLOCK)      
     WHERE ZCM.CountryName=@CountryName AND ZCM.CityName IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, '#'))      
     UNION       
     SELECT ZIPCodeID      
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH(NOLOCK)      
      WHERE ZCM.CountryName=@CountryName AND ZCM.ZIPcode IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, '#'))      
     )x on x.ZIPCodeID=RLOC.ZIPCodeID       
         
         
    END          
  END      
 ELSE IF @StateIDs IS NOT NULL OR @CityIDs IS NOT NULL OR @ZipCodeIds IS NOT NULL      
  BEGIN    
   INSERT INTO #BasicCountryRequirement      
    SELECT RM.RequirementID      
    FROM RequirementMaster RM WITH (NOLOCK)      
    INNER JOIN #BasicSearchRequirement tmp       
     ON tmp.RequirementID=RM.RequirementID      
    INNER JOIN RequirementLocation RL WITH (NOLOCK)      
     ON RM.RequirementID = RL.RequirementID      
    INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)      
     ON RL.AddressID=RLOC.AddressID      
    INNER JOIN (      
     SELECT ZIPCodeID      
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH(NOLOCK)      
     WHERE ZCM.StateName IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, '#'))      
     UNION       
     SELECT ZIPCodeID      
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH(NOLOCK)      
     WHERE ZCM.CityName IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, '#'))      
     UNION       
     SELECT ZIPCodeID      
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH(NOLOCK)      
      WHERE ZCM.CountryName=@CountryName    
      AND ZCM.ZIPcode IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, '#'))      
     )x on x.ZIPCodeID=RLOC.ZIPCodeID     
         
  END    
 ELSE    
  BEGIN      
   INSERT INTO #BasicCountryRequirement      
   SELECT RequirementID FROM #BasicSearchRequirement      
  END       
     
 --==========================================================      
 --By Jobtitle and Keywords      
 --==========================================================      
 IF @Keywords IS NOT NULL AND @Keywords <> '""'      
  BEGIN      
   SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);     
   INSERT INTO #BasicKeywordsRequirement      
   SELECT DISTINCT     
    RM.RequirementID      
   FROM RequirementMaster RM WITH (NOLOCK)      
   INNER JOIN #BasicSearchRequirement tmp       
    ON tmp.RequirementID=RM.RequirementID      
   INNER JOIN JobTitleMASter JT WITH (NOLOCK)      
    ON RM.JobTitleID = JT.JobTitleID      
   WHERE CONTAINS(JT.JobTitleText, @Keywords)      
   UNION      
   SELECT DISTINCT      
    RM.RequirementID      
   FROM RequirementMaster RM WITH (NOLOCK)      
   INNER JOIN #BasicSearchRequirement tmp       
    ON tmp.RequirementID=RM.RequirementID      
   WHERE CONTAINS(RM.RequirementJobDescription, @Keywords)      
  END      
 ELSE      
  BEGIN      
   INSERT INTO #BasicKeywordsRequirement      
   SELECT RequirementID FROM #BasicSearchRequirement      
  END    
    
    
        
  SELECT     
   ISNULL(AM.CityName, '') + ', ' + ISNULL(AM.StateName, '') AS Label,     
   COUNT(RM.RequirementID)  AS [Count],    
   ISNULL(AM.CityName, '') + ', ' + ISNULL(AM.StateShortName, '') AS LabelValue    
  FROM RequirementMaster RM WITH (NOLOCK)    
  INNER JOIN #BasicKeywordsRequirement k      
   ON k.RequirementID=RM.RequirementID      
  INNER JOIN #BasicCountryRequirement c     
   ON c.RequirementID=RM.RequirementID      
  INNER JOIN RequirementLocation RL WITH (NOLOCK)    
   ON RM.RequirementID = RL.RequirementID    
  INNER JOIN vw_SC_AddressDetail AM WITH (NOLOCK)    
   ON RL.AddressID = AM.AddressID    
  GROUP BY AM.CityID, ISNULL(AM.CityName, '') + ', ' + ISNULL(AM.StateName, '') ,    
  ISNULL(AM.CityName, '') + ', ' + ISNULL(AM.StateShortName, '')    
  ORDER BY COUNT(RM.RequirementID) DESC     
    
  DROP TABLE #BasicSearchRequirement;      
  DROP TABLE #BasicKeywordsRequirement       
  DROP TABLE #BasicCountryRequirement       
      
   SET NOCOUNT OFF;    
  END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling;    
    END CATCH;    
END

GO

