  

CREATE PROCEDURE [Usp_SC_GetAll_Candidate_Hiring_Status] 
  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 24 AUG 2022  
-- Description : Get All Candidate Hiring status  
-- EXEC Usp_SC_GetAll_Candidate_Hiring_Status 1,10000,110,0,13,NULL  
-- =============================================  
@PageNo INT= 1  
,@PageSize INT= 10  
,@ClientID INT=0  
,@RequirementID INT = 0  
,@FilterByID INT=1  
,@CandidateORJobTitle VARCHAR(200) = NULL  
,@CompanyID INT=0
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
  DECLARE  @FirstRecord int   
  SET @FirstRecord = (@PageNo - 1) * @PageSize;  
    
  IF(@CandidateORJobTitle='')  
   BEGIN  
    SET @CandidateORJobTitle=NULL  
   END  
    
  DECLARE @SPClientID INT=0  
  SELECT @SPClientID=@ClientID--ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID  
  
  ;WITH tmp as ( SELECT   
   RM.ClientID  
   ,S.SelectionID  
   ,S.CandidateID  
   ,RM.RequirementID  
   ,CandidateName=isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '')   
   ,JType.JobTypeText  
   ,RM.RequirementCode  
   ,JTM.JobTitleText  
   ,TalentChannelID= CASE 
		WHEN RM.CompanyID = 1 THEN 3 
		WHEN RM.CompanyID = 14 THEN 2 
		ELSE 3  -- Keeps existing value if no match
	END  
   ,AssessmentDate=CONVERT(VARCHAR(12),MS.ActionTakenDate,101)  
   ,AssessmentBy=AssessmentUser.DisplayUserName  
   ,MS.MultipleSelectionID  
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
   ,InterviewDetails.TimeZoneId  
   ,InterviewDetails.Notes  
   ,InterviewDetails.InterviewDetailID  
   ,IRM.InterviewResultText  
   ,TimeZoneName=Tz.StandardName  
   ,InterviewDetails.InterviewResultID  
   ,IM.InterviewID  
  
   ,NotSelectedDate=CONVERT(VARCHAR(12),MNotSelect.ActionTakenDate,101)  
   ,MNotSelect.NotSubmittedComment  
   ,NotSelectedBy=NotSelectUser.DisplayUserName  
   ,MNotSelect.NotSubmittedID  
  
  
   ,OfferReceivedDate=CONVERT(VARCHAR(12),MOR.ActionTakenDate,101)  
   ,ORM.OfferReceivedComment  
   ,ORM.IsOfferReceived  
   ,OfferBy=OfferUser.DisplayUserName  
   ,ORM.OfferReceivedID  
  
    ,OfferDecisionID=CASE WHEN OBCTxn.OfferDecisionID IS NULL AND ORM.OfferReceivedID>0 THEN   
     CASE WHEN ORM.IsOfferReceived=1 THEN  
      2 -- accepted  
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
   FROM Selection S WITH(NOLOCK)  
   INNER JOIN CandidateMaster CM WITH(NOLOCK)  
    ON CM.CandidateID=S.CandidateID  
   INNER JOIN RequirementMaster RM WITH(NOLOCK)  
    ON RM.RequirementID=S.RequirementID  
   INNER JOIN JobTypeMaster JType WITH(NOLOCK)  
     ON JType.JobTypeID=RM.JobTypeID  
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)  
    ON JTM.JobTitleID=RM.JobTitleID  
  
   LEFT JOIN MultipleSelection MS WITH(NOLOCK)   
    ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=2 --apllied to  
   LEFT JOIN UserMaster AssessmentUser WITH(NOLOCK)  
    ON AssessmentUser.UserID=MS.UserID  
  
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
    WHERE Submit.SubmissionStatus=2 AND RM.ClientID=@SPClientID  AND RM.CompanyID=@CompanyID 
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
    INNER JOIN Selection S ON S.SelectionID=NMS.SelectionID  
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID  
     AND RM.ClientID=@ClientID  
    union select   
     WithdrawID  
     ,WithdrawComment  
     ,WM.MultipleSelectionID  
     ,WMS.SelectionID  
     ,WMS.ActionTakenDate  
     ,WMS.UserID  
     from withdrawmaster WM WITH(NOLOCK)  
    Inner join MultipleSelection WMS ON WMS.MultipleSelectionID=WM.MultipleSelectionID  
    INNER JOIN Selection S ON S.SelectionID=WMS.SelectionID  
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID  
     AND RM.ClientID=@ClientID  
    union   
    select RejectedID  
     ,RejectedComment  
     ,RjM.MultipleSelectionID  
     ,MS.SelectionID  
     ,MS.ActionTakenDate  
     ,MS.UserID  
    from rejectedmaster RjM WITH(NOLOCK)  
    Inner join MultipleSelection MS ON Ms.MultipleSelectionID=RjM.MultipleSelectionID  
    INNER JOIN Selection S ON S.SelectionID=Ms.SelectionID  
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID  
     AND RM.ClientID=@ClientID  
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
     
   WHERE RM.ClientID=@SPClientID  AND RM.CompanyID=@CompanyID
    AND (  
     (@RequirementID=0 AND 1=1)   
      OR (@RequirementID>0 AND  RM.RequirementID=@RequirementID)  
    )  
    AND (  
      (@CandidateORJobTitle IS NULL AND 1=1 )  
      OR(@CandidateORJobTitle IS NOT NULL AND isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') like '%'+@CandidateORJobTitle+'%' )  
    
    OR (  
      (@CandidateORJobTitle IS NULL AND 1=1 )  
      OR(@CandidateORJobTitle IS NOT NULL AND JTM.JobTitleText like '%'+@CandidateORJobTitle+'%' )  
     )  
    )  
  UNION ALL  
   SELECT   
   RM.ClientID  
   ,SelectionID=0  
   ,RMatch.CandidateID  
   ,RMatch.RequirementID  
   ,CandidateName=isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '')   
   ,JType.JobTypeText  
   ,RM.RequirementCode  
   ,JTM.JobTitleText  
   ,TalentChannelID= CASE 
		WHEN RM.CompanyID = 1 THEN 3 
		WHEN RM.CompanyID = 14 THEN 2 
		ELSE 3  -- Keeps existing value if no match
	END   
   ,AssessmentDate=CONVERT(VARCHAR(12),RMatch.CreatedDate,101)  
   ,AssessmentBy='Matched By AI'  
   ,MultipleSelectionID=0  
   ,SubmisionDate =NULL  
   ,SubmissionComment=NULL  
   ,SubmissionBy=NULL  
   ,SubmissionID=0  
   ,ShortlistDate=NULL  
   ,ShortlistedStatusComment=NULL  
   ,ShortlistedBy=NULL  
   ,ShortlistedID=0   
   ,InterviewBy=NULL  
   ,InterviewDate=NULL  
   ,InterviewEndTime=NULL  
   ,InterviewStartTime=NULL  
   ,InterviewAppeal=NULL  
   ,InterviewType=NULL     
   ,TimeZoneId=NULL  
   ,Notes=NULL  
   ,InterviewDetailID=0  
   ,InterviewResultText=NULL  
   ,TimeZoneName=NULL  
   ,InterviewResultID=0  
   ,InterviewID=0  
   ,NotSelectedDate=NULL  
   ,NotSubmittedComment=NULL  
   ,NotSelectedBy=NULL    
   ,NotSubmittedID=0  
   ,OfferReceivedDate=NULL  
   ,OfferReceivedComment=NULL  
   ,IsOfferReceived=NULL  
   ,OfferBy=NULL  
   ,OfferReceivedID=0  
   ,OfferDecisionID=0  
   ,HiringStatusID=0  
   ,OfferAcceptedID=0  
   ,OfferDate=NULL  
   ,OfferAcceptedBy=NULL  
   ,OfferAcceptedComment=NULL   
   ,OrderBy=1  
   FROM ResumeMatch RMatch WITH(NOLOCK)  
   INNER JOIN CandidateMaster CM WITH(NOLOCK)  
    ON CM.CandidateID=RMatch.CandidateID  
   INNER JOIN RequirementMaster RM WITH(NOLOCK)  
    ON RM.RequirementID=RMatch.RequirementID  
   INNER JOIN JobTypeMaster JType WITH(NOLOCK)  
    ON JType.JobTypeID=RM.JobTypeID  
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)  
    ON JTM.JobTitleID=RM.JobTitleID  
   WHERE RM.ClientID=@SPClientID  AND  RM.CompanyID=@CompanyID
   AND RMatch.CandidateID NOT IN(SELECT CandidateID   
    FROM Selection S WITH(NOLOCK)  
    INNER JOIN RequirementMaster RM WITH(NOLOCK)  
     ON RM.RequirementID=s.RequirementID  
   WHERE RM.ClientID=@SPClientID AND RM.CompanyID=@CompanyID)  
   AND (  
    (@RequirementID=0 AND 1=1)   
     OR (@RequirementID>0 AND  RMatch.RequirementID=@RequirementID)  
    )  
   AND (  
     (@CandidateORJobTitle IS NULL AND 1=1 )  
     OR(@CandidateORJobTitle IS NOT NULL AND isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') like '%'+@CandidateORJobTitle+'%' )  
    
   OR (  
     (@CandidateORJobTitle IS NULL AND 1=1 )  
     OR(@CandidateORJobTitle IS NOT NULL AND JTM.JobTitleText like '%'+@CandidateORJobTitle+'%' )  
    )  
   )  
  )  
  
  SELECT   
  ROW_NUMBER() OVER  
          (  
                ORDER BY [RequirementID] ASC  
          ) RowNumber,  
  *,COUNT(0) OVER() AS TotalCount  
  FROM tmp  
  WHERE   
   (  
    (@FilterByID=1 AND 1=1)--All Status  
    OR (@FilterByID=2 AND SubmissionID IS NULL AND Orderby=2) --Applied To  
    OR (@FilterByID=3 AND SubmissionID=0 AND Orderby=1) --Potential Match(AI)  
    OR (@FilterByID=4 AND SubmissionID IS NOT NULL ) --Review Stage Submitted  
    OR (@FilterByID=5 AND ShortlistedID IS NOT NULL ) --Review Stage Shortlisted  
    OR (@FilterByID=6 AND (SubmissionID IS NOT NULL OR ShortlistedID IS NOT NULL) AND NotSubmittedID IS NOT NULL ) --Review Stage – Not Hired  
    OR (@FilterByID=7 AND InterviewID IS NOT NULL AND InterviewResultID=1) --Interview Stage – In Progress  
    OR (@FilterByID=8 AND InterviewID IS NOT NULL AND InterviewResultID=3) --Interview Stage – Completed  
    OR (@FilterByID=9 AND InterviewID IS NOT NULL AND InterviewResultID NOT IN(1,3)) --Interview Stage – Not-Hired  
    OR (@FilterByID=10 AND OfferReceivedID IS NOT NULL  AND OfferDecisionID=0  AND NotSubmittedID IS NULL) --Decision Stage – Offer Extend  
    OR (@FilterByID=11 AND OfferReceivedID IS NOT NULL  AND OfferDecisionID=1 AND NotSubmittedID IS NULL) --Decision Stage – Offer Sent  
    OR (@FilterByID=12 AND OfferAcceptedID IS NOT NULL  AND HiringStatusID=1 AND NotSubmittedID IS NULL AND OfferDecisionID<>3) --Decision Stage – Offer Accepted  
    OR (@FilterByID=13 AND OfferReceivedID IS NOT NULL  AND OfferDecisionID=3 ) --Decision Stage – Offer Declined  
    OR (@FilterByID=14 AND OfferAcceptedID IS NOT NULL  AND NotSubmittedID>0) --Decision Stage – Candidate Withdrawn     
   )  
  ORDER BY OrderBy ASC  
  Offset @FirstRecord ROWS  
  FETCH NEXT @PageSize ROWS ONLY  
  OPTION(RECOMPILE);        
   
 END TRY  
 BEGIN CATCH      
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

