
CREATE PROCEDURE[Usp_SC_SupportProvider_PotentialJobs_GetAll_CandidateFilter_Status]   
-- =============================================   
-- Author:  Shilpa K   
-- Create date: 04 AUG 2024   
-- Description: Get all assigned candidates to the user with count for candidate   
-- EXEC Usp_SC_SupportProvider_PotentialJobs_GetAll_CandidateFilter_Status 32,1,12245,null,null,null,null   
-- =============================================   
@SupportProviderID AS INT = 0   
,@CountryID INT = 0   
,@UserID INT=0   
,@Keywords NVARCHAR(500) = '""'   
,@CityIDs VARCHAR(2000) = NULL   
,@StateIDs VARCHAR(2000) = NULL   
,@ZipCodeIds AS NVARCHAR(2000) = NULL   
   
AS   
BEGIN   
 BEGIN TRY   
   SET NOCOUNT ON;   
   
    DECLARE @Cnt int=0   
     
     
  CREATE TABLE #BasicSearch(CandidateID INT,AssignID INT);     
  CREATE TABLE #BasicKeywords (CandidateID INT);     
  CREATE TABLE #BasicCountry (CandidateID INT);     
   
  CREATE TABLE #BasicMaster(AssignID int,AssignText VARCHAR(100));     
     
  INSERT INTO #BasicMaster(AssignID,AssignText)   
  SELECT 1,'Disconnected Candidates'      
     
  INSERT INTO #BasicMaster(AssignID,AssignText)   
  SELECT 2,'My Assigned Candidates'   
      
  CREATE TABLE #AssociateClient (ClientID INT); 
 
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
				SELECT ClientID FROM ClientMaster CM WITH(NOLOCK)  WHERE CM.IsActive=1 
			END 
 
 
  INSERT INTO #BasicSearch(CandidateID,AssignID)   
  SELECT distinct CCM.CandidateID,1     
  FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK)   
  INNER JOIN (select CandidateID FROM ResumeMatch RM WITH (NOLOCK)  
		WHERE RequirementID IN( 
		SELECT RST.RequirementID FROM RequirementStatusTxn RST WITH (NOLOCK)  
					INNER JOIN RequirementMaster RM WITH(NOLOCK) 
						ON RST.RequirementID=RM.RequirementID 
					INNER JOIN #AssociateClient AC  
						ON AC.ClientID=RM.ClientID 
					INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) 
						ON RUT.RequirementID=RM.RequirementID 
				WHERE StatusID IN (1,7) -- Open Status/Pipeline 
					AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today 
					AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead 
				) 
		Group By CandidateID) RM 
			ON RM.CandidateID = CCM.CandidateID 
  INNER JOIN Candidatemaster CM WITH (NOLOCK)   
   ON CM.CandidateID = CCM.CandidateID   
  WHERE CCM.SupportProviderID = @SupportProviderID AND  CCM.IsActive = 0 AND CCM.StatusID = 5   
     
  UNION    
     
  SELECT distinct CCM.CandidateID,2          
  FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK)   
  INNER JOIN CandidateAssignTxn CAT WITH (NOLOCK)    
   ON CAT.CandidateID = CCM.CandidateID           
  INNER JOIN (select CandidateID FROM ResumeMatch RM WITH (NOLOCK)  
		WHERE RequirementID IN( 
		SELECT RST.RequirementID FROM RequirementStatusTxn RST WITH (NOLOCK)  
					INNER JOIN RequirementMaster RM WITH(NOLOCK) 
						ON RST.RequirementID=RM.RequirementID 
					INNER JOIN #AssociateClient AC  
						ON AC.ClientID=RM.ClientID 
					INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) 
						ON RUT.RequirementID=RM.RequirementID 
				WHERE StatusID IN (1,7) -- Open Status/Pipeline 
					AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today 
					AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead 
				) 
		Group By CandidateID) RM 
			ON RM.CandidateID = CCM.CandidateID 
  WHERE CCM.SupportProviderID = @SupportProviderID    
   AND  CCM.IsActive = 1    
   AND CCM.StatusID in (2,5) AND CAT.UserID = @UserID   
      
         
   IF @CountryID IS NOT NULL AND @CountryID > 0   
    BEGIN    
     IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL     
      BEGIN          
       INSERT INTO #BasicCountry(CandidateID)     
       SELECT distinct CCM.CandidateID     
       FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK)   
       inner join #BasicSearch bs on bs.CandidateID=CCM.CandidateID   
       INNER JOIN ResumeMatch RM WITH (NOLOCK)   
        ON RM.CandidateID = CCM.CandidateID   
       INNER JOIN Candidatemaster CM WITH (NOLOCK)   
        ON CM.CandidateID = CCM.CandidateID   
       INNER JOIN CandidateContactTxn RL WITH (NOLOCK)     
        ON RM.CandidateID = RL.CandidateID     
       INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)     
        ON RL.AddressID=RLOC.AddressID     
       WHERE RLOC.CountryID=@CountryID     
      END    
     ELSE     
      BEGIN     
       INSERT INTO #BasicCountry(CandidateID)     
       SELECT distinct CCM.CandidateID     
       FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK)   
       inner join #BasicSearch bs on bs.CandidateID=CCM.CandidateID   
       INNER JOIN ResumeMatch RM WITH (NOLOCK)   
        ON RM.CandidateID = CCM.CandidateID   
       INNER JOIN Candidatemaster CM WITH (NOLOCK)   
        ON CM.CandidateID = CCM.CandidateID   
       INNER JOIN CandidateContactTxn RL WITH (NOLOCK)     
        ON RM.CandidateID = RL.CandidateID    
       INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)     
        ON RL.AddressID=RLOC.AddressID     
       INNER JOIN (     
        SELECT ZIPCodeID     
        FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)     
        WHERE ZCM.CountryID=@CountryID AND ZCM.StateName IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))     
        UNION      
        SELECT ZIPCodeID     
        FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)     
        WHERE ZCM.CountryID=@CountryID AND ZCM.CityName IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))     
        UNION      
        SELECT ZIPCodeID     
        FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)     
         WHERE ZCM.CountryID=@CountryID AND ZCM.ZIPcode IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))     
        )x on x.ZIPCodeID=RLOC.ZIPCodeID    
        
       END              
    END   
   ELSE IF @StateIDs IS NOT NULL OR @CityIDs IS NOT NULL OR @ZipCodeIds IS NOT NULL     
    BEGIN   
     INSERT INTO #BasicCountry(CandidateID)     
     SELECT distinct CCM.CandidateID     
     FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK)        
     INNER JOIN ResumeMatch RM WITH (NOLOCK)   
      ON RM.CandidateID = CCM.CandidateID   
     INNER JOIN #BasicSearch tmp      
      ON tmp.CandidateID=RM.CandidateID     
     INNER JOIN Candidatemaster CM WITH (NOLOCK)   
      ON CM.CandidateID = CCM.CandidateID   
     INNER JOIN CandidateContactTxn RL WITH (NOLOCK)     
      ON RM.CandidateID = RL.CandidateID     
     INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)     
      ON RL.AddressID=RLOC.AddressID     
     INNER JOIN (     
      SELECT ZIPCodeID     
      FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)     
      WHERE ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))     
      UNION      
      SELECT ZIPCodeID     
      FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)     
      WHERE ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))     
      UNION      
      SELECT ZIPCodeID     
      FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)     
       WHERE ZCM.CountryID=@CountryID   
       AND ZCM.ZIPCodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))     
      )x on x.ZIPCodeID=RLOC.ZIPCodeID    
        
    END   
   ELSE   
    BEGIN     
     INSERT INTO #BasicCountry(CandidateID)     
     SELECT CandidateID FROM #BasicSearch   
    END    
      
   IF @Keywords IS NOT NULL AND @Keywords <> '""'     
    BEGIN        
     SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);     
     INSERT INTO #BasicKeywords(CandidateID)   
     SELECT DISTINCT    
      RM.CandidateID     
     FROM CandidateMaster RM WITH (NOLOCK)     
     INNER JOIN #BasicSearch tmp      
      ON tmp.CandidateID=RM.CandidateID    
     INNER JOIN vw_SC_CandidateBasicDetail CBD WITH(NOLOCK)   
      ON CBD.CandidateID = RM.CandidateID   
     AND EXISTS    
      (SELECT value FROM STRING_SPLIT(@Keywords, ',')               
      WHERE dbo.UDF_SC_TrimX(value)<>'' AND (cbd.candidatename like '%'+ value+'%')  )   
     UNION     
     SELECT DISTINCT     
      RM.CandidateID     
     FROM DisplayCandidateResume RM WITH (NOLOCK)     
     INNER JOIN #BasicSearch tmp      
      ON tmp.CandidateID=RM.CandidateID     
     WHERE CONTAINS(RM.HTMLResumeContent, @Keywords)     
    END     
   ELSE     
    BEGIN     
     INSERT INTO #BasicKeywords(CandidateID)     
     SELECT CandidateID FROM #BasicSearch     
    END   
   
      
      
  SELECT BM.AssignText as [Label],sum(s.cnt) AS [Count]   
    , BM.AssignID as Id 
   FROM #BasicMaster BM    
  left JOIN (select Count(0)as cnt,s.AssignID   
   FROM #BasicSearch s       
   inner JOIN #BasicKeywords k     
    ON k.CandidateID=s.CandidateID     
   inner JOIN #BasicCountry c    
    ON c.CandidateID=s.CandidateID group by s.AssignID ) s   
   ON s.AssignID=BM.AssignID   
  Group By BM.AssignText,BM.AssignID order by BM.AssignID desc   
     
  DROP TABLE #BasicSearch   
  DROP TABLE #BasicCountry   
  DROP TABLE #BasicKeywords   
  DROP TABLE #BasicMaster   
  drop table #AssociateClient 
   SET NOCOUNT OFF;   
 END TRY   
 BEGIN CATCH   
  EXEC uspErrorHandling;   
    END CATCH;   
END

GO

