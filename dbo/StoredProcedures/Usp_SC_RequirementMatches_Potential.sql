  
  
  
CREATE PROCEDURE  [Usp_SC_RequirementMatches_Potential]  
 /*  
Author  : Haresh Kyada  
Created On : 16 AUG 2022  
Description : Get the All potential requirement of candidate  
Parameters : EXEC Usp_SC_RequirementMatches_Potential  
  @PageNo = 1,  
  @PageSize = 218,  
  @CandidateID=10643,   
  @ClientID  =110  
*/  
 @PageNo INT = 1  
 ,@PageSize INT =10  
 ,@CandidateID int =null  
 ,@ClientID int =0  
 ,@CompanyID INT = 1  
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON  
    
  DECLARE @SPClientID INT=0  
  SELECT @SPClientID=@ClientID --FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID  
  
  
  DECLARE @firstRecord INT;  
        SET @firstRecord = (@pageNo - 1) * @pageSize;  
    
  SELECT RSM.CandidateID  
   ,RM.RequirementID  
   ,RM.RequirementCode  
   ,ActionTakenDate=RSM.CreatedDate  
   ,CLM.ClientName  
   ,AD.MainAddress   
   ,AD.BaseAddress  
   ,JTM.JobtitleText  
   ,UM.DisplayUserName AS SubmittedBy  
   ,RM.ClientID     
   ,COUNT(RSM.ResumeMatchID) OVER () TotalCount  
  FROM  ResumeMatch RSM WITH (NOLOCK)          
  INNER JOIN RequirementMaster RM WITH (NOLOCK)   
   ON RSM.RequirementID = RM.RequirementID  
  INNER JOIN CandidateMaster CM  WITH (NOLOCK)   
   ON RSM.CandidateID = CM.CandidateID  
  LEFT JOIN RequirementLocation RL WITH (NOLOCK)   
   ON RL.RequirementID = RM.RequirementID  
  LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)  
   ON AD.AddressID=RL.AddressID  
  LEFT JOIN UserMaster UM WITH (NOLOCK)   
   ON um.UserID = RSM.UserID  
  INNER JOIN JobTitleMaster JTM WITH(NOLOCK)   
   ON JTM.JobtitleID=RM.JobTitleID    
  LEFT JOIN ClientMaster CLM WITH (NOLOCK)   
   ON CLM.ClientID= RM.ClientID         
  WHERE RSM.CandidateID=@CandidateID        
   AND RM.ClientID=@SPClientID  
   AND RM.CompanyID = @CompanyID
   AND RM.RequirementID NOT IN(Select RequirementID FROM Selection WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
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
  ORDER BY RSM.ResumeMatchID DESC Offset @firstRecord rows  
  FETCH NEXT @pageSize rows ONLY;  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

