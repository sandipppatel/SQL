CREATE PROCEDURE[Usp_SC_SupportProvider_PotentialJobs_GetAll_Candidate]     
-- =============================================     
-- Author:  Shilpa K    
-- Create date: 04 AUG 2024     
-- EXEC Usp_SC_SupportProvider_PotentialJobs_GetAll_Candidate 4572,104562,1,null,null,null,null     

-- =============================================     
@SupportProviderID AS INT = 0     
,@UserID INT=0       
,@CountryID INT = 0     
,@Keywords NVARCHAR(500) = '""'     
,@CityIDs VARCHAR(2000) = NULL     
,@StateIDs VARCHAR(2000) = NULL     
,@ZipCodeIds AS NVARCHAR(2000) = NULL     
,@Skills AS VARCHAR(2000) = NULL     
,@Experience AS INT = 0     
,@Miles AS INT = 0     
,@ZipCode AS VARCHAR(10) = NULL     
,@RestrictedToClients  AS VARCHAR(250) = NULL       
,@AssignedCandidates AS VARCHAR(50) = NULL       
,@PageNo AS INT = 1     
,@PageSize AS INT = 10         
,@OrderBy AS VARCHAR(250) = 'Date'       
,@SortBy AS VARCHAR(10) = 'DESC'       
       
