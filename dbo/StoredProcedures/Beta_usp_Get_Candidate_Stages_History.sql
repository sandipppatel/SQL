CREATE PROCEDURE [dbo].[Beta_usp_Get_Candidate_Stages_History]                      
/*                      
Author  : Haresh                       
Created date: 04-10-2018                      
Description : Candidate stages communication                          
Parameters : EXEC [dbo].[Beta_usp_Get_Candidate_Stages_History]                       
    @CompanyID =1,                       
    @CandidateID  = 1242562                      
*/                      
/*                            
Change History ------------------------------------------------------------------------------                            
SrNo.    Changed by        Changed Date          Desc.                            
1       Srishti Gaur        1-July-2024          Add a column IsMergeCandidate to check if duplicates are available - 10404                            
2       Brijesh Dixit       17-Jan-2025          CAB 11220                    
3       Brijesh Dixit       3-Jan-2025           CAB 11220 - enhancement                 
4       Vishakha Thorave    7-July-2025          Added the Column's to add the toolip for talentshowcase            
5       Jaimin Patel        29-july-2025         Cab 11005 Off Board Request History added in history tab            
6       Sandip Patel        12-Nov-2025          Change Logic for joining the tables for Offeraccept stages. 
                                                    make Left join between OfferAcceptedMaster and OfferAcceptedCommentTxn tables.

Declare                   
*/                     
@CompanyID TINYINT = 0                     
,@CandidateID INT = 0            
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
                        
 DECLARE @TalentshowCaseReason VARCHAR(MAX),                 
        @ResonTypeID INT,                 
        @UserNameofRecruiter VARCHAR(100);                
                
   SELECT TOP 1                 
   @UserNameofRecruiter = u.DisplayUserName,                  
   @TalentshowCaseReason = (                  
    SELECT STRING_AGG(rm.Reason, ', ')                    
    FROM STRING_SPLIT(Tsc.TalentShowCaseReasonIDS, ',') AS split                    
    INNER JOIN TalentShowCaseReasonMaster rm                     
    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID                    
   ),                  
   @ResonTypeID = (                  
    SELECT TOP 1 rt.ReasonTypeID                     
    FROM STRING_SPLIT(Tsc.TalentShowCaseReasonIDS, ',') AS split                    
    INNER JOIN TalentShowCaseReasonMaster rm                     
    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID                    
    INNER JOIN ReasonTypeMaster rt                    
    ON rm.ReasonTypeID = rt.ReasonTypeID                    
   )                  
  FROM                     
   CandidateTalentShowCaseHistory Tsc                     
  INNER JOIN                     
   UserMaster U ON U.Userid = Tsc.CreatedBy                    
  WHERE                     
   Tsc.CandidateID = @CandidateID                   
  ORDER BY                 
   Tsc.CreatedDate DESC;                 
                      
  Select CM.CandidateID                      
  ,CM.FirstName                      
  ,cm.LastName                      
  ,cm.Email                      
  ,cm.Mobile                      
  ,cm.Home                      
  ,cm.Work                      
  ,cm.WorkExt                      
  ,cm.CityName                      
  ,cm.StateName                      
  ,cm.StateShortName                      
  ,cm.MainAddress                      
  ,cm.ZIPCode                       
  ,cm.Relocation                      
  ,cm.TotalYears                      
  ,cm.MinSalary                      
  ,cm.MaxSalary                      
  ,cm.PayRateTypeText                      
  ,cm.VisaName                
  ,cm.CreatedDate                      
  ,cm.PortalNameText                        
  ,Flags.Hotlisted                      
  ,DNC,UnSubscribed          
  ,UnSubscribedSMS                      
  ,IsHired=CASE WHEN hired.CandidateID>0 THEN 1 ELSE 0 END                      
  ,cm.ProfileUpdated                      
  ,CandidateFlagStatus=CF.candidateID                      
  ,CM.VerifiedByEmail                  
  ,@TalentshowCaseReason TalentshowCaseReason                 
  ,@ResonTypeID ReasonTypeID                
  ,@UserNameofRecruiter UserNameofRecruiter    
  ,CASE     
        WHEN EXISTS (SELECT 1 FROM Candidateflag f WHERE f.flagid = 27 AND f.CandidateID = CM.CandidateID)     
        THEN 1    
        ELSE 0    
    END AS IsTalentShowcase    
  ,IsMergeCandidate =                       
  (CASE WHEN EXISTS (SELECT 1 FROM CandidateMergeTxn CMT WITH(NOLOCK) WHERE CM.CandidateID =  CMT.CandidateID or CM.CandidateID = CMT.MergedCandidateID)                      
   THEN 0 ELSE                       
   CASE WHEN EXISTS (Select 1 from [CandidateDuplicateProfile] CDP WITH(NOLOCK) WHERE CDP.CandidateID =  CM.CandidateID                      
   ) THEN 1 ELSE 0 END                      
   END)         
   ,IsEmail = ISNULL(CPC.IsEmail, 0)      
   ,IsSms   = ISNULL(CPC.IsSMS, 0)      
   ,IsPhone = ISNULL(CPC.IsPhone, 0)      
   ,IsOther = ISNULL(CPC.IsOther, 0)      
  FROM Beta_vw_Candidate_All_Detail CM WITH(NOLOCK)                      
   LEFT JOIN Beta_vw_Candidate_Flags Flags                      
    ON Flags.CandidateID=CM.CandidateID                      
   LEFT JOIN Beta_vw_HiredCandidateList hired                      
    ON hired.CandidateID=CM.CandidateID      
 LEFT JOIN CandidatePreferredCommunication CPC WITH (NOLOCK)      
    ON CM.CandidateID = CPC.CandidateID      
   LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)                      
      ON CF.CandidateID = CM.CandidateID                      
  WHERE CM.CandidateID=@CandidateID and CM.CompanyID=@CompanyID                      
                      
                      
  SELECT ms.MultipleSelectionID                      
   ,ms.ActionTaken                      
   ,s.RequirementID                      
   ,s.CandidateID                      
   ,RM.RequirementCode                      
   ,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName                      
   ,am.ActionName                      
   ,ms.UserID                      
   ,um.DisplayUserName                      
   ,ms.ActionTakenDate                      
   ,JTM.JobTitleText                      
   ,ms.SelectionID                      
   INTO #tmpMultipleSelection                      
   FROM MultipleSelection ms WITh(NOLOCK)                      
   INNER JOIN Selection s WITh(NOLOCK)                       
    ON s.SelectionID=ms.SelectionID                      
   INNER JOIN RequirementMaster RM WITh(NOLOCK)                       
    ON rm.RequirementID=s.RequirementID                      
   INNER JOIN vw_CandidateBasicDetail  CM                       
    ON cm.CandidateID=s.CandidateID                      
   INNER JOIN ActionMaster AM WITh(NOLOCK)                       
    ON am.ActionID=ms.ActionTaken                      
   INNER JOIN UserMaster um WITh(NOLOCK)                       
    ON um.UserID=ms.UserID                      
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)                      
    ON JTM.JobTitleID = RM.JobTitleID                      
  WHERE ActionTaken>1                       
   AND s.CandidateID =@CandidateID                      
   AND S.CompanyID=@CompanyID                      
                      
                        
  SELECT * INTO #tmpResult FROM(                      
   SELECT pm.Comments,                      
    'Pending Action' as CurrentStatus                      
    ,tt.MultipleSelectionID                      
    ,NULL AS UserID                       
    ,NULL AS CreatedDate                           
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
    ,NULL AS CreatedDate                         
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
    ,NULL AS CreatedDate                       
   FROM ShortlistedMaster SM WITh(NOLOCK)                       
   INNER JOIN #tmpMultipleSelection tt                       
    ON tt.MultipleSelectionID=SM.MultipleSelectionID                      
   AND tt.ActionTaken=4                      
                      
  UNION ALL                      
   SELECT ID.Notes                      
   ,IRM.InterviewResultText                      
   ,tt.MultipleSelectionID                       
   ,ID.UserID                      
   ,NULL AS CreatedDate                       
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
   ,NULL AS CreatedDate                       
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
   ,OAT.CreatedDate                      
   FROM OfferAcceptedMaster OAM  WITh(NOLOCK)                         
   LEFT JOIN OfferAcceptedCommentTxn OAT  WITh(NOLOCK)                       
    ON OAM.OfferAcceptedID=OAT.OfferAcceptedID                      
   INNER JOIN OfferAcceptedTXN oTxn WITh(NOLOCK)                       
    ON oTxn.OfferAcceptedID=OAM.OfferAcceptedID                      
   INNER JOIN HiringStatusMaster HSM WITh(NOLOCK)                       
    ON hsm.HiringStatusID=OAM.HiringStatusID       INNER JOIN #tmpMultipleSelection tt                       
    ON tt.MultipleSelectionID=oTxn.MultipleSelectionID                      
   AND tt.ActionTaken=7               
               
  -- Off Board Request History            
