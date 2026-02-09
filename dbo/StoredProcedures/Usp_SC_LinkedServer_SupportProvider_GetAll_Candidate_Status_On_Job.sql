CREATE PROCEDURE[dbo].[Usp_SC_LinkedServer_SupportProvider_GetAll_Candidate_Status_On_Job]               
-- =============================================              
-- Author  : Haresh Kyada            
-- Create date : 27 MAY 2025             
-- Description : Get All Candidate Hiring status for Support Provider              
-- EXEC Usp_SC_LinkedServer_SupportProvider_GetAll_Candidate_Status_On_Job 32,2454         
--Update History            
-------------------------------------------------------------------------------            
--Sr.No      Updated date    Updated By   Description             
-- 1.        17 Jun 2025     Ravisha  Add Linkserver companyid         
-- =============================================         
@SupportProviderID INT=0              
,@RequirementID INT=0          
,@TalentChannelID INT=0          
,@CompanyID INT = 0         
AS              
BEGIN              
SET NOCOUNT ON;              
 BEGIN TRY              
                
  --SET @RequirementID=172              
  --SET @CompanyID=1              
                
  SELECT  S.CandidateID              
    ,MS.MultipleSelectionID              
    ,S.SelectionID              
    --,S.ActionID              
    ,Ms.UserID              
    ,S.RequirementID              
    ,ActionTakenDate=CONVERT(varchar(12),MS.ActionTakenDate,107)               
    ,CandidateName=CASE WHEN Connected.IsActive=0 THEN              
      ISNULL(CM.FirstName,'')+' '+ISNULL(CM.LastName,'') +'(Disconnected)'              
     ELSE              
      ISNULL(CM.FirstName,'')+' '+ISNULL(CM.LastName,'')               
     END              
    ,JTM.JobTitleText                  
    ,S.CompanyID                  
    ,AppliedBy=CASE WHEN OnlineApplied.AppliedByCandidate IS NOT NULL THEN 1               
     --WHEN Assement.CompanyID=@CompanyID THEN 2              
     WHEN Assement.CompanyID = @CompanyID THEN 3              
   --  WHEN AssessmentUser.CompanyID<>@CompanyID THEN 3              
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
   ,InterviewDate=CONVERT(VARCHAR(12),ISNULL(InterviewDetails.InterviewDateTime,IM.InterviewDateTime),107)              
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
   ,Connected.IsActive           
   ,CM.LinkID          
   ,TalentChannelID = LnkServer.TalentChannelID          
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
              
   LEFT JOIN MultipleSelection Assement WITH(NOLOCK)              
    ON Assement.SelectionID=S.SelectionID AND Assement.ActionTaken=1              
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
     SubmisionDate=CONVERT(VARCHAR(12),MSub.ActionTakenDate,107)              
     ,SC.SubmissionComment              
     ,SubmissionBy=SubUser.DisplayUserName              
     ,sTxn.SubmissionID              
     ,S.SelectionID              
     ,Submit.SubmissionStatus              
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
,TimeZoneId=ISNULL(TimeZoneId,15)              
     ,Notes              
     ,InterviewDetailID              
    FROM InterviewDetail WITH(NOLOCK)              
    )InterviewDetails ON  InterviewDetails.RowNum=1 AND InterviewDetails.InterviewID=IM.InterviewID               
   LEFT JOIN InterviewResultMaster IRM WITH(NOLOCK)              
    ON IRM.InterviewResultID=InterviewDetails.InterviewResultID              
   LEFT JOIN UserMaster InvUser WITH(NOLOCK)              
    ON InvUser.UserID=MInv.UserID              
   LEFT JOIN TimeZone TZ WITH(NOLOCK)              
    ON TZ.Id=InterviewDetails.TimeZoneId              
                 
   LEFT JOIN MultipleSelection WMS WITH(NOLOCK) ON WMS.SelectionID=S.SelectionID AND WMS.ActionTaken=10 -- withdrwan              
   LEFT JOIN  withdrawmaster WM WITH(NOLOCK)              
    ON WM.MultipleSelectionID=WMS.MultipleSelectionID              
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
   LEFT JOIN (              
    SELECT CCM.CandidateID,CCM.IsActive FROM SupportProviderCandidateConnection CCM WITH(NOLOCK)              
    WHERE CCM.SupportProviderID=@SupportProviderID            
   )Connected ON Connected.CandidateID=S.CandidateID          
   LEFT JOIN (SELECT TOP 1 CompanyID,TalentChannelID         
   FROM LinkedServerMaster LNK WITH(NOLOCK)         
   WHERE CompanyID=@CompanyID) LnkServer         
   ON LnkServer.CompanyID=RM.CompanyID          
   WHERE  S.RequirementID=@RequirementID              
    AND MS.MultipleSelectionID IS NOT NULL  AND CM.LinkID IS NOT NULL    
 AND S.SelectionDate>='2024-10-01 00:00:00.000'  
 AND RM.CompanyID = @CompanyID        
   ORDER BY MS.ActionTakenDate DESC         
 END TRY              
 BEGIN CATCH                  
     EXEC uspErrorHandling;              
 END CATCH;              
SET NOCOUNT OFF;              
END

GO

