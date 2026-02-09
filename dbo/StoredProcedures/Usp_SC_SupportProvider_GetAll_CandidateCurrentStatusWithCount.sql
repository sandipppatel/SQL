


CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_GetAll_CandidateCurrentStatusWithCount]   
-- =============================================   
-- Author:  Shilpa Kulkarni   
-- Create date: 25-07-2024   
-- Description: Get all cureent status with count for candidate   
-- EXEC Usp_SC_SupportProvider_GetAll_CandidateCurrentStatusWithCount 'vibh',0,null,null,null,4572  
-- =============================================   
@Keywords NVARCHAR(500) = '""'   
,@CountryID INT = 1   
,@CityIDs VARCHAR(500) = NULL   
,@StateIDs VARCHAR(500) = NULL   
,@ZipCodeIds AS NVARCHAR(500) = NULL   
,@SupportProviderID INT=0
,@UserID INT=0
AS   
BEGIN   
 BEGIN TRY   
   SET NOCOUNT ON;   
   
  DECLARE @SCNT INT = 1   
  --IF @Keywords != '""'   
  -- BEGIN   
  --  SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);   
  -- END;   
     
  CREATE TABLE #TempCandidateIDs (CandidateID INT);   
  CREATE TABLE #BasicSearchCandidate (CandidateID INT);    
  CREATE TABLE #tmpAssessmentData(CandidateID INT, ActionTaken INT, MultipleSelectionID INT, UserID INT,SelectionID INT);   
  CREATE TABLE #tmpResult(Label VARCHAR(200), [Count] INT);   
   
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
   
  INSERT INTO #BasicSearchCandidate   
  SELECT DISTINCT CM.CandidateID   
  FROM CandidateMaster CM WITH (NOLOCK)   
  INNER JOIN SupportProviderCandidateConnection CCM WITH(NOLOCK)   
   ON CCM.CandidateID=CM.CandidateID   
  WHERE CCM.SupportProviderID=@SupportProviderID AND CCM.StatusID IN (2,5);    
     
  --==========================================================   
  --By Location   
  --==========================================================   
  IF (@CountryID IS NOT NULL AND @CountryID > 0)   
   BEGIN   
    SET @SCNT = @SCNT + 1    
    IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL   
     BEGIN   
      INSERT INTO #BasicSearchCandidate(CandidateID)   
      SELECT CM.CandidateID   
      FROM CandidateMaster CM WITH (NOLOCK)   
      INNER JOIN #BasicSearchCandidate tmp    
       ON tmp.CandidateID=CM.CandidateID   
      INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)   
       ON CCT.CandidateID = CM.CandidateID   
      INNER JOIN vw_SC_AddressDetail AM WITH(NOLOCK)   
       ON CCT.AddressID=AM.AddressID   
      WHERE AM.CountryID=@CountryID   
     END   
    ELSE   
     BEGIN         
      INSERT INTO #BasicSearchCandidate(CandidateID)   
      SELECT CM.CandidateID   
      FROM CandidateMaster CM WITH (NOLOCK)   
      INNER JOIN #BasicSearchCandidate tmp    
       ON tmp.CandidateID=CM.CandidateID   
      INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)   
       ON CCT.CandidateID = CM.CandidateID   
      INNER JOIN vw_SC_AddressDetail AM WITH(NOLOCK)   
       ON CCT.AddressID=AM.AddressID   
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
      )x on x.ZIPCodeID=AM.ZIPCodeID           
     END       
   END   
  ELSE   
   BEGIN   
     DECLARE @FilterLocation INT=0   
     IF @StateIDs IS NOT NULL OR  @CityIDs IS NOT NULL OR @ZipCodeIds IS NOT NULL   
      BEGIN   
       SET @FilterLocation=1   
      END   
        
     IF(@FilterLocation=1)   
      BEGIN   
       print 'not any of this state or city or xipcode'     
       INSERT INTO #BasicSearchCandidate(CandidateID)   
       SELECT CM.CandidateID   
       FROM CandidateMaster CM WITH (NOLOCK)   
       INNER JOIN #BasicSearchCandidate tmp    
        ON tmp.CandidateID=CM.CandidateID   
       INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)   
        ON CCT.CandidateID = CM.CandidateID   
       INNER JOIN vw_SC_AddressDetail AM WITH(NOLOCK)   
        ON CCT.AddressID=AM.AddressID   
       INNER JOIN (   
        SELECT ZIPCodeID   
        FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)   
         WHERE ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))   
        UNION    
        SELECT ZIPCodeID   
        FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)   
         WHERE  ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))   
        UNION    
        SELECT ZIPCodeID   
        FROM ZIPCodeMaster ZCM WITH(NOLOCK)   
        WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))   
       )x on x.ZIPCodeID=AM.ZIPCodeID    
       SET @SCNT = @SCNT + 1;   
      END   
   END   
   
   
   
  --==========================================================   
  --By Jobtitle and Keywords   
  --==========================================================   
  IF @Keywords IS NOT NULL AND @Keywords <> '""'   
   BEGIN   
    SET @SCNT = @SCNT + 1     
    INSERT INTO #BasicSearchCandidate   
    SELECT CBD.CandidateID   
    FROM #BasicSearchCandidate tmp   
    INNER JOIN vw_SC_CandidateBasicDetail CBD WITH(NOLOCK)   
     ON CBD.CandidateID = tmp.CandidateID   
    AND EXISTS (SELECT value FROM STRING_SPLIT(@Keywords, ',')               
     WHERE dbo.UDF_SC_TrimX(value)<>'' AND (cbd.candidatename like '%'+ value+'%'))   
   END     
   
   ;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY CandidateID) RN,CandidateID   
     FROM #BasicSearchCandidate   
    )     
    INSERT INTO #TempCandidateIDs(CandidateID)   
    SELECT CTE.CandidateID    
    FROM CTE   
    INNER JOIN CandidateMaster CM WITH(NOLOCK)   
     ON CTE.CandidateID = CM.CandidateID   
    --WHERE RN = @SCNT   
    ORDER BY CM.CreatedDate DESC,CM.CandidateID DESC   
   
   -- print str(@SCNT)   
   --select * from #BasicSearchCandidate   
   --select * from #TempCandidateIDs
      
   SELECT    
   [Id]=1    
   ,[Count]=COUNT(0)   
   ,[Label]='Candidate Applied'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE AppliedBy=1 -- Candidate Applied   
      
  UNION    
   SELECT    
   [Id]=2   
   , [Count]=COUNT(0)   
   ,[Label]='Provider Applied'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   LEFT JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE AppliedBy=2 -- provider Applied   
      
  UNION   
   SELECT    
    [Id]=3   
    ,[Count]=COUNT(0)   
    ,[Label]='Rangam Applied'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE AppliedBy=3 -- Rangam Applied   
      
  UNION   
   SELECT    
    [Id]=4   
    ,[Count]=COUNT(0)   
    ,[Label]='Submitted by Rangam'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE submissionID IS NOT NULL   
      
  UNION   
   SELECT   
    [Id]=5   
    ,[Count]=COUNT(0)   
    ,[Label]='Shortlisted'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE ShortlistedID IS NOT NULL   
   
  UNION   
   SELECT   
    [Id]=6   
    ,[Count]=COUNT(0)   
    ,[Label]='Interview in Progress'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE InterviewID IS NOT NULL AND InterviewResultID=1 --pending   
  UNION   
   SELECT   
    [Id]=7   
    ,[Count]=COUNT(0)   
    ,[Label]='Interview Completed'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE InterviewID IS NOT NULL AND InterviewResultID=3 --completed   
  UNION   
   SELECT   
    [Id]=8   
    ,[Count]=COUNT(0)   
    ,[Label]='Offer Sent'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE OfferReceivedID IS NOT NULL   
  UNION   
   SELECT   
    [Id]=9   
    ,[Count]=COUNT(0)   
    ,[Label]='Offer Accepted'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE OfferAcceptedID IS NOT NULL   
  UNION   
   SELECT   
    [Id]=10   
    ,[Count]=COUNT(0)   
    ,[Label]='Not Selected'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE NotSubmittedID IS NOT NULL   
  UNION   
   SELECT   
    [Id]=11   
    ,[Count]=COUNT(0)   
    ,[Label]='Withdrawn'   
   FROM vw_SC_SupportProvider_Candidate_Status S   
   INNER JOIN #TempCandidateIDs TT    
    ON TT.CandidateID=S.CandidateID   
   INNER JOIN RequirementMaster RM WITH(NOLOCK)   
    ON RM.RequirementID=S.RequirementID   
   INNER JOIN #AssociateClient AC    
    ON AC.ClientID=RM.ClientID   
   WHERE WithdrawID IS NOT NULL   
    
   DROP TABLE #AssociateClient   
   DROP TABLE #TempCandidateIDs   
   DROP TABLE #BasicSearchCandidate   
   DROP TABLE #tmpAssessmentData   
   DROP TABLE #tmpResult   
   
    
   SET NOCOUNT OFF;   
 END TRY   
 BEGIN CATCH   
  EXEC uspErrorHandling;   
    END CATCH;   
END

GO

