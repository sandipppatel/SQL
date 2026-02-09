    
    
CREATE PROCEDURE  [Usp_SC_RequirementMatches_OfferReceived]    
 /*    
Author  : Haresh Kyada    
Created On : 16 AUG 2022    
Description : get the list of requirement on offer received by candidate    
Parameters : EXEC  Usp_SC_RequirementMatches_OfferReceived   
    @PageNo = 1,    
    @PageSize = 50,    
    @ActionID=6,    
    @CandidateID=2787863,    
    @ClientID =227,
	@CompanyID = 14
    
*/    
 @PageNo INT = 1    
 ,@PageSize INT = 10    
 ,@ActionID int =6    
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
      
  IF @PageSize IS NULL    
   SET @PageSize = 10    
    
  DECLARE @firstRecord INT    
    
  SET @firstRecord = (@pageNo - 1) * @pageSize    
    
  SELECT RM.RequirementID    
   ,S.CandidateID    
   ,S.SelectionID    
   ,RM.RequirementCode    
   ,CLM.ClientName    
   ,MS.ActionTakenDate        
   ,SubmittedBy=UM.DisplayUserName     
   ,ORM.OfferReceivedID    
   ,AD.MainAddress     
   ,AD.BaseAddress    
   ,JTM.JobtitleText    
   ,InvRating.InterviewRating    
   ,RM.ClientID      
   ,sTxn.SubmissionID    
   ,iTxn.InterviewID    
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
  INNER JOIN UserMaster UM WITH (NOLOCK)     
   ON um.UserID = Ms.UserID    
  INNER JOIN OfferReceivedTXN rTxn WITH (NOLOCK)     
   ON rTxn.MultipleSelectionID= MS.MultipleSelectionID    
  INNER JOIN OfferReceivedMaster ORM WITH (NOLOCK)     
   ON ORM.OfferReceivedID= rTxn.OfferReceivedID    
  LEFT OUTER JOIN OfferReceivedInformation ORI WITH (NOLOCK)     
   ON ORI.OfferReceivedID= rTxn.OfferReceivedID    
  LEFT OUTER JOIN PayRateTypeMaster PT WITH (NOLOCK)     
   ON PT.PayRateTypeID= ORI.PayRateTypeID    
  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK)     
   ON RVM.RequirementID= RM.RequirementID    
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
  LEFT JOIN MultipleSelection MInv WITH(NOLOCK)    
   ON MInv.SelectionID=S.SelectionID AND MSub.ActionTaken=5    
  LEFT JOIN InterviewTxn iTxn WITH(NOLOCK)    
   ON iTxn.MultipleSelectionID=MInv.MultipleSelectionID     
  LEFT JOIN(SELECT AVG(CONVERT(INT,AnswerText))AS InterviewRating,iFeed.InterviewID,MS.SelectionID     
   FROM InterviewFeedbackTxn iFeed WITH(NOLOCK)    
    INNER JOIN InterviewFeedbackMaster IFM WITH(NOLOCK)    
     ON IFM.InterviewFeedbackID=iFeed.InterviewFeedbackID    
    INNER JOIN InterviewTxn iTxn WITH(NOLOCK)    
     ON iTxn.InterviewID=iFeed.InterviewID    
    INNER JOIN MultipleSelection MS WITH(NOLOCK)    
     ON MS.MultipleSelectionID=iTxn.MultipleSelectionID    
  WHERE IFM.QuestionType=1     AND  TRY_CAST(AnswerText AS INT) IS NOT NULL 
  GROUP BY iFeed.InterviewID,Ms.SelectionID) InvRating ON InvRating.SelectionID=S.SelectionID    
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
    --    FROM [dbo].[vw_SC_FlagCandidateList] a1 WITH (NOLOCK)    
    --    WHERE a1.CandidateID = CM.CandidateID)    
    --AND NOT EXISTS (    
    --    SELECT CandidateID    
    --    FROM [dbo].[vw_SC_DirectHiredOrConvertToPermCandidateList] a WITH (NOLOCK)    
    --    WHERE a.CandidateID = CM.CandidateID)    
  ORDER BY S.SelectionID ASC Offset @firstRecord ROWS    
  FETCH NEXT @pageSize rows ONLY;    
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

