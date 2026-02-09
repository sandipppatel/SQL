  
  
  
CREATE PROCEDURE   [Usp_SC_RequirementMatches_Interview]  
 /*  
Author  : Haresh Kyada  
Updated BY  : Sunil Patel  
Created On : 16 AUG 2022  
Description : list of requirement on interview stage for candidate  
Parameters : EXEC Usp_SC_RequirementMatches_Interview  
     @PageNo = 1,  
     @PageSize = 10,  
     @ActionID  =5,  
     @CandidateID=959274,  
     @ClientID  =3462  
  
-- Revised History:  
--  Name : Sunil Patel  
-- Date : 26/09/2022  
-- DESC : Get interview detail ID  
       
*/  
 @PageNo INT = 1  
 ,@PageSize INT =10  
 ,@ActionID int =5  
 ,@CandidateID int =0  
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
    
  SELECT RM.RequirementID  
   ,S.CandidateID  
   ,S.SelectionID  
   ,RM.RequirementCode  
   ,CLM.ClientName  
   ,ActionTakenDate=ID.InterviewDateTime  
   ,SubmittedBy=UM.DisplayUserName   
   ,IM.InterviewID  
   ,ID.InterviewDetailID  
   ,irm.InterviewResultText  
   ,irm.InterviewResultID  
   ,AD.MainAddress   
   ,AD.BaseAddress  
   ,JTM.JobtitleText  
   ,InvRating.InterviewRating  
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
   INNER JOIN CandidateMaster CM  WITH (NOLOCK)   
    ON S.CandidateID = CM.CandidateID  
   INNER JOIN ActionMaster AM WITH (NOLOCK)   
    ON SS.ActionID = AM.ActionID  
   INNER JOIN UserMaster UM WITH (NOLOCK)   
    ON um.UserID = Ms.UserID  
   INNER JOIN InterviewTXN iTxn WITH (NOLOCK)   
    ON iTxn.MultipleSelectionID= MS.MultipleSelectionID  
   INNER JOIN InterviewMaster IM WITH (NOLOCK)   
    ON IM.InterviewID= iTxn.InterviewID  
   INNER JOIN InterviewDetail ID WITH (NOLOCK)   
    ON ID.InterviewID= IM.InterviewID  
   INNER JOIN InterviewResultMaster IRM WITH (NOLOCK)   
    ON IRM.InterviewResultID= IM.InterviewResultID  
   INNER JOIN ClientMaster CLM WITH (NOLOCK)   
    ON CLM.ClientID= RM.ClientID   
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)   
    ON JTM.JobtitleID=RM.JobTitleID  
   LEFT JOIN RequirementLocation RL WITH (NOLOCK)   
    ON RL.RequirementID = RM.RequirementID  
   LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)  
    ON AD.AddressID=RL.AddressID  
   LEFT JOIN MultipleSelection MSub WITH(NOLOCK)  
    ON MSub.SelectionID=S.SelectionID AND MSub.ActionTaken=3  
   LEFT JOIN SubmissionTxn sTxn WITH(NOLOCK)  
    ON sTxn.MultipleSelectionID=MSub.MultipleSelectionID  
   LEFT JOIN (SELECT Avg(convert(int,AnswerText))as InterviewRating,InterviewID FROM InterviewFeedbackTxn iFeed WITH(NOLOCK)  
    INNER JOIN InterviewFeedbackMaster IFM WITH(NOLOCK)  
     ON IFM.InterviewFeedbackID=iFeed.InterviewFeedbackID  
    WHERE IFM.QuestionType=1  
    GROUP BY InterviewID) InvRating ON InvRating.InterviewID=IM.InterviewID  
  
    
  
   WHERE SS.ActionID = @ActionID  
    AND MS.ActionTaken = @ActionID  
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

