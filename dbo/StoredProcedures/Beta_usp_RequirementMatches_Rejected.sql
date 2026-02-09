  
CREATE PROCEDURE [dbo].[Beta_usp_RequirementMatches_Rejected]  
--Author  : Haresh Kyada  
--Created On : 12/25/2018  
--Description : RequirementMatches interview details...............  
--Parameters : exec Beta_usp_RequirementMatches_Rejected @PageNo = 1,@PageSize = 150,@ActionID =9,@CandidateID=152512,@ClientAccountTypeID  =1,@companyID=1  
  
--SrNo. UpdatedDate           UpdatedBy            Description  
--1. 22-FEB-2024        Shailesh Desai    CAB ID 10229 Added CallConfirmed in Select  
  --2.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons  
  --3.  30-sept-2025    Haresh Kyada       Remove the LinkID IS NULL condition, as the logic is now based on CandidateID. If a RangamWorks CandidateID is provided, the jobs should be displayed accordingly..  
@PageNo INT = 1  
,@PageSize INT = 20  
,@ActionID INT =9  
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
  
  
  IF @PageSize IS NULL  
   SET @PageSize = 20  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT   
   rTxn.RejectedID  
   ,rTxn.RejectedComment  
   ,rtxn.RejectedFromAction  
   ,RejectedFromActionText=RAM.ActionName  
   ,RM.RequirementID  
   ,S.CandidateID  
   ,S.SelectionID     
   ,RM.RequirementCode  
   ,CLM.ClientName  
   ,ClientContactName=ISNULL(CCT.ClientContactName,'--')  
   ,SubmittedBy=UM.DisplayUserName   
   ,MS.ActionTakenDate        
   ,CLM.ClientAccountTypeID     
   ,CandidateFlagStatus=CF.candidateID  
   ,IsHired=CASE WHEN Hired.CandidateID >0 THEN 1 ELSE 0 END  
   ,flags.UnSubscribedSMS  
   ,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK)   
    LEFT JOIN CallConversation cc WITH (NOLOCK)   
     ON cc.CallConversationID=cct.CallConversationID      
    WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID       
    ) as CallConfirmed  
   ,COUNT(S.SelectionID) OVER () TotalCount   
  FROM Selection S WITH (NOLOCK)  
   INNER JOIN SingleSelection SS WITH (NOLOCK)   
    ON ss.SelectionID = S.SelectionID  
   INNER JOIN MultipleSelection MS WITH (NOLOCK)   
    ON S.SelectionID = Ms.SelectionID  
  
   INNER JOIN RejectedMaster rTxn WITH (NOLOCK)   
    ON rTxn .MultipleSelectionID= MS.MultipleSelectionID  
   LEFT JOIN ActionMaster RAM WITH(NOLOCK)   
    ON RAM.ActionID=rTxn.RejectedFromAction  
   --submission details join  
   LEFT JOIN MultipleSelection subMS WITH (NOLOCK)  
    ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3  
   LEFT JOIN UserMaster UM WITH (NOLOCK)   
    ON um.UserID = subMS.UserID     
   --end of submission details join  
  
   --req details  
   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
   LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID= RM.RequirementID  
   LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID= RVM.ClientContactTxnID    
   LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID= RM.ClientID    
   --candidate flags  
   LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)   
     ON CF.CandidateID = s.CandidateID  
    LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK)   
     ON Hired.CandidateID = s.CandidateID  
    LEFT JOIN Beta_vw_Candidate_Flags flags WITH(NOLOCK)   
     ON flags.CandidateID = s.CandidateID  
  
  WHERE S.CompanyID=@CompanyID  
   AND SS.ActionID = @ActionID   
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

