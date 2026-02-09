  
  
  
CREATE PROCEDURE  [Usp_SC_RequirementMatches_Submission]  
 /*  
Author  : Haresh Kyada  
Created On : 16 AUG 2022  
Description : RequirementMatches submission details...............  
Parameters : EXEC Usp_SC_RequirementMatches_Submission  
     @PageNo = 1,  
     @PageSize = 10,  
     @CandidateID=10442,  
     @ActionID  =1,  
     @ClientID  =3462,  
     @SubmissionStatus=2  
*/  
 @PageNo INT = 1  
 ,@PageSize INT =10  
 ,@ActionID int =3  
 ,@CandidateID int =null  
 ,@ClientID int =0  
 ,@SubmissionStatus INT=2  
 ,@CompanyID INT = 0
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON  
  
  DECLARE @SPClientID INT=0  
  SELECT @SPClientID=@ClientID --FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID  
  
  DECLARE @firstRecord INT;  
        SET @firstRecord = (@pageNo - 1) * @pageSize;  
    
  SELECT S.SelectionID   
   ,S.CandidateID  
   ,RM.RequirementID  
   ,RM.RequirementCode  
   ,SM.SubmissionID  
   ,MS.ActionTakenDate     
   ,AD.MainAddress   
   ,AD.BaseAddress  
   ,JTM.JobtitleText  
   ,UM.DisplayUserName AS SubmittedBy  
   ,RM.ClientID     
   ,COUNT(S.SelectionID) OVER () TotalCount    
  FROM Selection S WITH (NOLOCK)  
   INNER JOIN SingleSelection SS WITH (NOLOCK)  
    ON SS.SelectionID = S.SelectionID  
   INNER JOIN MultipleSelection MS WITH (NOLOCK)  
    ON S.SelectionID = MS.SelectionID  
   INNER JOIN CandidateMaster CM WITH (NOLOCK)  
    ON S.CandidateID = CM.CandidateID  
   INNER JOIN RequirementMaster RM WITH (NOLOCK)   
    ON S.RequirementID = RM.RequirementID  
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)   
    ON JTM.JobtitleID=RM.JobTitleID  
   INNER JOIN UserMaster UM WITH (NOLOCK)  
    ON UM.UserID = MS.UserID  
   INNER JOIN SubmissionTXN sTxn WITH (NOLOCK)  
    ON sTxn.MultipleSelectionID = MS.MultipleSelectionID  
   INNER JOIN SubmissionMaster SM WITH (NOLOCK)  
    ON SM.SubmissionID = sTxn.SubmissionID     
   LEFT JOIN RequirementLocation RL WITH (NOLOCK)   
    ON RL.RequirementID = RM.RequirementID  
   LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)  
    ON AD.AddressID=RL.AddressID  
   WHERE SS.ActionID = @ActionID  
    AND MS.ActionTaken = @ActionID  
    AND SM.SubmissionStatus = @SubmissionStatus      
    AND S.CandidateID=@CandidateID        
    AND RM.ClientID=@SPClientID  
	AND RM.CompanyID = @CompanyID
    --AND NOT EXISTS (  
    -- SELECT 1  
    -- FROM [dbo].[vw_SC_HiredCandidateList] hc WITH (NOLOCK)  
    -- WHERE hc.CandidateID = CM.CandidateID)  
    --AND NOT EXISTS (  
    --    SELECT CandidateID  
    --    FROM [dbo].[vw_SC_FlagCandidateList] a1  
    --    WHERE a1.CandidateID = CM.CandidateID)  
    --AND NOT EXISTS (  
    --    SELECT CandidateID  
    --    FROM [dbo].[vw_SC_DirectHiredOrConvertToPermCandidateList] a  
    --    WHERE a.CandidateID = CM.CandidateID)  
  ORDER BY S.SelectionID ASC Offset @firstRecord ROWS  
  
  FETCH NEXT @pageSize ROWS ONLY;  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

