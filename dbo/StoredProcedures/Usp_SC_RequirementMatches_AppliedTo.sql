  
  
  
CREATE PROCEDURE  [Usp_SC_RequirementMatches_AppliedTo]  
 /*  
Author  : Haresh Kyada  
Created On : 16 AUG 2022  
Description : RequirementMatches Assessment details...............  
Parameters : exec Usp_SC_RequirementMatches_AppliedTo  
     @PageNo = 1,  
     @PageSize = 10,  
     @CandidateID=10442,  
     @ActionID  =1,  
     @ClientID  =3462  
*/  
 @PageNo INT = 1  
 ,@PageSize INT =10  
 ,@ActionID int =1  
 ,@CandidateID int =null  
 ,@ClientID int =0  
 ,@CompanyID INT = 1  
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  DECLARE @SPClientID INT=0  
  
  SELECT @SPClientID=@ClientID --FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID  
  
  SET NOCOUNT ON  
  DECLARE @firstRecord INT;  
        SET @firstRecord = (@pageNo - 1) * @pageSize;  
    
       SELECT S.SelectionID   
   ,S.CandidateID  
   ,RM.RequirementID  
   ,RM.RequirementCode  
   ,MS.ActionTakenDate     
   ,CLM.ClientName  
   ,AD.MainAddress   
   ,AD.BaseAddress  
   ,JTM.JobtitleText  
   ,JT.JobTypeText  
   ,UM.DisplayUserName AS SubmittedBy  
   ,RM.ClientID     
   ,COUNT(S.SelectionID) OVER () TotalCount  
  FROM Selection S WITH (NOLOCK)  
  INNER JOIN SingleSelection SS WITH (NOLOCK)   
   ON ss.SelectionID = S.SelectionID  
  INNER JOIN MultipleSelection MS WITH (NOLOCK)   
   ON S.SelectionID = Ms.SelectionID  
  LEFT JOIN RequirementMaster RM WITH (NOLOCK)   
   ON S.RequirementID = RM.RequirementID  
  INNER JOIN CandidateMaster CM  WITH (NOLOCK)   
   ON S.CandidateID = CM.CandidateID  
  LEFT JOIN RequirementLocation RL WITH (NOLOCK)   
   ON RL.RequirementID = RM.RequirementID  
  LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)  
   ON AD.AddressID=RL.AddressID  
  LEFT JOIN UserMaster UM WITH (NOLOCK)   
   ON um.UserID = Ms.UserID  
  INNER JOIN JobTitleMaster JTM WITH(NOLOCK)   
   ON JTM.JobtitleID=RM.JobTitleID  
   INNER JOIN JobTypeMaster JT WITH(NOLOCK)   
   ON JT.JobTypeID=RM.JobTypeID  
  LEFT JOIN ClientMaster CLM WITH (NOLOCK)   
   ON CLM.ClientID= RM.ClientID         
  WHERE SS.ActionID =@ActionID   
   AND MS.ActionTaken=@ActionID   
   AND S.CandidateID=@CandidateID        
   AND RM.ClientID=@SPClientID  
   AND RM.CompanyID = @CompanyID
   --AND NOT EXISTS (  
   --  SELECT 1  
   --  FROM [dbo].[vw_SC_HiredCandidateList] hc WITH (NOLOCK)  
   --  WHERE hc.CandidateID = CM.CandidateID)  
   -- AND NOT EXISTS (  
   --     SELECT CandidateID  
   --     FROM [dbo].[vw_SC_FlagCandidateList] a1  
   --     WHERE a1.CandidateID = CM.CandidateID)  
   -- AND NOT EXISTS (  
   --     SELECT CandidateID  
   --     FROM [dbo].[vw_SC_DirectHiredOrConvertToPermCandidateList] a  
   --     WHERE a.CandidateID = CM.CandidateID)  
  ORDER BY S.SelectionID ASC Offset @firstRecord rows  
  
  FETCH NEXT @pageSize rows ONLY;  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

