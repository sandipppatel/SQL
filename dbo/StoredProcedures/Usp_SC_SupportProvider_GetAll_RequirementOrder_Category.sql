
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_RequirementOrder_Category]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 01 JUNE 2023  
-- Description : Get all category with count for Candidate Search jobs  
-- EXEC Usp_SC_SupportProvider_GetAll_RequirementOrder_Category  'Developer',1,null,'1',NULL  
-- EXEC Usp_SC_SupportProvider_GetAll_RequirementOrder_Category '',1,null,null,null,32,12245,0,0  
---------------- HISTORY  
/*  
Date  Author  Description  
20230704 Suchit  Potential Matches condition added  
20230821 Haresh  add apperroved associate employer condition  
*/  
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
    WHERE ReferredByCompanyID = @SupportProviderID  
     AND CM.IsActive=1 --client Status Active  
     AND CRT.IsActive=1 -- associate employer status active  
     AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved   
   END  
  ELSE  
   BEGIN  
    INSERT INTO #AssociateClient(ClientID)  
    SELECT ClientID FROM ClientMaster CM WITH(NOLOCK) WHERE CM.IsActive=1  
   END  
  IF(@MenuItemID=1)--Saved Jobs  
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
     --ON RUT.RequirementID=RM.RequirementID  
    WHERE StatusID IN (1,7) -- Open Status/Pipeline  
     --AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today  
     --AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead  
     AND RM.RequirementID IN   
     (SELECT RequirementID FROM Selection WITH(NOLOCK))  
--Applied Job  
   END  
  ELSE IF(@MenuItemID=3) -- Potential Match | Suchit  
   BEGIN       
    INSERT INTO #BasicSearchRequirement(RequirementID, SCNT)    
    SELECT DISTINCT RM.RequirementID ,@SCNT  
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
    LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK)  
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
      
   SELECT   
    CM.CategoryName AS Label,   
    COUNT(RM.RequirementID) AS [Count]  
   FROM  CategoryMaster CM WITH (NOLOCK)       
   INNER JOIN RequirementMaster RM WITH (NOLOCK)   
    ON CM.CategoryID = RM.CategoryID          
   INNER JOIN #BasicKeywordsRequirement k ON K.RequirementID=RM.RequirementID  
   INNER JOIN #BasicCountryRequirement c ON c.RequirementID=k.RequirementID   
   GROUP BY CM.CategoryName   
   ORDER BY COUNT(RM.RequirementID) DESC  
      
     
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

