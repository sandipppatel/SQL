         
CREATE PROCEDURE[dbo].[Usp_SC_LinkedServer_SupportProvider_Candidate_Status]            
-- =============================================           
-- Author  : Shilpa Kulkarni          
-- Create date : 06 JUN 2025         
-- Description : Get Candidate Hiring status for Support Provider Linked Procedure for HW DB           
-- EXEC [Usp_SC_LinkedServer_SupportProvider_Candidate_StatusHW]  '1CD6D2F2-2A7B-40F9-8398-D361773B5B25',1,100           
-- =============================================           
         
@LinkID UNIQUEIDENTIFIER,         
@PageNo Int=1,           
@PageSize Int=10        
AS           
BEGIN           
SET NOCOUNT ON;           
 BEGIN TRY           
             
--  --set @SupportProviderID=1           
           
  DECLARE @FirstRec INT           
      ,@SCNT INT = 1           
             
  SELECT @FirstRec = (@PageNo - 1) * @PageSize;           
           
--  CREATE TABLE #AssociateClient (ClientID INT);           
           
--  DECLARE @IsVMP BIT           
--  SELECT @IsVMP=ISNULL(IsVMP,0) FROM SupportProviderMaster WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID           
           
--  IF(@IsVMP=1)           
--   BEGIN           
--    INSERT INTO #AssociateClient(ClientID)           
--    SELECT CRT.ClientID           
--    FROM ClientReferralTxn CRT WITH (NOLOCK)            
--    INNER JOIN ClientMaster C WITH (NOLOCK)           
--     ON C.ClientID = CRT.ClientID             
--    INNER JOIN SupportProviderMaster CM WITH (NOLOCK)            
--     ON CM.SupportProviderID = CRT.ReferredByCompanyID           
--    INNER JOIN ClientReferralStatusTxn CRST WITH (NOLOCK)            
--     ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId                   
--    WHERE CM.SupportProviderID = @SupportProviderID           
--     AND CM.IsActive=1 --client Status Active           
--     AND CRT.IsActive=1 -- associate employer status active           
--     AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved            
--   END           
--  ELSE           
--   BEGIN           
--    INSERT INTO #AssociateClient(ClientID)           
--    SELECT ClientID FROM ClientMaster CM WITH(NOLOCK)  WHERE CM.IsActive=1           
--   END           
      
