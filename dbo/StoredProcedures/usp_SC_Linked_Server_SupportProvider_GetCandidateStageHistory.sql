    
CREATE PROCEDURE[dbo].[usp_SC_Linked_Server_SupportProvider_GetCandidateStageHistory]      
/*==========================================================================     
Author  : Haresh Kyada       
Created date: 16 June 2025  
Description : Candidate stages fro SUpport provider          
Parameters : EXEC [dbo].[usp_SC_Linked_Server_SupportProvider_GetCandidateStageHistory]       
    @LinkedCandidateID = '46E8EF09-845A-44B6-A0B2-B68C9E5668FC'    
===========================================================================*/    
@LinkedCandidateID NVARCHAR(MAX)= NULL       
AS      
BEGIN      
 BEGIN TRY      
  IF OBJECT_ID('tempdb..#tmpMultipleSelection') IS NOT NULL      
   BEGIN       
    DROP TABLE #tmpMultipleSelection      
   END       
  IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL      
   BEGIN       
    DROP TABLE #tmpResult      
   END       
        
  IF OBJECT_ID('tempdb..#dt') IS NOT NULL  
	DROP TABLE #dt;  
	SELECT CandidateID,LinkID INTO #dt FROM CandidateMaster WITH(NOLOCK) WHERE LinkID IS NOT NULL
  
  SELECT ms.MultipleSelectionID      
   ,ms.ActionTaken      
   ,s.RequirementID      
   ,s.CandidateID      
   ,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName      
   ,am.ActionName      
   ,ms.UserID      
   ,ms.ActionTakenDate      
   ,ms.SelectionID      
   INTO #tmpMultipleSelection      
   FROM MultipleSelection ms WITh(NOLOCK)      
   INNER JOIN Selection s WITh(NOLOCK)       
    ON s.SelectionID=ms.SelectionID      
   INNER JOIN CandidateMaster  CM       
    ON cm.CandidateID=s.CandidateID      
   INNER JOIN ActionMaster AM WITh(NOLOCK)       
    ON am.ActionID=ms.ActionTaken      
   inner join #dt d on d.LinkID=cm.linkID         
         
  SELECT * INTO #tmpResult FROM(      
   SELECT pm.Comments,      
    'Pending Action' as CurrentStatus      
    ,tt.MultipleSelectionID      
    ,NULL AS UserID       
   FROM ProspectiveMaster PM WITh(NOLOCK)      
   INNER JOIN ProspectiveTXN PT WITh(NOLOCK)      
    ON pt.ProspectiveID=pm.ProspectiveID      
   INNER JOIN #tmpMultipleSelection tt       
    ON tt.MultipleSelectionID=pt.MultipleSelectionID      
   AND tt.ActionTaken=2       
  UNION ALL      
   SELECT sc.SubmissionComment      
    ,CASE WHEN Sm.SubmissionID IS NULL THEN       
     CASE WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3 THEN 'Reject'      
     WHEN INS.ResumeStatus=1 THEN 'Accept'      
     WHEN INS.ResumeStatus=2 THEN 'On hold'      
     WHEN INS.ResumeStatus=4 THEN 'Pending Action'      
     WHEN INS.ResumeStatus=5 THEN 'Under Review'      
     WHEN INS.ResumeStatus=6 THEN 'Ready for Submission'      
     ELSE      
      'Pending Action'      
     END      
    ELSE      
    CASE WHEN SM.SubmissionStatus =2 THEN 'Submitted'            
     WHEN INS.ResumeStatus=6 THEN 'Ready for Submission'      
     WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3  THEN 'Reject'      
     WHEN INS.ResumeStatus=1 THEN 'Accept'      
     WHEN INS.ResumeStatus=2 THEN 'On hold'      
     WHEN INS.ResumeStatus=4 THEN 'Pending Action'      
     WHEN INS.ResumeStatus=5 THEN 'Under Review'           
     WHEN SM.SubmissionStatus=1 AND sm.IsRTS=1 THEN       
      'Pending Action'      
     ELSE            
      'Pending Action'       
     END      
    END AS  CurrentStatus      
    ,tt.MultipleSelectionID      
    ,NULL as UserID      
   FROM SubmissionMaster SM  WITh(NOLOCK)      
   LEFT JOIN SubmissionComment SC  WITh(NOLOCK)      
    ON sm.SubmissionID=sc.SubmissionID       
   INNER JOIN  SubmissionTXN ST  WITh(NOLOCK)      
    ON st.SubmissionID=sm.SubmissionID        
   INNER JOIN #tmpMultipleSelection tt       
    ON tt.MultipleSelectionID=st.MultipleSelectionID      
    INNER JOIN(      
   SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID       
    FROM IntensityDetailSelection WITH (NOLOCK)       
    GROUP BY SelectionID      
   ) as Reviews on Reviews.SelectionID=tt.SelectionID      
   LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)       
    ON ins.IntensityDetailID=Reviews.IntensityDetailID       
      
   WHERE tt.ActionTaken=3 AND INS.ResumeStatus<>4         
       
  UNION ALL      
   SELECT SM.ShortlistedStatusComment      
    ,CASE WHEN SM.ShortlistedStatus=0 THEN 'Pending'      
     WHEN ShortlistedStatus=1 THEN 'Rejected'      
     WHEN ShortlistedStatus=2 THEN 'Interview Received'      
     WHEN ShortlistedStatus=3 THEN 'Declined'      
    END  AS CurrentStatus,      
    tt.MultipleSelectionID      
    ,NULL AS UserID      
   FROM ShortlistedMaster SM WITh(NOLOCK)       
   INNER JOIN #tmpMultipleSelection tt       
    ON tt.MultipleSelectionID=SM.MultipleSelectionID      
   AND tt.ActionTaken=4      
      
  UNION ALL      
   SELECT ID.Notes      
   ,IRM.InterviewResultText      
   ,tt.MultipleSelectionID       
   ,ID.UserID      
   FROM InterviewDetail ID       
   INNER JOIN InterviewMaster IM WITh(NOLOCK)        
    ON IM.InterviewID=ID.InterviewID      
   INNER JOIN InterviewTXN iTxn WITh(NOLOCK)       
    ON iTxn.InterviewID=IM.InterviewID      
   INNER JOIN InterviewResultMaster IRM WITh(NOLOCK)       
    ON IRM.InterviewResultID=ID.InterviewResultID      
   INNER JOIN #tmpMultipleSelection tt       
    ON tt.MultipleSelectionID=iTxn.MultipleSelectionID      
   AND tt.ActionTaken=5      
  UNION ALL      
   SELECT ORM.OfferReceivedComment      
   ,'' AS  CurrentStatus      
   ,tt.MultipleSelectionID      
   ,NULL AS UserID       
   FROM OfferReceivedMaster ORM WITh(NOLOCK)       
   INNER JOIN OfferReceivedTXN oTxn WITh(NOLOCK)       
    ON oTxn.OfferReceivedID=ORM.OfferReceivedID      
   INNER JOIN #tmpMultipleSelection tt       
    ON tt.MultipleSelectionID=oTxn.MultipleSelectionID      
   AND tt.ActionTaken=6      
  UNION ALL      
   SELECT OAT.Comments      
   ,HSM.HiringStatusText      
   ,tt.MultipleSelectionID      
   ,OAT.CreatedBy       
   FROM OfferAcceptedCommentTxn OAT       
   INNER JOIN OfferAcceptedMaster OAM WITh(NOLOCK)       
    ON OAM.OfferAcceptedID=OAT.OfferAcceptedID      
   INNER JOIN OfferAcceptedTXN oTxn WITh(NOLOCK)       
    ON oTxn.OfferAcceptedID=OAM.OfferAcceptedID      
   INNER JOIN HiringStatusMaster HSM WITh(NOLOCK)       
    ON hsm.HiringStatusID=OAM.HiringStatusID      
   INNER JOIN #tmpMultipleSelection tt       
    ON tt.MultipleSelectionID=oTxn.MultipleSelectionID      
   AND tt.ActionTaken=7      
      
  UNION ALL      
   SELECT NSM.NotSubmittedComment      
   ,'' AS CurrentStatus      
   ,tt.MultipleSelectionID      
   ,NULL AS UserID       
   FROM NotSubmittedMaster NSM WITh(NOLOCK)       
   INNER JOIN #tmpMultipleSelection tt       
    ON tt.MultipleSelectionID=NSM.MultipleSelectionID      
   AND tt.ActionTaken=8      
  UNION ALL      
   SELECT RM.RejectedComment      
   ,am.ActionName      
   ,tt.MultipleSelectionID      
   ,NULL AS UserID       
   FROM RejectedMaster RM WITh(NOLOCK)       
   INNER JOIN ActionMaster AM WITh(NOLOCK)       
    ON am.ActionID=rm.RejectedFromAction      
   INNER JOIN #tmpMultipleSelection tt       
    ON tt.MultipleSelectionID=RM.MultipleSelectionID      
   AND tt.ActionTaken=9      
  UNION ALL      
   SELECT WM.WithdrawComment      
   ,'' AS  ActionName      
   ,tt.MultipleSelectionID      
   ,NULL AS UserID       
   FROM WithdrawMaster WM  WITh(NOLOCK)      
   INNER JOIN #tmpMultipleSelection tt       
    ON tt.MultipleSelectionID=WM.MultipleSelectionID      
   AND tt.ActionTaken=10      
        
  --TERMINATED       
  UNION ALL      
   SELECT EPSD.ProjectStatusComment      
   ,'Terminated' AS  CurrentStatus      
   ,tt.MultipleSelectionID      
   ,E.CreatedBy AS UserID            
   FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)      
    INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)      
     ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID      
    INNER JOIN #tmpMultipleSelection tt       
     ON tt.MultipleSelectionID=oTxn.MultipleSelectionID      
    INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)        
     ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID      
    INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)      
     ON HSM.HiringStatusID=OAM.HiringStatusID      
    LEFT JOIN Employment E WITH (NOLOCK)       
     ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID      
    INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)      
     ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID      
    LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK)       
     ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID            
   WHERE EPSD.EmploymentProjectStatusMasterID in (8)      
  )AS tmp      
      
      
  SELECT TR.Comments      
   ,CASE WHEN tr.CurrentStatus IS NULL OR tr.CurrentStatus = '' THEN MS.ActionName ELSE tr.CurrentStatus END CurrentStatus      
           ,UserID=CASE WHEN tr.UserID IS NULL THEN ms.UserID ELSE tr.UserID END      
   ,um.DisplayUserName      
   ,MS.ActionName      
   ,ms.ActionTaken      
   ,ms.ActionTakenDate      
   ,ms.RequirementID      
   ,ms.CandidateID      
   ,ms.CandidateName
   ,Dt.LinkID
   FROM #tmpResult TR    
   
   INNER JOIN #tmpMultipleSelection MS       
    ON MS.MultipleSelectionID=TR.MultipleSelectionID    
INNER JOIN #dt dt ON dt.CandidateID=ms.CandidateID  
   LEFT JOIN UserMaster um  WITh(NOLOCK)      
    ON um.UserID=ISNULL(tr.UserID,ms.UserID)      
   ORDER BY MS.ActionTaken,ActionTakenDate desc      
       
   DROP TABLE #tmpResult      
   DROP TABLE #tmpMultipleSelection      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

