    
CREATE   PROCEDURE [dbo].[Beta_usp_RequirementMatches_Shortlisted]    
--Author  : Drashti Patel    
--Created On : 29th Nov 2018    
--Description : Beta_usp_RequirementMatches_Shortlisted details.    
--Parameters : EXEC [dbo].[Beta_usp_RequirementMatches_Shortlisted] @PageNo = 1,@PageSize = 50,@ActionID=4,@CandidateID=1242404,@ClientAccountTypeID=1,@CompanyID=1    
    
--Updated ON : 21/7/2020 -Sweta Rana    
--Letf Join JobTypeMaster for Replace bill rate pay rate with salary when job type is permanent    
    
--SrNo. UpdatedDate           UpdatedBy            Description    
--1. 22-FEB-2024        Shailesh Desai    CAB ID 10229 Added CallConfirmed in Select    
  --2.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons    
  --3.  30-sept-2025    Haresh Kyada       Remove the LinkID IS NULL condition, as the logic is now based on CandidateID. If a RangamWorks CandidateID is provided, the jobs should be displayed accordingly..  
@PageNo              INT     = 1,    
@PageSize            INT     = 20,    
@ActionID            INT     = 4,    
@CandidateID         INT     = NULL,    
@ClientAccountTypeID INT     = 1,    
@CompanyID           TINYINT = 0    
,@UserID INT=0    
AS    
     BEGIN    
         BEGIN TRY    
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
            SET NOCOUNT ON;    
       
   DECLARE @Inhouse INT =0    
   DECLARE @InHouseClientID INT=110    
      
   SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)     
    inner join UserPermission UM WITH(NOLOCK)    
     ON UM.PermissionID=P.PermissionID     
    WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID    
    
             DECLARE @firstRecord INT;    
             SET @firstRecord = (@pageNo - 1) * @pageSize;    
             SELECT RM.RequirementID,    
                    RM.RequirementCode,    
                    CLM.ClientName,    
                    ISNULL(CCT.ClientContactName, '--') AS ContactName,    
                    SubmittedBy = um.DisplayUserName,    
                    PayRateToCandidate = NULLIF(CONVERT( VARCHAR, SubM.PayRateToCandidate)+'/', '')+PT.PayRateTypeText,    
                    BillRateFromClient = NULLIF(CONVERT( VARCHAR, SubM.BillRateFromClient)+'/', '')+PT.PayRateTypeText,    
                    MS.ActionTakenDate,    
                    S.CandidateID,       
     CSM.SourceText,      
                    S.SelectionID,    
                    sm.ShortlistedID,    
                    SM.ShortlistedStatus,    
                    SM.ShortlistedStatusComment,    
                    CandidateFlagStatus = CF.candidateID,    
                    flags.UnSubscribedSMS,    
                    IsHired = CASE    
                                  WHEN Hired.CandidateID > 0    
                                  THEN 1    
                                  ELSE 0    
                              END,    
                    COUNT(S.SelectionID) OVER() TotalCount,    
                    CLM.ClientAccountTypeID,    
                    flags.UnSubscribedSMS,    
                    CandidateFlagStatus = CF.candidateID    
    ,JT.JobTypeID    
    ,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK)     
    LEFT JOIN CallConversation cc WITH (NOLOCK)     
     ON cc.CallConversationID=cct.CallConversationID        
    WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID         
    ) as CallConfirmed    
             FROM Selection S WITH (NOLOCK)    
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID    
                  LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID = s.SelectionID    
                                                                     AND subMS.ActionTaken = 3    
                  LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID = subMS.MultipleSelectionID    
                  LEFT JOIN SubmissionMaster SubM WITH (NOLOCK) ON SubM.SubmissionID = sTxn.SubmissionID    
                  LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID = SubM.PayRateTypeID    
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = subMS.UserID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN ShortlistedMaster SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID    
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
                  LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID    
                  LEFT JOIN Beta_vw_Candidate_Flags flags WITH (NOLOCK) ON flags.CandidateID = s.CandidateID    
                  LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK) ON CF.CandidateID = s.CandidateID    
                  LEFT JOIN Beta_vw_HiredCandidateList Hired WITH (NOLOCK) ON Hired.CandidateID = s.CandidateID    
      LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID  
    LEFT JOIN CandidateMaster CM WITH (NOLOCK)      
  ON CM.CandidateID = S.CandidateID AND CM.CompanyID = S.CompanyID      
  LEFT JOIN CandidateSourceMaster CSM WITH (NOLOCK)      
  ON CM.CandidateSourceMasterID = CSM.CandidateSourceMasterID      
             WHERE SS.ActionID = @ActionID    
                   AND MS.ActionTaken = @ActionID    
                   AND S.CandidateID = @CandidateID    
                   AND S.CompanyID = @CompanyID    
    AND ((@Inhouse>0 AND 1=1)    
    OR( @Inhouse=0 AND     
    (RM.ClientID<>@InHouseClientID    
    OR (RM.RequirementID IN (    
    (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)    
      union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID    
      union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)    
    ))))     
     
    
             ORDER BY MS.ActionTakenDate DESC Offset @firstRecord ROWS    
    FETCH NEXT @pageSize ROWS ONLY;    
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