-----select * from CandidateAppliedBySupportProviderTxn where candidateId =2789157      
           
           
  SELECT  S.CandidateID           
    ,MS.MultipleSelectionID           
    --,S.ActionID           
    ,Ms.UserID           
    ,S.RequirementID           
    ,ActionTakenDate=CONVERT(varchar(12),MS.ActionTakenDate,107)            
    ,CandidateName=ISNULL(CM.FirstName,'')+' '+ISNULL(CM.LastName,'')           
    ,JTM.JobTitleText               
 --   ,casp.SupportProviderID               
    ,AppliedBy=  CASE WHEN OnlineApplied.AppliedByCandidate IS NOT NULL THEN 1            
    -- WHEN casp.SupportProviderID=@SupportProviderID THEN 2           
   --  WHEN casp.SupportProviderID=1 THEN 3           
   ----  WHEN AssessmentUser.SupportProviderID<>@SupportProviderID THEN 3           
   else 3  
   END           
   ,AssessmentDate=CONVERT(VARCHAR(12),ISNULL(Assement.ActionTakenDate,MS.ActionTakenDate),107)           
   ,Submit.SubmisionDate           
   ,Submit.SubmissionComment           
   ,Submit.SubmissionBy           
   ,Submit.SubmissionID           
           
   ,ShortlistDate =CONVERT(VARCHAR(12),MShort.ActionTakenDate,107)           
   ,ShortM.ShortlistedStatusComment            
   ,ShortlistedBy=ShortUser.DisplayUserName           
   ,ShortM.ShortlistedID           
           
   ,InterviewBy=invUser.DisplayUserName           
   ,InterviewDate=CONVERT(VARCHAR(12),ISNULL(InterviewDetails.InterviewDateTime,MInv.ActionTakenDate),107)           
   ,InterviewDetails.InterviewEndTime           
   ,InterviewDetails.InterviewStartTime           
   ,InterviewDetails.InterviewAppeal           
   ,InterviewDetails.InterviewType                 
   ,InterviewDetails.TimeZoneId           
   ,InterviewDetails.Notes           
   ,InterviewDetails.InterviewDetailID           
   ,IRM.InterviewResultText           
   ,TimeZoneName=Tz.StandardName           
   ,IM.InterviewResultID           
   ,IM.InterviewID           
              
   ,NotSelectedDate=CONVERT(VARCHAR(12),MNotSelect.ActionTakenDate,107)           
   ,MNotSelect.NotSubmittedComment           
   ,NotSelectedBy=NotSelectUser.DisplayUserName           
   ,MNotSelect.NotSubmittedID           
           
 ,OfferReceivedDate=CONVERT(VARCHAR(12),MOR.ActionTakenDate,107)           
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
   ,OfferDate=CONVERT(VARCHAR(12),MOffer.ActionTakenDate,107)           
   ,OfferAcceptedBy=OfferAcceptUser.DisplayUserName           
   ,OfferAcceptedComment=OAM.Comment            
   ,OrderBy=2           
   ,WithdrawID           
   ,WithdrawComment           
   ,WithdrawDate=CONVERT(VARCHAR(12),WMS.ActionTakenDate,107)           
   ,TotalCount=Count(0)Over()           
      
 FROM Selection S WITH(NOLOCK)               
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
   LEFT JOIN MultipleSelection WMS ON WMS.SelectionID=S.SelectionID AND WMS.ActionTaken=10 -- withdrwan           
   LEFT JOIN  withdrawmaster WM WITH(NOLOCK)           
    ON WM.MultipleSelectionID=WMS.MultipleSelectionID           
              
   LEFT JOIN MultipleSelection Assement WITH(NOLOCK)           
    ON Assement.SelectionID=S.SelectionID AND Assement.ActionTaken=2           
         
      
 --   LEFT JOIN CandidateAppliedBySupportProviderTxn casp          
 --ON Assement.SelectionID = casp.SelectionID         
 --    AND casp.SupportProviderID = @SupportProviderID         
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
  --AND s1.CandidateID = CM.CandidateID      
    ) AS OnlineApplied            
     ON OnlineApplied.CandidateID = CM.CandidateID            
      AND OnlineApplied.SelectionID = S.SelectionID           
              
   LEFT JOIN ( SELECT            
     SubmisionDate=CONVERT(VARCHAR(12),MSub.ActionTakenDate,107)           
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
   --WHERE s.CandidateID = 2789157      
   LEFT JOIN (SELECT            
    ROW_NUMBER()OVER (PARTITION BY InterviewID ORDER BY InterviewDetailID DESC)RowNum           
     ,InterviewID           
     ,InterviewDateTime           
     ,InterviewResultID           
     ,InterviewAppeal           
     ,InterviewType           
     ,InterviewStartTime            
     ,InterviewEndTime           
     ,TimeZoneId=ISNULL(TimeZoneId,15)           
     ,Notes           
     ,InterviewDetailID           
    FROM InterviewDetail           
    )InterviewDetails ON  InterviewDetails.RowNum=1 AND InterviewDetails.InterviewID=IM.InterviewID            
   LEFT JOIN InterviewResultMaster IRM WITH(NOLOCK)           
    ON IRM.InterviewResultID=InterviewDetails.InterviewResultID           
   LEFT JOIN UserMaster InvUser WITH(NOLOCK)           
    ON InvUser.UserID=MInv.UserID           
   LEFT JOIN TimeZone TZ WITH(NOLOCK)           
    ON TZ.Id=InterviewDetails.TimeZoneId           
              
              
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
    INNER JOIN MultipleSelection NMS WITH(NOLOCK) ON NMS.MultipleSelectionID=NSM.MultipleSelectionID           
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
    Inner join MultipleSelection MS WITH(NOLOCK) ON Ms.MultipleSelectionID=RjM.MultipleSelectionID           
    INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=Ms.SelectionID           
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
   --INNER JOIN SupportProviderCandidateConnection CCM WITH(NOLOCK)           
   -- ON CCM.CandidateID=S.CandidateID AND CCM.SupportProviderID=@SupportProviderID           
   --INNER JOIN #AssociateClient client            
   -- ON client.ClientID=RM.ClientID           
--   WHERE CCM.SupportProviderID=@SupportProviderID           
 WHERE CM.LinkID = @LinkID    AND MS.MultipleSelectionID IS NOT NULL           
   ORDER BY MS.ActionTakenDate DESC               
  OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY           
           
  --drop table            
 -- DROP TABLE #AssociateClient           
           
 END TRY           
 BEGIN CATCH               
     EXEC uspErrorHandling;           
 END CATCH;           
SET NOCOUNT OFF;           
END

GO

