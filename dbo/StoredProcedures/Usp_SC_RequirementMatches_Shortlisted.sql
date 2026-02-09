  
  
CREATE PROCEDURE [Usp_SC_RequirementMatches_Shortlisted]  
 /*  
Author  : Haresh Kyada  
Created On : 16 AUG 2022  
Description : list of all requirement on current on shortlist stage for candidate  
Parameters : EXEC  [dbo].[Usp_SC_RequirementMatches_Shortlisted]  
    @PageNo = 1,  
    @PageSize = 50,  
    @ActionID=4,  
    @CandidateID=959274,  
    @ClientID =190  
*/  
 @PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@ActionID int =4  
 ,@CandidateID int =null  
 ,@ClientID int =0   
 ,@CompanyID INT = 1   
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON  
    
  DECLARE @SPClientID INT=0  
  SELECT @SPClientID=@ClientID -- FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID  
    
  IF @PageSize IS NULL  
   SET @PageSize = 10  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT  S.SelectionID   
   ,S.CandidateID  
   ,RM.RequirementID  
   ,RM.RequirementCode  
   ,MS.ActionTakenDate     
   ,AD.MainAddress   
   ,AD.BaseAddress  
   ,JTM.JobtitleText  
   ,UM.DisplayUserName AS SubmittedBy  
   ,sTxn.SubmissionID   
   ,RM.ClientID       
   ,COUNT(S.SelectionID) OVER () TotalCount  
  FROM Selection S WITH (NOLOCK)  
  INNER JOIN SingleSelection SS WITH (NOLOCK)   
   ON ss.SelectionID = S.SelectionID  
  INNER JOIN MultipleSelection MS WITH (NOLOCK)   
   ON S.SelectionID = Ms.SelectionID  
  INNER JOIN RequirementMaster RM WITH (NOLOCK)   
   ON S.RequirementID = RM.RequirementID  
  INNER JOIN JobTitleMaster JTM WITH(NOLOCK)   
   ON JTM.JobtitleID=RM.JobTitleID  
  INNER JOIN CandidateMaster CM  WITH (NOLOCK)   
   ON S.CandidateID = CM.CandidateID  
  INNER JOIN UserMaster UM WITH (NOLOCK)   
   ON um.UserID = Ms.UserID  
  INNER JOIN ShortlistedMaster SM WITH (NOLOCK)   
   ON SM.MultipleSelectionID= MS.MultipleSelectionID  
  LEFT JOIN RequirementLocation RL WITH (NOLOCK)   
   ON RL.RequirementID = RM.RequirementID  
  LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)  
   ON AD.AddressID=RL.AddressID  
  LEFT JOIN MultipleSelection MSub WITH(NOLOCK)  
   ON MSub.SelectionID=S.SelectionID AND MSub.ActionTaken=3  
  LEFT JOIN SubmissionTxn sTxn WITH(NOLOCK)  
   ON sTxn.MultipleSelectionID=MSub.MultipleSelectionID  
  WHERE SS.ActionID = @ActionID  
   AND MS.ActionTaken=@ActionID  
   AND S.CandidateID=@CandidateID   
   AND RM.ClientID=@SPClientID  
   AND RM.CompanyID = @CompanyID
   --AND NOT EXISTS  
   --              (  
   --                  SELECT 1  
   --                  FROM vw_HiredCandidateList hc WITH (NOLOCK)  
   --                  WHERE hc.CandidateID = CM.CandidateID  
   --              )  
   -- AND NOT EXISTS (  
   --                         SELECT CandidateID  
   --                         FROM vw_FlagCandidateList a1  
   --                         WHERE a1.CandidateID = CM.CandidateID)  
   -- AND NOT EXISTS (  
   --   SELECT CandidateID  
   --   FROM vw_DirectHiredOrConvertToPermCandidateList a  
   --   WHERE a.CandidateID = CM.CandidateID)     
  ORDER BY S.SelectionID DESC Offset @firstRecord rows  
  
  FETCH NEXT @pageSize rows ONLY;  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

