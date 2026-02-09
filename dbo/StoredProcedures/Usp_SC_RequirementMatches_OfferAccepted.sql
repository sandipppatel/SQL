    
    
    
CREATE PROCEDURE   [Usp_SC_RequirementMatches_OfferAccepted]    
 /*    
Author  : Haresh Kyada    
Created On : 16 AUG 2022    
Description : get the list of requirement for candidate on offer accpeted    
Parameters : EXEC  [dbo].[Usp_SC_RequirementMatches_OfferAccepted]    
    @PageNo = 1,    
    @PageSize = 50,    
    @ActionID=7,    
    @CandidateID=5210,    
    @ClientID =110     
    
Revised History:    
Name : Sunil Patel    
Date : 12th Sept 2022    
DESC : Get interview ID to show interview overview    
     
Name : Aravindhan     
Date : 13th Sept 2022    
DESC : Offer Received ID Included    
    
-- Revised History:    
--  Name : Aravindhan    
-- Date : 17-OCT-2022    
-- DESC : Get Candidate Deciion ID to show Offer Status    
    
*/    
 @PageNo INT = 1    
 ,@PageSize INT = 10    
 ,@ActionID INT =7    
 ,@CandidateID INT =0    
 ,@ClientID INT =0    
 ,@CompanyID INT = 0  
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
    
  SELECT RM.RequirementID    
    ,S.CandidateID    
    ,S.SelectionID    
    ,RM.RequirementCode    
    ,CLM.ClientName    
    ,MS.ActionTakenDate        
    ,SubmittedBy=UM.DisplayUserName     
    ,OAM.OfferAcceptedID    
    ,AD.MainAddress     
    ,AD.BaseAddress    
    ,JTM.JobtitleText    
    ,InvRating.InterviewRating    
    ,RM.ClientID    
    ,ORT.OfferReceivedID        
      ,OAM.HiringStatusID    
                ,HSM.HiringStatusText    
    ,sTxn.SubmissionID     
    ,RM.ClientID       
    ,COUNT(S.SelectionID) OVER () TotalCount    
    ,iTxn.InterviewID    
    ,OCT.OfferDecisionID    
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
  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)     
   ON oTxn.MultipleSelectionID= MS.MultipleSelectionID    
  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)     
   ON OAM.OfferAcceptedID= oTxn .OfferAcceptedID    
  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK)     
   ON HSM.HiringStatusID= OAM.HiringStatusID    
  INNER JOIN PayRateTypeMaster PT WITH (NOLOCK)     
   ON PT.PayRateTypeID= OAM.PayRateTypeID    
  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK)     
   ON RVM.RequirementID= RM.RequirementID    
  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK)     
   ON CCT.ClientContactTxnID= RVM.ClientContactTxnID      
  LEFT JOIN ClientMaster CLM WITH (NOLOCK)     
   ON CLM.ClientID= RM.ClientID     
  INNER JOIN JobTitleMaster JTM WITH(NOLOCK)     
   ON JTM.JobtitleID=RM.JobTitleID    
  LEFT JOIN RequirementLocation RL WITH (NOLOCK)     
   ON RL.RequirementID = RM.RequirementID    
  LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)    
   ON AD.AddressID=RL.AddressID    
  LEFT JOIN MultipleSelection MSub WITH(NOLOCK)    
   ON MSub.SelectionID=S.SelectionID AND MSub.ActionTaken=3    
  LEFT JOIN MultipleSelection Moffer WITH(NOLOCK)    
   ON Moffer.SelectionID=S.SelectionID AND Moffer.ActionTaken=6    
  LEFT JOIN OfferReceivedTXN ORT WITH (NOLOCK)    
   ON ORT.MultipleSelectionID = Moffer.MultipleSelectionID    
  LEFT JOIN OfferByCandidateTxn OCT WITH (NOLOCK)    
   ON OCT.OfferReceivedID = ORT.OfferReceivedID    
  LEFT JOIN SubmissionTxn sTxn WITH(NOLOCK)    
   ON sTxn.MultipleSelectionID=MSub.MultipleSelectionID     
  LEFT JOIN MultipleSelection MInv WITH(NOLOCK)    
   ON MInv.SelectionID=S.SelectionID AND MInv.ActionTaken=5    
  LEFT JOIN InterviewTxn iTxn WITH(NOLOCK)    
   ON iTxn.MultipleSelectionID= MInv.MultipleSelectionID    
  LEFT JOIN(SELECT AVG(CONVERT(INT,AnswerText))AS InterviewRating,iFeed.InterviewID,MS.SelectionID     
   FROM InterviewFeedbackTxn iFeed WITH(NOLOCK)    
    INNER JOIN InterviewFeedbackMaster IFM WITH(NOLOCK)    
     ON IFM.InterviewFeedbackID=iFeed.InterviewFeedbackID    
    INNER JOIN InterviewTxn iTxn WITH(NOLOCK)    
     ON iTxn.InterviewID=iFeed.InterviewID    
    INNER JOIN MultipleSelection MS WITH(NOLOCK)    
     ON MS.MultipleSelectionID=iTxn.MultipleSelectionID    
  WHERE IFM.QuestionType=1    and TRY_CAST(AnswerText AS INT) IS NOT NULL  
  GROUP BY iFeed.InterviewID,Ms.SelectionID ) InvRating ON InvRating.SelectionID=S.SelectionID    
  WHERE SS.ActionID = @ActionID    
   AND MS.ActionTaken = @ActionID    
   AND S.CandidateID=@CandidateID          
   AND RM.ClientID=@SPClientID    
   AND RM.CompanyID = @CompanyID  
   --AND NOT EXISTS (    
   --         SELECT CandidateID    
   -- FROM vw_SC_FlagCandidateList a1 WITH(NOLOCK)    
   -- WHERE a1.CandidateID = CM.CandidateID)    
  ORDER BY S.SelectionID DESC Offset @firstRecord ROWS    
  FETCH NEXT @pageSize ROWS ONLY;    
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

