    
    
    
    
CREATE PROCEDURE [Usp_SC_RequirementMatches_Onboarding]     
--===============================================    
/*    
 Author  : Haresh Kyada    
 Created date: 16 AUG 2022    
 Description : List of requirement on onboarding for Candidate ...    
 Parameters : Exec [Usp_SC_RequirementMatches_Onboarding]      
     @PageNo=1,    
     @PageSize=10,    
     --@ActionID=7,    
     @CandidateID=2788605,    
     @ClientID=227,
	 @CompanyID = 14
----------------------------------------------------------------------------------------------------------
	 S.No.		Date		Changes										UpdatedBy
---------------------------------------------------------------------------------------------------------
	1		04-Apr-2025		Changed the JobtitlText column spell			Aravindhan. R
	2		04-Apr-2025		Added the ActionTakenDate column 				Aravindhan. R
    
*/    
--===============================================    
@PageNo INT=1    
,@PageSize INT=10    
,@ActionID INT=7    
,@CandidateID INT=0    
,@ClientID INT= 0    
,@CompanyID INT= 0    
     
AS    
BEGIN    
 BEGIN TRY    
  --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON    
      
  DECLARE @SPClientID INT=0    
  SELECT @SPClientID=@ClientID --FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID      
      
  DECLARE @firstRecord INT    
    
  IF @PageSize IS NULL    
   SET @PageSize = 10    
    
  SET @firstRecord = (@pageNo - 1) * @pageSize     
      
  SELECT ROW_NUMBER() OVER (    
      ORDER BY S.SelectionID    
      ) AS RecordNo    
     ,S.SelectionID    
     ,SS.ActionID    
     ,CM.CandidateID    
     ,RM.RequirementID    
     ,RM.RequirementCode    
     ,JTM.JobtitleText    
     ,AM.DisplayUserName as 'AccountManager'    
     ,SubmittedBy=UM.DisplayUserName     
     ,CL.ClientName    
     ,OAM.OfferAcceptedStartDate    
     ,OAM.OfferAcceptedEndDate    
     ,OAM.OfferAcceptedID    
     ,OAT.OfferAcceptedTXNID    
     ,OfferReceivedStartDate  = OAM.CreatedDate    
     ,OBST.OnBoardingStatusID     
     ,OnBoardingStatusDate=OBST.ModifiedDate     
     ,CL.BackGroundCheckUrl          
     ,AD.MainAddress     
     ,AD.BaseAddress    
     ,sTxn.SubmissionID    
     ,RM.ClientID,
	 MSub.ActionTakenDate
     ,COUNT(1) OVER() AS TotalCount    
    FROM Selection S WITH(NOLOCK)    
    INNER JOIN SingleSelection SS WITH(NOLOCK)     
     ON S.SelectionID = SS.SelectionID    
    INNER JOIN CandidateMaster CM WITH(NOLOCK)     
     ON CM.CandidateID = S.CandidateID    
    INNER JOIN RequirementMaster RM WITH(NOLOCK)     
     ON S.RequirementID = RM.RequirementID    
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK)     
     ON JTM.JobTitleID = RM.JobTitleID    
    INNER JOIN MultipleSelection MS WITH(NOLOCK)     
     ON MS.SelectionID = S.SelectionID    
    INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)     
     ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)     
     ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
    INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)     
     ON HSM.HiringStatusID = OAM.HiringStatusID    
    INNER JOIN ClientMaster CL WITH(NOLOCK)     
     ON RM.ClientID = CL.ClientID    
    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)     
     ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
    LEFT JOIN UserMaster UM WITH (NOLOCK)     
     ON UM.UserID= MS.UserID    
    LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)     
     ON RVM.RequirementID = RM.RequirementID    
    LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)     
     ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
    LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK)     
     ON RUT.RequirementID = RM.RequirementID    
    LEFT JOIN UserMaster AM WITH (NOLOCK)     
     ON RUT.AccountManager = AM.UserID    
    LEFT JOIN OnBoardingStatusTxn OBST WITH(NOLOCK)     
     ON  OBST.OfferAcceptedID = OAM.OfferAcceptedID        
                LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK)     
     ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                LEFT JOIN Employment E WITH (NOLOCK)     
     ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    LEFT JOIN RequirementLocation RL WITH (NOLOCK)     
     ON RL.RequirementID = RM.RequirementID    
    LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)    
     ON AD.AddressID=RL.AddressID     
    LEFT JOIN MultipleSelection MSub WITH(NOLOCK)    
     ON MSub.SelectionID=S.SelectionID AND MSub.ActionTaken=3    
    LEFT JOIN SubmissionTxn sTxn WITH(NOLOCK)    
     ON sTxn.MultipleSelectionID=MSub.MultipleSelectionID     
    LEFT JOIN(SELECT AVG(CONVERT(INT,AnswerText))AS InterviewRating,iFeed.InterviewID,MS.SelectionID     
     FROM InterviewFeedbackTxn iFeed WITH(NOLOCK)    
      INNER JOIN InterviewFeedbackMaster IFM WITH(NOLOCK)    
       ON IFM.InterviewFeedbackID=iFeed.InterviewFeedbackID    
      INNER JOIN InterviewTxn iTxn WITH(NOLOCK)    
       ON iTxn.InterviewID=iFeed.InterviewID    
      INNER JOIN MultipleSelection MS WITH(NOLOCK)    
       ON MS.MultipleSelectionID=iTxn.MultipleSelectionID    
    WHERE IFM.QuestionType=1    
     GROUP BY iFeed.InterviewID,Ms.SelectionID) InvRating ON InvRating.SelectionID=S.SelectionID     
    WHERE SS.ActionID = @ActionID    
    AND MS.ActionTaken = @ActionID    
    AND S.CandidateID=@CandidateID    
    AND OAM.HiringStatusID=1          
    AND RM.ClientID=@SPClientID     
 AND RM.CompanyID = @CompanyID  
   ORDER BY S.SelectionID ASC Offset @firstRecord ROWS    
   FETCH NEXT @pageSize rows ONLY;    
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

