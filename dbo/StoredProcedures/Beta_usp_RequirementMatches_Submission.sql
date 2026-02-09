	  
      
CREATE   PROCEDURE [dbo].[Beta_usp_RequirementMatches_Submission]      
--Author  : Haresh Kyada       
--Created On : 11/21/2018      
--Description : Beta_usp_RequirementMatches_Submission details...............      
--Parameters : EXEC [dbo].[Beta_usp_RequirementMatches_Submission] @PageNo = 1,@PageSize = 50,@ActionID=3,@PendingAction=4,@CandidateID=1235993,@ClientAccountTypeID=1,@CompanyID=1      
  --2.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons      
  --3.  Abhishek Thakur    23-sept-2025  Added source property    
  --4.  30-sept-2025    Haresh Kyada       Remove LinkID Is null condition because this is based on candidateID if rangamworks candidateid is passed then want to show jobs..  
@PageNo INT = 1      
,@PageSize INT = 20      
,@ActionID INT =3      
,@PendingAction INT =4      
,@CandidateID INT =NULL      
,@ClientAccountTypeID INT =1      
,@CompanyID TINYINT=0      
,@UserID INT=0      
AS      
BEGIN      
 BEGIN TRY      
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
  SET NOCOUNT ON      
  DECLARE @Inhouse INT =0      
  DECLARE @InHouseClientID INT=110      
        
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)       
    inner join UserPermission UM WITH(NOLOCK)      
     ON UM.PermissionID=P.PermissionID       
    WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID      
      
  DECLARE @firstRecord INT      
      
  SET @firstRecord = (@pageNo - 1) * @pageSize      
      
  SELECT       
   SM.Availability      
   ,SM.IsRTS      
   ,SubmissionID=CASE WHEN Sm.SubmissionID IS NULL THEN       
     prsM.ProspectiveID       
    ELSE      
     SM.SubmissionID       
    END       
   ,SubmissionStatusText=CASE WHEN Sm.SubmissionID IS NULL THEN       
     CASE WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3 THEN 'Reject'      
     WHEN INS.ResumeStatus=1 THEN 'Accept'      
     WHEN INS.ResumeStatus=2 THEN 'On hold'      
     WHEN INS.ResumeStatus=4 THEN 'Pending Review'      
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
     WHEN INS.ResumeStatus=4 THEN 'Pending Review'      
     WHEN INS.ResumeStatus=5 THEN 'Under Review'           
     WHEN SM.SubmissionStatus=1 AND sm.IsRTS=1 THEN       
      'Pending Action'      
     ELSE            
      'Pending Action'       
     END      
    END      
   ,SubmissionStatus=CASE WHEN Sm.SubmissionID IS NULL THEN       
     CASE WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3 THEN 3 --'Reject'      
     WHEN INS.ResumeStatus=1 THEN 1 --Accept      
     WHEN INS.ResumeStatus=2 THEN 2 --'On hold'      
     WHEN INS.ResumeStatus=4 THEN 4 --'Pending Review'           
     WHEN INS.ResumeStatus=5 THEN 5 --'Under Review'      
     WHEN INS.ResumeStatus=6 THEN 6 --'Ready for Submission'      
     ELSE      
      4       
     END      
    ELSE      
    CASE WHEN SM.SubmissionStatus =2 THEN 7 --'Submitted'           
     WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3 THEN 3 --'Reject'      
     WHEN INS.ResumeStatus=1 THEN 1 --Accept      
     WHEN INS.ResumeStatus=2 THEN 2 --'On hold'      
     WHEN INS.ResumeStatus=4 THEN 4 --'Pending Review'           
     WHEN INS.ResumeStatus=5 THEN 5 --'Under Review'      
     WHEN INS.ResumeStatus=6 THEN 6 --'Ready for Submission'      
           
     WHEN SM.SubmissionStatus=1 AND sm.IsRTS=1 THEN       
      4      
     ELSE            
      4       
     END      
    END      
   ,PayRateToCandidate=CASE WHEN Sm.SubmissionID IS NULL THEN       
     nullif(convert(varchar,prsM.Amount) + '/'+ prsPT.PayRateTypeText,'')      
    ELSE      
  COALESCE(convert(varchar,sm.PayRateToCandidate) + ' / ','')+ PT.PayRateTypeText       
    END      
   ,BillRateFromClient= CASE WHEN Sm.SubmissionID IS NULL THEN       
     COALESCE(convert(varchar,RRATE.BillRateFromClient) + ' / ','')+ RPT.PayRateTypeText      
    ELSE       
     COALESCE(convert(varchar,sm.BillRateFromClient) + ' / ','')+ PT.PayRateTypeText        
