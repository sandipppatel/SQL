
  
CREATE PROCEDURE[Usp_SC_SupportProvider_Top_Candidate_Status]       
-- =============================================      
-- Author  : Shilpa k      
-- Create date : 25 AUG 2024     
-- Description : Get All Candidate Hiring status for Support Provider      
-- EXEC Usp_SC_SupportProvider_Top_Candidate_Status 4572,null,null,null,1,null      
-- =============================================      
  
      
@SupportProviderID INT=0,      
@Keywords NVARCHAR(500) = '""',      
@CityIDs VARCHAR(200) = NULL,      
@StateIDs VARCHAR(200) = NULL,      
@CountryID INT = 1,      
@ZipCodeIds AS NVARCHAR(500) = NULL      
AS      
BEGIN      
SET NOCOUNT ON;      
 BEGIN TRY      
        
  --set @SupportProviderID=1      
      
  DECLARE @FirstRec INT      
      ,@SCNT INT = 1      
  CREATE TABLE #BasicSearchRequirement (RequirementID INT);        
  CREATE TABLE #TempRequirementIDs (RequirementID INT);      
      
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
      
      
  INSERT INTO #BasicSearchRequirement      
  SELECT DISTINCT RM.RequirementID      
  FROM RequirementMaster RM WITH (NOLOCK)      
  INNER JOIN #AssociateClient AC       
   ON AC.ClientID=RM.ClientID      
      
  IF @Keywords IS NOT NULL AND @Keywords <> '""'      
   BEGIN      
          
    SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);      
   END;      
  --==========================================================      
  --By Location      
  --==========================================================      
  IF (@CountryID IS NOT NULL AND @CountryID > 0)      
   BEGIN      
    print 'country'      
    IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL      
     BEGIN         
       print 'state or city or xipcode'        
      INSERT INTO #BasicSearchRequirement      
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
      print 'not any of this state or city or xipcode'        
      INSERT INTO #BasicSearchRequirement      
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
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)      
  WHERE ZCM.CountryID=@CountryID AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))      
       UNION           SELECT ZIPCodeID      
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)      
        WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))      
       UNION       
       SELECT ZIPCodeID      
       FROM ZIPCodeMaster ZCM WITH(NOLOCK)      
       WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))      
      )x on x.ZIPCodeID=RLOC.ZIPCodeID          
          
     END      
    SET @SCNT = @SCNT + 1;      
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
       INSERT INTO #BasicSearchRequirement      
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
       )x on x.ZIPCodeID=RLOC.ZIPCodeID       
       SET @SCNT = @SCNT + 1;      
      END      
   END      
        
  IF @Keywords IS NOT NULL AND @Keywords <> '""'      
   BEGIN      
     print 'keywords'        
          
    INSERT INTO #BasicSearchRequirement      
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
      
    SET @SCNT = @SCNT + 1      
          
   END      
      
  ;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY RequirementID ORDER BY RequirementID) RN,RequirementID      
   FROM #BasicSearchRequirement      
  )        
  INSERT INTO #TempRequirementIDs      
   SELECT CTE.RequirementID       
   FROM CTE      
   INNER JOIN RequirementMaster RM      
    ON CTE.RequirementID = RM.RequirementID      
   WHERE RN = @SCNT      
   ORDER BY RM.CreatedDate DESC,RM.RequirementID DESC      
      
   print str(@SCNT)      
      
    
   print @Keywords    
     print 'keywords candidate'      
  SELECT TOP 8  S.CandidateID      
    ,MS.MultipleSelectionID      
    --,S.ActionID      
    ,Ms.UserID      
    ,S.RequirementID      
    ,ActionTakenDate=CONVERT(varchar(12),MS.ActionTakenDate,101)       
    ,CandidateName=ISNULL(CM.FirstName,'')+' '+ISNULL(CM.LastName,'')      
    ,JTM.JobTitleText          
   -- ,S.SupportProviderID          
    ,AppliedBy=CASE WHEN OnlineApplied.AppliedByCandidate IS NOT NULL THEN 1       
     WHEN AssessmentUser.UserID=MS.UserID THEN 2      
     WHEN AssessmentUser.SupportProviderID=1 THEN 3      
     ELSE 3      
    END      
   ,Submit.SubmisionDate      
   ,Submit.SubmissionComment      
   ,Submit.SubmissionBy      
   ,Submit.SubmissionID      
      
   ,ShortlistDate =CONVERT(VARCHAR(12),MShort.ActionTakenDate,101)      
   ,ShortM.ShortlistedStatusComment       
   ,ShortlistedBy=ShortUser.DisplayUserName      
   ,ShortM.ShortlistedID      
      
   ,InterviewBy=invUser.DisplayUserName      
   ,InterviewDate=CONVERT(VARCHAR(12),InterviewDetails.InterviewDateTime,101)      
   ,InterviewDetails.InterviewEndTime      
   ,InterviewDetails.InterviewStartTime      
   ,InterviewDetails.InterviewAppeal      
   ,InterviewDetails.InterviewType            
  -- ,InterviewDetails.TimeZoneId      
   ,InterviewDetails.Notes      
   ,InterviewDetails.InterviewDetailID      
   ,IRM.InterviewResultText      
