
   
CREATE PROCEDURE [dbo].[Beta_usp_GetAll_Requirement_StatusLog]  
-- =============================================  
 -- Author :Shailesh Desai  
 -- Create date : 18/Aug/2020  
 -- Description : Get All Requirement Status Log By reqID  
 --EXEC Beta_usp_GetAll_Requirement_StatusLog 1,47325  
  
 /*   
 ---------------------------------------------------------  
 Changed History  
 SrNo  Updated date  Updated By    DESC  
 1   02-07-2021   Shailesh Desai   Change in Comment to display the status comment requested by chirayu  
 2   09-20-2021   Shailesh Desai & Sandip Updates to display Requriement Status Comments as well stages comment requested by chirayu 
 3	 24/04/2025	  Srishti Gaur		Changed SiteURL to TalentArbor.SiteUrl
 */  
-- =============================================  
--DECLARE  
@CompanyID TINYINT = 1  
,@RequirementID INT = 0  
  
AS  
BEGIN  
 BEGIN TRY  
  
  --SELECT  ISNULL(Comment,'--') AS Comment  
  -- ,RequirementID  
  -- ,um.DisplayUserName  
  -- ,sm.StatusName  
  -- ,CreatedDate=CONVERT(VARCHAR(15),RS.CreatedDate,101)  
  --FROM [dbo].RequirementStatusCommentTxn RS WITH(NOLOCK)  
  -- inner join StatusMaster sm with(nolock)  
  --  on sm.StatusID=rs.StatusID  
     
  -- INNER JOIN UserMaster UM WITH(NOLOCK)  
  --  ON UM.UserID= RS.CreatedBy  
  -- WHERE RS.CompanyID=@CompanyID  
  -- AND RequirementID=@RequirementID  
  -- ORDER BY RS.CreatedDate DESC;  
    
  DECLARE @SiteUrl VARCHAR(250)  
  SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='TalentArbor.SiteUrl' --and CompanyID=@CompanyID  
  
  ;WITH tmp AS(SELECT   
   RSCT.RequirementID  
   ,RSCT.StatusID  
   ,SM.StatusName  
   ,rsct.CreatedDate  
   ,Comment = RSCT.Comment --(CASE WHEN RSCT.StatusID=1 AND( RSCT.Comment='' OR RSCT.Comment IS NULL ) THEN 'New Requirement Entered' ELSE RSCT.Comment END )   
   ,UM.DisplayUserName  
   ,StagesActionText=''  
   ,ROW_NUMBER()OVER(partition by RSCT.RequirementStatusCommentTxnID  ORDER BY  rsct.createddate ASC) AS rnum  
   FROM RequirementStatusCommentTxn  RSCT WITH(NOLOCK)  
   inner join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=RSCT.RequirementID  
   INNER JOIN StatusMaster SM WITH(NOLOCK)  
    ON SM.StatusID=RSCT.StatusID  
   LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=(CASE WHEN isnull(RSCT.CreatedBy,ISNULL(RM.CreatedBy,55))=0 THEN 55 ELSE  isnull(RSCT.CreatedBy,ISNULL(RM.CreatedBy,55)) END)  
   WHERE RSCT.RequirementID=@RequirementID AND RSCT.CompanyID=@CompanyID  
   GROUP BY RSCT.RequirementID,RSCT.StatusID,SM.StatusName,rsct.Createddate,RSCT.Comment,RSCT.CreatedBy,UM.DisplayUserName,RSCT.RequirementStatusCommentTxnID  
  ),  
  
   
  commentslist AS (SELECT * from Tmp  
 UNION    
  
 Select RM.RequirementID  
   ,STM.StatusID  
   ,STM.StatusName  
   ,(CASE WHEN ActionTaken IS NOT NULL THEN FORMAT(ActionTakenDate,'MM/dd/yyyy hh:mm tt') ELSE RM.CreatedDate END) as CreatedDate  
   ,(CASE WHEN Ms.ActionTaken IS NOT NULL THEN  
         Case WHEN Ms.ActionTaken=3 AND SubmissionStatus =2 THEN Ms.SubmissionComment       
        WHEN Ms.ActionTaken=3 AND SubmissionStatus=1 AND IsRTS=1 THEN   
         'Moved To Pending Action'  
        ELSE   
         CASE WHEN AM.ActionID=4 THEN Ms.ShortlistedStatusComment   
          WHEN AM.ActionID=5 THEN Ms.InterviewComment   
          WHEN AM.ActionID=6 THEN Ms.OfferReceivedComment  
          WHEN AM.ActionID=7 THEN Ms.Comment  
          WHEN AM.ActionID=8 THEN Ms.NotSubmittedComment  
          WHEN AM.ActionID=9 THEN Ms.RejectedComment  
          WHEN AM.ActionID=10 THEN Ms.WithdrawComment  
          ELSE''            
          END  
        END  
       END) As Comment,  
      UM.DisplayUserName,  
      StagesActionText=CASE WHEN ActionTaken IS NOT NULL THEN  
         Concat('<a target="_blank" href="',@SiteUrl+'TalentManagement/Candidate/Details/',CM.CandidateID,'">', CM.FirstName,'</a>',' moved to ',   
         Case WHEN ActionTaken=3 AND SubmissionStatus =2 
		 THEN 'Submitted' + ' by <span style="color:#ea3131"> '+ UM.DisplayUserName +' </span> on ' + FORMAT(ActionTakenDate,'MM/dd/yyyy hh:mm tt')         
        WHEN ActionTaken=3 AND SubmissionStatus=1 AND IsRTS=1 THEN   
         'Pending Action' + ' by <span style="color:#ea3131"> '+ UM.DisplayUserName +' </span> on ' + FORMAT(ActionTakenDate,'MM/dd/yyyy hh:mm tt')  
        WHEN Ms.ActionTaken=5 THEN  
         ' interview stage by <span style="color:#ea3131"> ' + UM.DisplayUserName + '</span> and the interview datetime is : '+ FORMAT(InterviewDateTime,'MM/dd/yyyy hh:mm tt')+' This action was taken on :' + FORMAT(ActionTakenDate,'MM/dd/yyyy hh:mm tt') 
  
        ELSE   
         AM.ActionName + ' by <span style="color:#ea3131"> '+UM.DisplayUserName+' </span> on '+  FORMAT(ActionTakenDate,'MM/dd/yyyy hh:mm tt')  
        END )  
       ELSE  
        ''  
       END   
       ,ROW_NUMBER()OVER(Partition by MS.multipleSelectionID ORDER BY rst.Createddate desc) AS rnum  
 FROM RequirementMaster RM WITH(NOLOCK)  
  INNER JOIN RequirementStatusCommentTxn RST WITH(NOLOCK) ON RM.RequirementID=RST.RequirementID  
  LEFT JOIN (  
   SELECT S.requirementID,S.candidateID,MS.multipleSelectionID ,  
     ints.InterviewDateTime,  
     Ms.ActionTakenDate as ActionTakenDate  ,  
     Ms.actionTaken,Submission.SubmissionStatus,Submission.IsRTS,ms.UserID,  
     Sc.SubmissionComment,  
     SM.ShortlistedStatusComment,  
     ID.InterviewComment,  
     ORM.OfferReceivedComment,  
     REM.RejectedComment  
     ,OAM.Comment  
     ,NotSubmittedComment  
     ,WithdrawComment  
    FROM Selection S WITH(NOLOCK)   
    INNER JOIN CandidateMaster CM WITH(NOLOCK)  
     ON CM.CandidateID=S.CandidateID  
    INNER JOIN MultipleSelection MS WITH(NOLOCK)  
     ON MS.SelectionID=S.SelectionID and ms.ActionTaken>=3  
    LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)   
     ON sTxn.MultipleSelectionID= MS.MultipleSelectionID   
    LEFT JOIN SubmissionMaster Submission WITH (NOLOCK)   
     ON Submission.SubmissionID= sTxn.SubmissionID  
    LEFT JOIN InterviewTXN intTxn WITH (NOLOCK)   
     ON MS.MultipleSelectionID= intTxn.MultipleSelectionID  
    LEFT JOIN InterviewMaster ints  WITH (NOLOCK)   
     ON ints.InterviewID= intTxn.InterviewID  
    LEFT JOIn SubmissionComment SC on Sc.SubmissionID=Submission.SubmissionID  
    LEFT JOIN ShortlistedMaster SM ON SM.MultipleSelectionID = MS.MultipleSelectionID  
    LEFT JOIN InterviewDetail ID ON ID.InterviewID=ints.InterviewID   
    LEFT JOIN OfferReceivedTXN rTxn WITH (NOLOCK)   
    ON rTxn.MultipleSelectionID= MS.MultipleSelectionID  
   LEFT JOIN OfferReceivedMaster ORM WITH (NOLOCK)   
    ON ORM.OfferReceivedID= rTxn.OfferReceivedID  
   LEFT JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)   
    ON oTxn .MultipleSelectionID= MS.MultipleSelectionID  
   LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK)   
    ON OAM.OfferAcceptedID= oTxn .OfferAcceptedID  
   LEFT JOIN RejectedMaster REM ON REM.MultipleSelectionID=MS.MultipleSelectionID  
   LEFT JOIN NotSubmittedMaster nTxn WITH (NOLOCK)   
    ON nTxn.MultipleSelectionID= MS.MultipleSelectionID  
   LEFT JOIN WithdrawMaster wTxn WITH (NOLOCK)   
    ON wTxn.MultipleSelectionID= MS.MultipleSelectionID     
    WHERE S.RequirementID=@RequirementID AND S.CompanyID=@CompanyID  
   )Ms ON MS.ActionTakenDate >= RST.CreatedDate and ms.requirementID = RM.RequirementID   
   --LEFT JOIN UserMaster RSUM WITH(NOLOCK)  
   --ON RSUM.UserID= MS.CreatedBy  
   LEFT JOIN CandidateMaster CM WITH(NOLOCK)  
   ON CM.CandidateID=MS.CandidateID    
  LEFT JOIN UserMaster UM WITH(NOLOCK)  
   ON UM.UserID=MS.UserID  
  LEFT JOIN ActionMaster AM WITH(NOLOCK)  
   ON AM.ActionID=MS.ActionTaken  
  LEFT JOIN StatusMaster STM WITH(NOLOCK) ON STM.StatusID=RST.StatusID  
  WHERE RM.RequirementID=@RequirementID AND RM.CompanyID=@CompanyID AND ms.requirementID IS NOT NULL  
  )  
  
  SELECT * from commentslist   
   WHERE Rnum = 1  
  order by CreatedDate DESC  
  
    
 END TRY         
  BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO

