
    
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_RequirementOrder_Location]     
-- =============================================     
-- Author  : Shilpa Kulkarni    
-- Create date : 12 AUG 2024    
-- Description : Get all status with count for Candidate search job page     
-- EXEC Usp_SC_Company_GetAll_RequirementOrder_Location 'Project Coordinator',1,null,NULL,'6902',32,12245,0     
-- EXEC Usp_SC_Company_GetAll_RequirementOrder_Location null,null,null,NULL,NULL     
-- =============================================     
     
@Keywords NVARCHAR(500) = '""'     
,@CountryID INT = 1     
,@CityIDs VARCHAR(500) = NULL     
,@StateIDs VARCHAR(500) = NULL     
,@ZipCodeIds AS NVARCHAR(500) = NULL     
,@SupportProviderID INT=0     
,@UserID INT=0     
,@MenuItemID INT=0     
,@CandidateID INT = 0     
     
 AS     
 BEGIN     
    BEGIN TRY     
  SET NOCOUNT ON;                  
     
  DECLARE @SCNT INT = 1     
  IF @Keywords != '""'     
   BEGIN     
    SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);     
   END;     
  CREATE TABLE #BasicSearchRequirement (RequirementID INT, SCNT INT);     
  CREATE TABLE #AssociateClient (ClientID INT);     
     
  CREATE TABLE #BasicKeywordsRequirement (RequirementID INT);     
  CREATE TABLE #BasicCountryRequirement (RequirementID INT);     
       
     
     
  DECLARE @IsVMP BIT     
  SELECT @IsVMP=ISNULL(IsVMP,0) FROM SupportProviderMaster WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID     
     
  IF(@IsVMP=1)     
   BEGIN     
    INSERT INTO #AssociateClient(ClientID)     
         
    SELECT CRT.ClientID     
    FROM ClientReferralTxn CRT WITH (NOLOCK)      
    INNER JOIN ClientMaster C WITH (NOLOCK)     
     ON C.ClientID = CRT.ClientID       
    INNER JOIN SupportProviderMaster CM WITH (NOLOCK)      
     ON CM.SupportProviderID = CRT.ReferredByCompanyID       
    INNER JOIN ClientReferralStatusTxn CRST WITH (NOLOCK)      
     ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId             
    WHERE CM.SupportProviderID = @SupportProviderID     
     AND CM.IsActive=1 --client Status Active     
     AND CRT.IsActive=1 -- associate employer status active     
     AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved      
   END     
  ELSE     
   BEGIN     
    INSERT INTO #AssociateClient(ClientID)     
    SELECT ClientID FROM ClientMaster CM WITH(NOLOCK) WHERE CM.IsActive=1 --client Status Active     
   END     
     
  IF(@MenuItemID=1)     
   BEGIN     
    INSERT INTO #BasicSearchRequirement(RequirementID,SCNT)     
    SELECT DISTINCT RM.RequirementID,@SCNT     
    FROM RequirementMaster RM WITH (NOLOCK)     
    INNER JOIN #AssociateClient AC      
     ON AC.ClientID=RM.ClientID     
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)     
     ON RST.RequirementID = RM.RequirementID     
    INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)     
     ON RUT.RequirementID=RM.RequirementID     
    WHERE StatusID IN (1,7) -- Open Status/Pipeline     
     AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today     
     AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead     
     AND RM.RequirementID IN      
      (SELECT RequirementID FROM UserRequirementActivityTxn WITH(NOLOCK)      
       WHERE JobActivityTypeID=2 AND UserID=@UserID ) --SAVE Job     
   END     
  ELSE IF(@MenuItemID=2) --Applied Jobs     
   BEGIN     
    INSERT INTO #BasicSearchRequirement(RequirementID,SCNT)     
    SELECT DISTINCT RM.RequirementID,@SCNT     
    FROM RequirementMaster RM WITH (NOLOCK)     
    INNER JOIN #AssociateClient AC      
     ON AC.ClientID=RM.ClientID     
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)     
     ON RST.RequirementID = RM.RequirementID     
    --INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)     
    -- ON RUT.RequirementID=RM.RequirementID     
    WHERE StatusID IN (1,7) -- Open Status/Pipeline     
     --AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today     
     --AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead     
     AND RM.RequirementID IN      
      (SELECT RequirementID FROM Selection WITH(NOLOCK)      
        ) --Applied Job     
   END     
  ELSE IF(@MenuItemID=3) -- Potential Match | Suchit     
   BEGIN          
    INSERT INTO #BasicSearchRequirement(RequirementID)       
    SELECT DISTINCT RM.RequirementID      
    FROM ResumeMatch RM WITH (NOLOCK)     
     INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID           
     INNER JOIN RequirementMaster RMS WITH (NOLOCK)     
      ON RMS.RequirementID = RM.RequirementID        
     INNER JOIN #AssociateClient AC      
      ON AC.ClientID=RMS.ClientID     
     INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)     
      ON RUT.RequirementID=RM.RequirementID     
    WHERE StatusID IN (1,7) -- Open Status/Pipeline     
     AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today     
     AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead     
     AND CandidateId = @CandidateID          
   END     
  ELSE     
   BEGIN     
    INSERT INTO #BasicSearchRequirement(RequirementID,SCNT)     
    SELECT RM.RequirementID,@SCNT     
    FROM RequirementMaster RM WITH (NOLOCK)     
    INNER JOIN #AssociateClient AC      
     ON AC.ClientID=RM.ClientID     
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)     
     ON RST.RequirementID = RM.RequirementID     
    INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)     
     ON RUT.RequirementID=RM.RequirementID     
    WHERE StatusID IN (1,7) -- Open Status/Pipeline     
     AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today     
     AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead     
   END     
       
  --==========================================================     
  --By Location     
  --==========================================================     
  IF (@CountryID IS NOT NULL AND @CountryID > 0)     
   BEGIN     
    SET @SCNT = @SCNT + 1      
    IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL     
     BEGIN     
      INSERT INTO #BasicCountryRequirement(RequirementID)     
      SELECT RM.RequirementID     
      FROM RequirementMaster RM WITH (NOLOCK)     
      INNER JOIN #BasicSearchRequirement tmp      
       ON tmp.RequirementID=RM.RequirementID     
      INNER JOIN RequirementLocation RL WITH (NOLOCK)     
       ON RM.RequirementID = RL.RequirementID     
      INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)     
       ON RL.AddressID=RLOC.AddressID     
      WHERE RLOC.CountryID=@CountryID     
     END     
    ELSE     
     BEGIN     
      INSERT INTO #BasicCountryRequirement(RequirementID)     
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
       FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)     
        WHERE ZCM.CountryID=@CountryID AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))     
       UNION      
       SELECT ZIPCodeID     
       FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)     
        WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))     
       UNION      
       SELECT ZIPCodeID     
       FROM ZIPCodeMaster ZCM WITH(NOLOCK)     
       WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))     
      )x on x.ZIPCodeID=RLOC.ZIPCodeID             
     END         
   END     
  ELSE     
   BEGIN     
    INSERT INTO #BasicCountryRequirement     
    SELECT RequirementID     
     FROM #BasicSearchRequirement tmp           
   END     
  --==========================================================     
  --By Jobtitle and Keywords     
  --==========================================================     
  IF @Keywords IS NOT NULL AND @Keywords <> '""'     
   BEGIN     
    SET @SCNT = @SCNT + 1       
    INSERT INTO #BasicKeywordsRequirement(RequirementID)     
    SELECT DISTINCT RM.RequirementID     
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
    SELECT RequirementID     
     FROM #BasicSearchRequirement tmp           
   END     
     
     
      
  --SELECT *,@SCNT   FROM #BasicSearchRequirement order by SCNT desc     
  IF EXISTS (SELECT 1 FROM #BasicSearchRequirement) OR (@MenuItemID = 3)     
   BEGIN         
    ;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY RequirementID ORDER BY RequirementID) RN,RequirementID     
     FROM #BasicSearchRequirement     
    )       
         
    SELECT CTE.RequirementID      
    into #TempReqID FROM CTE         
    WHERE RN = @SCNT     
         
         
         
    SELECT      
     ISNULL(AM.CityName, '') + ', ' + ISNULL(AM.StateName, '') AS Label,      
     COUNT(RM.RequirementID)  AS [Count],     
     AM.CityID AS Id     
    FROM RequirementMaster RM WITH (NOLOCK)     
    INNER JOIN #BasicKeywordsRequirement k ON K.RequirementID=RM.RequirementID     
    INNER JOIN #BasicCountryRequirement c ON c.RequirementID=k.RequirementID             
    INNER JOIN RequirementLocation RL WITH (NOLOCK)     
     ON RM.RequirementID = RL.RequirementID     
    INNER JOIN vw_SC_AddressDetail AM WITH (NOLOCK)     
     ON RL.AddressID = AM.AddressID     
    GROUP BY AM.CityID, ISNULL(AM.CityName, '') + ', ' + ISNULL(AM.StateName, '')      
    ORDER BY COUNT(RM.RequirementID) DESC      
    DROP TABLE #TempReqID     
   END     
        
   DROP TABLE #BasicSearchRequirement     
   DROP TABLE #AssociateClient     
        
   DROP TABLE #BasicKeywordsRequirement      
   DROP TABLE #BasicCountryRequirement      
     
   SET NOCOUNT OFF;     
  END TRY     
 BEGIN CATCH     
  EXEC uspErrorHandling;     
    END CATCH;     
END

GO