--   ,TimeZoneName=Tz.StandardName      
   ,IM.InterviewResultID      
   ,IM.InterviewID      
         
   ,NotSelectedDate=CONVERT(VARCHAR(12),MNotSelect.ActionTakenDate,101)      
 --  ,MNotSelect.NotSubmittedComment      
   ,NotSelectedBy=NotSelectUser.DisplayUserName      
   ,MNotSelect.NotSubmittedID      
      
   ,OfferReceivedDate=CONVERT(VARCHAR(12),MOR.ActionTakenDate,101)      
   ,ORM.OfferReceivedComment      
   ,ORM.IsOfferReceived      
   ,OfferBy=OfferUser.DisplayUserName      
   ,ORM.OfferReceivedID      
      
    ,OfferDecisionID=CASE WHEN OBCTxn.OfferDecisionID IS NULL AND ORM.OfferReceivedID>0 THEN       
     CASE WHEN ORM.IsOfferReceived=1 THEN      
      0 --       
     ELSE      
      3 -- declined      
     END      
    ELSE      
     OBCTxn.OfferDecisionID       
   END      
      
   ,OAM.HiringStatusID      
   ,OAM.OfferAcceptedID      
   ,OfferDate=CONVERT(VARCHAR(12),MOffer.ActionTakenDate,101)      
   ,OfferAcceptedBy=OfferAcceptUser.DisplayUserName      
   ,OfferAcceptedComment=OAM.Comment       
   ,OrderBy=2      
   ,WithdrawID      
   ,WithdrawComment      
   ,WithdrawDate=CONVERT(VARCHAR(12),WMS.ActionTakenDate,101)      
   FROM #TempRequirementIDs tempRM      
   INNER JOIN Selection S WITH(NOLOCK)      
    ON S.RequirementID=tempRM.RequirementID      
   INNER JOIN CandidateMaster CM WITH(NOLOCK)      
    ON CM.CandidateID=S.CandidateID      
   INNER JOIN RequirementMaster RM WITH(NOLOCK)      
    ON RM.RequirementID=S.RequirementID      
   INNER JOIN JobTypeMaster JType WITH(NOLOCK)      
     ON JType.JobTypeID=RM.JobTypeID      
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)      
    ON JTM.JobTitleID=RM.JobTitleID      
      
   LEFT JOIN SingleSelection SS WITH(NOLOCK)      
    ON SS.SelectionID=S.SelectionID      
   LEFT JOIN MultipleSelection MS WITH(NOLOCK)       
    ON MS.SelectionID=S.SelectionID  AND MS.ActionTaken=SS.ActionID      
   LEFT JOIN UserMaster AssessmentUser WITH(NOLOCK)      
    ON AssessmentUser.UserID=MS.UserID      
      
   LEFT JOIN MultipleSelection WMS WITH(NOLOCK) ON WMS.SelectionID=S.SelectionID AND WMS.ActionTaken=10 -- withdrwan      
   LEFT JOIN  withdrawmaster WM WITH(NOLOCK)      
    ON WM.MultipleSelectionID=WMS.MultipleSelectionID      
         
   LEFT JOIN (SELECT DISTINCT S1.CandidateID,      
      1  AS AppliedByCandidate,       
      S1.SelectionID,      
      MS1.UserID       
     FROM CandidateSelfApplied CSA WITH(NOLOCK)       
     LEFT JOIN MultipleSelection MS1 WITH(NOLOCK)       
      ON MS1.MultipleSelectionID = CSA.MultipleSelectionID      
     INNER JOIN Selection S1 WITH(NOLOCK)       
      ON MS1.SelectionID = S1.SelectionID      
     WHERE MS1.ActionTaken in (2,3)      
    ) AS OnlineApplied       
     ON OnlineApplied.CandidateID = CM.CandidateID       
      AND OnlineApplied.SelectionID = S.SelectionID      
      
   LEFT JOIN ( SELECT       
     SubmisionDate=CONVERT(VARCHAR(12),MSub.ActionTakenDate,101)      
     ,SC.SubmissionComment      
     ,SubmissionBy=SubUser.DisplayUserName      
     ,sTxn.SubmissionID      
     ,S.SelectionID      
    FROM  SubmissionMaster Submit WITH(NOLOCK)      
    INNER JOIN SubmissionTxn sTxn WITH(NOLOCK)      
     ON sTxn.SubmissionID=Submit.SubmissionID      
    INNER JOIN MultipleSelection MSub WITH(NOLOCK)      
     ON MSub.MultipleSelectionID=sTxn.MultipleSelectionID AND MSub.ActionTaken=3      
    INNER JOIN Selection S WITH(NOLOCK)      
     ON S.SelectionID=MSub.SelectionID      
    INNER JOIN RequirementMaster RM WITH(NOLOCK)      
     ON RM.RequirementID=S.RequirementID      
    LEFT JOIN SubmissionComment SC WITH(NOLOCK)      
     ON SC.SubmissionID=sTxn.SubmissionID      
    LEFT JOIN UserMaster SubUser WITH(NOLOCK)      
     ON SubUser.UserID=MSub.UserID      
    --WHERE Submit.SubmissionStatus=2       
   )Submit ON Submit.SelectionID=S.SelectionID      
   LEFT JOIN MultipleSelection MShort WITH(NOLOCK)      
    ON MShort.SelectionID=S.SelectionID AND MShort.ActionTaken=4      
   LEFT JOIN ShortlistedMaster ShortM WITH(NOLOCK)      
    ON ShortM.MultipleSelectionID=MShort.MultipleSelectionID       
   LEFT JOIN UserMaster ShortUser WITH(NOLOCK)      
    ON ShortUser.UserID=MShort.UserID      
      
   LEFT JOIN MultipleSelection MInv WITH(NOLOCK)      
    ON MInv.SelectionID=S.SelectionID AND MInv.ActionTaken=5      
   LEFT JOIN InterviewTxn iTxn WITH(NOLOCK)      
    ON itxn.MultipleSelectionID=MInv.MultipleSelectionID      
   LEFT JOIN InterviewMaster IM WITH(NOLOCK)      
    ON IM.InterviewID=iTxn.InterviewID      
   LEFT JOIN (SELECT       
    ROW_NUMBER()OVER (PARTITION BY InterviewID ORDER BY InterviewDetailID DESC)RowNum      
     ,InterviewID      
     ,InterviewDateTime      
     ,InterviewResultID      
     ,InterviewAppeal      
     ,InterviewType      
     ,InterviewStartTime       
     ,InterviewEndTime      
--     ,TimeZoneId  --=ISNULL([Id],15)      
     ,Notes      
     ,InterviewDetailID      
    FROM InterviewDetail WITH(NOLOCK)      
    )InterviewDetails ON  InterviewDetails.RowNum=1 AND InterviewDetails.InterviewID=IM.InterviewID       
   LEFT JOIN InterviewResultMaster IRM WITH(NOLOCK)      
    ON IRM.InterviewResultID=InterviewDetails.InterviewResultID      
   LEFT JOIN UserMaster InvUser WITH(NOLOCK)      
    ON InvUser.UserID=MInv.UserID      
   --LEFT JOIN TimeZone TZ WITH(NOLOCK)      
   -- ON TZ.Id=InterviewDetail.TimeZoneId      
   LEFT JOIN (      
    SELECT Row_Number()OVER(Partition BY SelectionID Order BY MultipleSelectionID ASC)RowNum      
     ,NotSubmittedID      
     ,NotSubmittedComment      
     ,MultipleSelectionID       
     ,SelectionID      
     ,ActionTakenDate      
     ,UserID      
    FROM (      
    select NotSubmittedID      
     ,NotSubmittedComment      
     ,NSM.MultipleSelectionID      
     ,NMS.SelectionID      
     ,NMS.ActionTakenDate      
     ,NMS.UserID      
    from  NotSubmittedMaster NSM WITH(NOLOCK)      
    INNER JOIN MultipleSelection NMS ON NMS.MultipleSelectionID=NSM.MultipleSelectionID      
    INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=NMS.SelectionID      
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID          
           
    union       
    select RejectedID      
     ,RejectedComment      
     ,RjM.MultipleSelectionID      
     ,MS.SelectionID      
     ,MS.ActionTakenDate      
     ,MS.UserID      
    from rejectedmaster RjM WITH(NOLOCK)      
    Inner join MultipleSelection MS WITH(NOLOCK)ON Ms.MultipleSelectionID=RjM.MultipleSelectionID      
    INNER JOIN Selection S WITH(NOLOCK)ON S.SelectionID=Ms.SelectionID      
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID      
           
    ) NegativeStage )MNotSelect      
    ON MNotSelect.SelectionID=s.SelectionID AND MNotSelect.RowNum=1      
   LEFT JOIN UserMaster NotSelectUser WITH(NOLOCK)      
    ON NotSelectUser.UserID=MNotSelect.UserID AND MNotSelect.RowNum=1      
      
   LEFT JOIN MultipleSelection MOR WITH(NOLOCK)      
    ON MOR.SelectionID=S.SelectionID AND MOR.ActionTaken=6      
   LEFT JOIN OfferReceivedTxn orTxn WITH(NOLOCK)      
    ON orTxn.MultipleSelectionID=MOR.MultipleSelectionID      
   LEFT JOIN OfferReceivedMaster ORM WITH(NOLOCK)      
    ON ORM.OfferReceivedID=orTxn.OfferReceivedID      
   LEFT JOIN UserMaster OfferUser WITH(NOLOCK)      
    ON OfferUser.UserID=MOR.UserID      
   LEFT JOIN OfferByCandidateTxn OBCTxn WITH(NOLOCK)      
    ON OBCTxn.OfferReceivedID=ORM.OfferReceivedID      
      
   LEFT JOIN MultipleSelection MOffer WITH(NOLOCK)      
    ON MOffer.SelectionID=S.SelectionID AND MOffer.ActionTaken=7      
   LEFT JOIN OfferAcceptedTXN OATxn WITH(NOLOCK)      
    ON OATxn.MultipleSelectionID=MOffer.MultipleSelectionID      
   LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK)      
    ON OAM.OfferAcceptedID=OATxn.OfferAcceptedID      
   LEFT JOIN UserMaster OfferAcceptUser WITH(NOLOCK)      
    ON OfferAcceptUser.UserID=MOffer.UserID      
   INNER JOIN SupportProviderCandidateConnection CCM WITH(NOLOCK)      
    ON CCM.CandidateID=S.CandidateID      
   WHERE CCM.SupportProviderID=@SupportProviderID      
    AND CCM.IsActive=1 -- default coonected with support provider      
   --AND MS.ActionTaken>=5      
     
   ORDER BY MS.ActionTakenDate DESC       
      
      
  DROP TABLE #BasicSearchRequirement;        
  DROP TABLE #TempRequirementIDs      
  DROP TABLE #AssociateClient;      
        
 --END    
      
      
 END TRY      
 BEGIN CATCH          
     EXEC uspErrorHandling;      
 END CATCH;      
SET NOCOUNT OFF;      
END

GO