UNION ALL            
SELECT                 
    CTR.ReasonforTermination AS Comments,           
    RTM.ReasonForTerminationText AS CurrentStatus,            
    tt.MultipleSelectionID,            
    CTR.CreatedBy AS UserID,            
    CTR.CreatedDate AS CreatedDate            
FROM ContractorTerminationRequest CTR WITH(NOLOCK)                
INNER JOIN UserMaster UM WITH(NOLOCK)             
    ON UM.UserID = CTR.CreatedBy                
LEFT JOIN ReasonForTerminationMaster RTM WITH(NOLOCK)             
    ON RTM.ReasonForTerminationID = CTR.ReasonforTerminationID                
LEFT JOIN EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)             
    ON eOTxn.EmploymentOATXNID = CTR.EmploymentOATXNID            
INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)             
    ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID            
INNER JOIN #tmpMultipleSelection tt             
    ON tt.MultipleSelectionID = oTxn.MultipleSelectionID            
             
             
  UNION ALL                      
   SELECT NSM.NotSubmittedComment                      
   ,'' AS CurrentStatus                      
   ,tt.MultipleSelectionID                      
   ,NULL AS UserID                       
   ,NULL AS CreatedDate                       
   FROM NotSubmittedMaster NSM WITh(NOLOCK)                       
   INNER JOIN #tmpMultipleSelection tt                       
    ON tt.MultipleSelectionID=NSM.MultipleSelectionID                      
   AND tt.ActionTaken=8                      
  UNION ALL                      
   SELECT RM.RejectedComment                      
   ,am.ActionName      
   ,tt.MultipleSelectionID                      
   ,NULL AS UserID                      
   ,NULL AS CreatedDate                        
   FROM RejectedMaster RM WITh(NOLOCK)                       
   INNER JOIN ActionMaster AM WITh(NOLOCK)                       
    ON am.ActionID=rm.RejectedFromAction                      
   INNER JOIN #tmpMultipleSelection tt                       
    ON tt.MultipleSelectionID=RM.MultipleSelectionID                      
   AND tt.ActionTaken=9                      
  UNION ALL                      
   SELECT WM.WithdrawComment                      
   ,'' AS ActionName            
   ,tt.MultipleSelectionID                      
   ,NULL AS UserID                       
   ,NULL AS CreatedDate                       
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
   ,NULL AS CreatedDate                             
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
                      
                        
  SELECT             
   TR.Comments,            
   CASE             
       WHEN tr.CurrentStatus IS NULL OR tr.CurrentStatus = '' THEN MS.ActionName             
       ELSE tr.CurrentStatus             
   END AS CurrentStatus,            
   CASE             
       WHEN tr.UserID IS NULL THEN ms.UserID             
       ELSE tr.UserID             
   END AS UserID,            
   um.DisplayUserName,            
   CASE             
       WHEN tr.CurrentStatus = RTM.ReasonForTerminationText THEN 'Off Board Request History'            
       ELSE MS.ActionName            
   END AS ActionName,            
   CASE             
       WHEN tr.CurrentStatus = RTM.ReasonForTerminationText THEN TR.CreatedDate            
       ELSE ms.ActionTakenDate            
   END AS ActionTakenDate,            
   CASE             
       WHEN RTM.ReasonForTerminationText IS NOT NULL THEN 101            
       ELSE MS.ActionTaken            
   END AS ActionTaken,            
   CASE             
       WHEN RTM.ReasonForTerminationText IS NOT NULL THEN 101            
       ELSE MS.ActionTaken            
   END AS ActionTaken,            
   --ms.ActionTaken,            
   ms.RequirementCode,            
   ms.RequirementID,            
   ms.CandidateID,            
   ms.CandidateName,            
   JobTitleText,            
   tr.MultipleSelectionID,            
   ms.MultipleSelectionID            
FROM #tmpResult TR            
INNER JOIN #tmpMultipleSelection MS             
ON MS.MultipleSelectionID = TR.MultipleSelectionID            
LEFT JOIN UserMaster um WITH (NOLOCK)             
    ON um.UserID = ISNULL(tr.UserID, ms.UserID)            
LEFT JOIN ReasonForTerminationMaster RTM WITH(NOLOCK)            
    ON RTM.ReasonForTerminationText = TR.CurrentStatus -- This ensures correct static check            
ORDER BY MS.ActionTaken, ms.ActionTakenDate DESC              
               
                       
   DROP TABLE #tmpResult                      
   DROP TABLE #tmpMultipleSelection                      
 END TRY                      
                      
 BEGIN CATCH                      
  EXEC uspErrorHandling                      
 END CATCH;                      
END

GO