AS     
BEGIN     
 BEGIN TRY     
   SET NOCOUNT ON;     
     
  DECLARE @Cnt int=0     
  DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;       
     
  CREATE TABLE #BasicSearch(CandidateID INT);        
  CREATE TABLE #AssignSearch(CandidateID INT);       
  CREATE TABLE #BasicSkills(CandidateID INT);       
  CREATE TABLE #BasicKeywords (CandidateID INT);       
  CREATE TABLE #BasicCountry (CandidateID INT);       
  CREATE TABLE #RestrictSearch(CandidateID INT);       
         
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
     
     
     
  INSERT INTO #BasicSearch(CandidateID)         
  SELECT Cand.CandidateID               
        FROM SupportProviderCandidateConnection Cand  WITH (NOLOCK)       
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
   ON RM.CandidateID = Cand.CandidateID        
  WHERE Cand.SupportProviderID = @SupportProviderID       
     
  --my assingned and discoonected candidate     
  DECLARE @IsExist INT=0     
  DECLARE @IsInLoop INT=0     
  SELECT @IsExist=data FROM dbo.Udf_SC_Split(@AssignedCandidates,',') where Data=1     
  IF(@IsExist=1)     
   BEGIN     
    SET @IsInLoop=1     
    INSERT INTO #AssignSearch(CandidateID)         
    SELECT distinct CCM.CandidateID           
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
   END     
           
  SET @IsExist=0     
  SELECT @IsExist=data FROM dbo.Udf_SC_Split(@AssignedCandidates,',') where Data=2 --my assing     
  IF(@IsExist=2)     
   BEGIN     
    SET @IsInLoop=1     
    INSERT INTO #AssignSearch(CandidateID)         
    SELECT distinct CCM.CandidateID             
    FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK)         
    INNER JOIN SupportProviderCandidateAssignTxn CAT WITH (NOLOCK)          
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
       
   END     
  IF(@IsInLoop=0)     
   BEGIN     
    INSERT INTO #AssignSearch(CandidateID)         
    SELECT CandidateID FROM #BasicSearch     
   END     
  
  -- select 155   
   --select * from #BasicSearch     
  -------------------     
  -- Skills     
  --------------------------------------------------------------     
  IF @Skills IS NOT NULL AND @Skills <> ''       
   BEGIN       
    INSERT INTO #BasicSkills       
    SELECT DISTINCT  Cand.CandidateID        
    FROM #BasicSearch cand       
    INNER JOIN CandidateResume CR WITH (NOLOCK)        
     ON Cand.CandidateID = CR.CandidateID       
    INNER JOIN ResumeSkills RS WITH (NOLOCK)        
     ON CR.ResumeID = RS.ResumeID       
    INNER JOIN SkillDetail SD WITH (NOLOCK)        
     ON RS.SkillsID = SD.SkillsID       
    INNER JOIN SkillMaster SM WITH (NOLOCK)        
     ON SD.SkillID = SM.SkillID       
    WHERE SM.SkillName IN (SELECT data FROM dbo.Udf_SC_Split(@Skills,','))                      
   END      
  ELSE     
   BEGIN     
    INSERT INTO #BasicSkills(CandidateID)     
    SELECT CandidateID FROM #BasicSearch     
   END     
  --end of skill--------------------------------------------------------------     
       
  --------Restriction---------------------------------------------------------     
  IF @RestrictedToClients IS NOT NULL AND @RestrictedToClients  <> ''       
   BEGIN       
    INSERT INTO #RestrictSearch       
    SELECT DISTINCT Cand.CandidateID        
    FROM #BasicSearch cand       
    INNER JOIN CandidateMaster CAN WITH (NOLOCK)        
     ON Cand.CandidateID = CAN.CandidateID     
    WHERE CAN.ClientID IN (SELECT data FROM dbo.Udf_SC_Split(@RestrictedToClients,','))                      
   END       
  ELSE     
   BEGIN     
    INSERT INTO #RestrictSearch(CandidateID)     
    SELECT CandidateID FROM #BasicSearch     
   END     
  ----------------------------------------------------------------------------     
     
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
      FROM  Candidatemaster CCM  WITH (NOLOCK)     
      inner join #BasicSearch bs on bs.CandidateID=CCM.CandidateID     
      INNER JOIN ResumeMatch RM WITH (NOLOCK)     
       ON RM.CandidateID = CCM.CandidateID     
      INNER JOIN CandidateContactTxn RL WITH (NOLOCK)       
       ON RM.CandidateID = RL.CandidateID      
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
       FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)       
        WHERE ZCM.CountryID=@CountryID AND ZCM.ZIPCodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))       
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
     
     
         
  --  select * from #BasicSearch        
  --select * from #AssignSearch     
  --select * from #BasicSkills       
  --select * from #BasicKeywords     
  --select * from #BasicCountry      
  --select * from #RestrictSearch      
  SELECT          
   CBD.CandidateID,        
   CBD.FirstName,       
   CBD.LastName,          
   ISNULL(CBD.FirstName, '')+' '+ISNULL(CBD.LastName, '') AS CandidateName ,             
   CBD.Email,       
   CBD.Mobile AS PhoneNumber,     
   CBD.MainAddress,     
   CBD.City,       
   CBD.State,       
   CBD.ZipCode,       
   CM.ClientID,       
   CMA.ClientName,       
   CM.OtherClientJobRestrictTime,        
   CM.CountryID,                    
   JobTitleText = (SELECT STUFF((SELECT ','+ LTRIM(RTRIM(JM.JobTitleText))       
    FROM CandidateDesiredJobTitleTxn CDJT WITH(NOLOCK)       
    LEFT JOIN JobTitleMaster JM WITH(NOLOCK)       
     ON JM.JobTitleID = CDJT.JobTitleID       
    WHERE CDJT.CandidateID =  FS.CandidateID        
    FOR XML PATH('')), 1, 1, '')),             
   CBD.CreatedDate,       
   resumes.ResumeID  AS ResumeId,                 
   TotalCount=COUNT(0) OVER()         
      ,PotentialMatchTitle= CASE WHEN RMatch.Cnt >0 THEN      
    'Matched with '+ ISNULL(JTM.JobTitleText,CTM.CategoryName) +' and '+ LTRIM(RTRIM(STR(RMatch.Cnt))) +' more'     
   else     
    'Matched with '+ ISNULL(JTM.JobTitleText,CTM.CategoryName)     
   END     
  FROM #BasicSearch FS        
  INNER JOIN #AssignSearch assign           
   ON assign.CandidateID=FS.CandidateID           
  INNER JOIN #BasicSkills bs        
   ON bs.CandidateID=FS.CandidateID           
  INNER JOIN #BasicKeywords bk        
   ON bk.CandidateID=FS.CandidateID           
  INNER JOIN #BasicCountry bc        
   ON bc.CandidateID=FS.CandidateID      
  INNER JOIN #RestrictSearch restricts        
   ON restricts.CandidateID=FS.CandidateID         
  LEFT JOIN vw_SC_CandidateBasicDetail CBD WITH (NOLOCK)      
   ON CBD.CandidateID = FS.CandidateID        
  LEFT JOIN CandidateMaster CM WITH (NOLOCK)      
   ON CBD.CandidateID = CM.CandidateID      
  LEFT JOIN (     
   SELECT CandidateID,ResumeMatchID=MAX(ResumeMatchID),COUNT(0)Cnt FROM ResumeMatch RM WITH(NOLOCK)     
   WHERE RM.RequirementID IN(     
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
   Group By CandidateID     
  )RMatch ON RMatch.CandidateID=CM.CandidateID     
  LEFT JOIN ResumeMatch Rmt WITH(NOLOCK)     
   ON rmt.ResumeMatchID=RMatch.ResumeMatchID     
  LEFT JOIN RequirementMaster jobs WITH(NOLOCK)     
   ON jobs.RequirementID=Rmt.RequirementID     
  LEFT JOIN JobTitleMaster JTM WITH(NOLOCK)     
   ON JTM.JobTitleID=jobs.JobTitleID     
  LEFT JOIN CategoryMaster CTM WITH(NOLOCK)     
   ON CTM.CategoryID=jobs.CategoryID     
  LEFT JOIN (SELECT ResumeID,CandidateID,ROW_NUMBER() OVER(PARTITION BY CandidateID ORDER BY ResumeID DESC) RowNum       
   FROM SubmissionResume SR  WITH (NOLOCK)        
   )resumes on resumes.CandidateID=FS.CandidateID and resumes.RowNum=1       
  LEFT JOIN ClientMaster CMA  WITH (NOLOCK) ON CMA.ClientID = CM.ClientID       
                    
  ORDER BY      
  CASE  WHEN @OrderBy = 'Date' AND (@SortBy = 'DESC')       
   THEN CBD.CreatedDate       
  END DESC,       
  CASE WHEN @OrderBy = 'Date'AND (@SortBy = 'ASC')       
   THEN CBD.CreatedDate       
  END ASC                     
  OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY       
        OPTION(RECOMPILE);      
     
     
  --drop temp table     
     
  DROP TABLE #BasicSearch        
  DROP TABLE #AssignSearch     
  DROP TABLE #BasicSkills       
  DROP TABLE #BasicKeywords     
  DROP TABLE #BasicCountry      
  DROP TABLE #RestrictSearch     
  DROP TABLE #AssociateClient     
   SET NOCOUNT OFF;     
 END TRY     
 BEGIN CATCH     
  EXEC uspErrorHandling;     
    END CATCH;     
END

GO