END      
   ,SubmissionComment=CASE WHEN SM.SubmissionID IS NULL THEN       
     prsM.Comments      
    ELSE SMC.SubmissionComment END      
           
   ,SubmittedBy=UM.DisplayUserName       
   ,RM.ClientID      
   ,S.RequirementID         
   ,S.CandidateID      
   ,S.SelectionID      
   ,ms.ActionTakenDate      
   ,RM.RequirementCode      
   ,CLM.ClientName     
   ,CSM.SourceText    
   ,ClientContactName=ISNULL(CCT.ClientContactName,'--')      
   ,CLM.ClientAccountTypeID         
   ,CallConfirmed=(SELECT MAX(CC.TemplateID) FROM CandidateCallConversationTxn cct WITH (NOLOCK)       
        LEFT JOIN CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID          
       WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID      
             
        )--Confirmed for this requirement      
   ,CandidateFlagStatus=CF.candidateID      
   ,IsHired=CASE WHEN Hired.CandidateID>0 THEN 1 ELSE 0 END      
   ,flags.UnSubscribedSMS      
   ,COUNT(S.SelectionID) OVER () TotalCount      
   ,JT.JobTypeID      
  FROM Selection S WITH (NOLOCK)      
   INNER JOIN SingleSelection SS WITH (NOLOCK)       
    ON SS.SelectionID = S.SelectionID      
   LEFT JOIN(      
   SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID       
    FROM IntensityDetailSelection WITH (NOLOCK)       
    GROUP BY SelectionID      
   ) as Reviews on Reviews.SelectionID=S.SelectionID      
   LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)       
    ON ins.IntensityDetailID=Reviews.IntensityDetailID      
         
   INNER JOIN MultipleSelection MS WITH (NOLOCK)       
    ON S.SelectionID = MS.SelectionID AND MS.ActionTaken=ss.ActionID      
   INNER JOIN RequirementMaster RM WITH (NOLOCK)       
    ON S.RequirementID = RM.RequirementID      
   INNER JOIN UserMaster UM WITH (NOLOCK)       
    ON UM.UserID = MS.UserID      
         
   --submisison table      
   LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)       
    ON sTxn.MultipleSelectionID= MS.MultipleSelectionID      
   LEFT JOIN SubmissionMaster SM WITH (NOLOCK)       
    ON SM.SubmissionID= sTxn.SubmissionID      
   LEFT JOIN SubmissionComment SMC WITH (NOLOCK)       
    ON SM.SubmissionID = SMC.SubmissionID       
   LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK)       
    ON PT.PayRateTypeID= SM.PayRateTypeID      
   --prospective ot under review table         
   LEFT JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID= MS.MultipleSelectionID      
   LEFT JOIN ProspectiveMaster prsM WITH (NOLOCK) ON prsM.ProspectiveID= pTxn.ProspectiveID      
   LEFT JOIN PayRateTypeMaster prsPT WITH (NOLOCK) ON prsPT.PayRateTypeID= prsM.PayRateID      
         
   LEFT JOIN RequirementRate RRATE WITH (NOLOCK) ON RRATE.RequirementID = S.RequirementID      
   LEFT JOIN PayRateTypeMaster RPT WITH (NOLOCK) ON RPT.PayRateTypeID= RRATE.PayRateTypeID      
         
         
         
   LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK)       
    ON RVM.RequirementID= RM.RequirementID      
   LEFT JOIN ClientContactTxn CCT WITH (NOLOCK)       
    ON CCT.ClientContactTxnID= RVM.ClientContactTxnID        
   LEFT JOIN ClientMaster CLM WITH (NOLOCK)       
    ON CLM.ClientID= RM.ClientID      
            
   LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)       
    ON CF.CandidateID = s.CandidateID      
   LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK)       
    ON Hired.CandidateID = s.CandidateID      
   LEFT JOIN Beta_vw_Candidate_Flags flags WITH(NOLOCK)       
    ON flags.CandidateID = s.CandidateID      
    LEFT JOIN JobTypeMaster JT WITH(NOLOCK)      
    ON RM.JobTypeID=JT.JobTypeID      
  LEFT JOIN CandidateMaster CM WITH (NOLOCK)    
  ON CM.CandidateID = S.CandidateID AND CM.CompanyID = S.CompanyID    
  LEFT JOIN CandidateSourceMaster CSM WITH (NOLOCK)    
  ON CM.CandidateSourceMasterID = CSM.CandidateSourceMasterID    
  WHERE S.CompanyID=@CompanyID      
   AND SS.ActionID in(2,3)      
   AND MS.ActionTaken in(2,3)      
         
   AND ((@PendingAction=4 AND (sm.SubmissionID IS NULL OR       
    (sm.SubmissionStatus=1 AND sm.IsRTS=1 AND ins.ResumeStatus IS NULL)      
     OR INS.ResumeStatus=4) )      
    OR (@PendingAction<>4 AND sm.SubmissionID IS NOT NULL AND ins.ResumeStatus IS NOT NULL   )      
    )       
   AND S.CandidateID=@CandidateID      
   AND ((@Inhouse>0 AND 1=1)      
   OR( @Inhouse=0 AND       
   (RM.ClientID<>@InHouseClientID      
   OR (RM.RequirementID IN (      
   (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)      
     union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID      
     union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)      
   ))))      
      
      
  ORDER BY MS.ActionTakenDate DESC Offset @firstRecord ROWS      
      
  FETCH NEXT @pageSize rows ONLY;      
      
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

