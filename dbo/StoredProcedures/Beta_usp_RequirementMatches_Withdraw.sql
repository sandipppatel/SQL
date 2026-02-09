  
CREATE PROCEDURE [dbo].[Beta_usp_RequirementMatches_Withdraw]  
--Author  : Haresh Kyada   
--Created On : 12/06/2018  
--Description : Get All withraw applicant  
--Parameters : EXEC [dbo].[Beta_usp_RequirementMatches_Withdraw] @PageNo = 1,@PageSize = 50,@ActionID=10,@CandidateID=1235993,@ClientAccountTypeID=1,@CompanyID=1  
  
  
--SrNo. UpdatedDate           UpdatedBy            Description  
--1. 22-FEB-2024        Shailesh Desai    CAB ID 10229 Added CallConfirmed in Select  
  --2.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons  
  --3.  30-sept-2025    Haresh Kyada       Remove the LinkID IS NULL condition, as the logic is now based on CandidateID. If a RangamWorks CandidateID is provided, the jobs should be displayed accordingly..  
@PageNo              INT     = 1,  
@PageSize            INT     = 20,  
@ActionID            INT     = 10,  
@CandidateID         INT     = NULL,  
@ClientAccountTypeID INT     = 1,  
@CompanyID           TINYINT = 0  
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
  
  
  IF @PageSize IS NULL  
   SET @PageSize = 10  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT wTxn.WithdrawID  
   ,wTxn.WithdrawComment  
   ,RM.RequirementID  
   ,S.CandidateID  
   ,S.SelectionID     
   ,RM.RequirementCode  
   ,CLM.ClientName  
   ,ClientContactName=ISNULL(CCT.ClientContactName,'--')  
   ,SubmittedBy=UM.DisplayUserName   
   ,MS.ActionTakenDate        
   ,CLM.ClientAccountTypeID      
     
   ,CLM.ClientAccountTypeID     
   ,CandidateFlagStatus=CCF.candidateID  
   ,cf.UnSubscribedSMS     
   ,IsHired=case when Hired.CandidateID>0 then 1 else 0 end  
   ,COUNT(S.SelectionID) OVER () TotalCount  
   ,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK)   
    LEFT JOIN CallConversation cc WITH (NOLOCK)   
     ON cc.CallConversationID=cct.CallConversationID      
    WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID       
    ) as CallConfirmed  
  FROM Selection S WITH (NOLOCK)  
   INNER JOIN SingleSelection SS WITH (NOLOCK)   
    ON ss.SelectionID = S.SelectionID  
   INNER JOIN MultipleSelection MS WITH (NOLOCK)   
    ON S.SelectionID = Ms.SelectionID  
   INNER JOIN WithdrawMaster wTxn WITH (NOLOCK)   
    ON wTxn.MultipleSelectionID= MS.MultipleSelectionID  
     
  
   LEFT JOIN MultipleSelection subMS WITH (NOLOCK)  
    ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3  
   LEFT JOIN UserMaster UM WITH (NOLOCK)   
    ON um.UserID = subMS.UserID  
  
   INNER JOIN RequirementMaster RM WITH (NOLOCK)   
    ON S.RequirementID = RM.RequirementID  
   LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK)   
    ON RVM.RequirementID= RM.RequirementID  
   LEFT JOIN ClientContactTxn CCT WITH (NOLOCK)   
    ON CCT.ClientContactTxnID= RVM.ClientContactTxnID    
   LEFT JOIN ClientMaster CLM WITH (NOLOCK)   
    ON CLM.ClientID= RM.ClientID    
     
   LEFT JOIN Beta_vw_Candidate_Flags CF WITH (NOLOCK)   
    ON CF.CandidateID = s.CandidateID  
   LEFT JOIN Beta_vw_FlagCandidateList CCF WITH (NOLOCK)   
    ON CCF.CandidateID = s.CandidateID  
   LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK)   
    ON Hired.CandidateID = s.CandidateID  
  
  WHERE SS.ActionID = @ActionID  
   AND MS.ActionTaken=@ActionID  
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

