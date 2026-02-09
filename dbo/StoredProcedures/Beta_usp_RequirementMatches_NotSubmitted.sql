   CREATE PROCEDURE [dbo].[Beta_usp_RequirementMatches_NotSubmitted]  
--Author  : Haresh Kyada  
--Created On : 11/20/2018  
--Description : RequirementMatches not submitted details...............  
--Parameters : exec Beta_usp_RequirementMatches_NotSubmitted @PageNo = 1,@PageSize = 150,@ActionID =8,@CandidateID=152512,@ClientAccountTypeID  =1,@companyID=1  
  --2.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons  
  --3.  Haresh Kyada  30-sept-2025          Remove the LinkID IS NULL condition, as the logic is now based on CandidateID. If a RangamWorks CandidateID is provided, the jobs should be displayed accordingly..  
@PageNo INT = 1  
,@PageSize INT = 20  
,@ActionID INT =8  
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
   RM.RequirementID  
   ,S.CandidateID  
   ,S.SelectionID     
   ,RM.RequirementCode  
   ,CLM.ClientName  
   ,ClientContactName=ISNULL(CCT.ClientContactName,'--')  
   ,SubmittedBy=UM.DisplayUserName   
   ,MS.ActionTakenDate        
   ,nTxn.NotSubmittedID  
   ,nTxn.NotSubmittedComment   
   ,CLM.ClientAccountTypeID     
  
   ,CandidateFlagStatus=CF.candidateID  
   ,IsHired=CASE WHEN Hired.CandidateID>0 THEN 1 ELSE 0 END  
   ,flags.UnSubscribedSMS  
   ,COUNT(S.SelectionID) OVER () TotalCount  
  
  
  FROM Selection S WITH (NOLOCK)  
   INNER JOIN SingleSelection SS WITH (NOLOCK)   
    ON ss.SelectionID = S.SelectionID  
   INNER JOIN MultipleSelection MS WITH (NOLOCK)  
    ON S.SelectionID = Ms.SelectionID  
   INNER JOIN RequirementMaster RM WITH (NOLOCK)   
    ON S.RequirementID = RM.RequirementID  
   INNER JOIN UserMaster UM WITH (NOLOCK)   
    ON um.UserID = Ms.UserID  
   INNER JOIN NotSubmittedMaster nTxn WITH (NOLOCK)   
    ON nTxn.MultipleSelectionID= MS.MultipleSelectionID  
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
  WHERE SS.ActionID = @ActionID  
   AND MS.ActionTaken=@ActionID  
   AND S.CandidateID=@CandidateID  
   AND S.CompanyID=@CompanyID  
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

