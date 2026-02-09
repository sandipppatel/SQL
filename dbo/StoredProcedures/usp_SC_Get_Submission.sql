    
CREATE PROCEDURE [usp_SC_Get_Submission]    
/*    
Author  : Haresh Kyada    
Created ON. : 25 JUL 2022    
Description : Get the Submisison detail      
Paramenter : usp_SC_Get_Submission    
    
Revision:     
Author  : Aravindhan     
Created ON. : 20 Sepy 2022     
Description : CRA Email Changes      
Paramenter : usp_SC_Get_Submission 294207,227      
WorkDuration,workLocation,HoursPerWeek columns are added    

Author  : Aravindhan     
Created ON. : 20 Sepy 2022     
Description : View Resume changes
Paramenter : usp_SC_Get_Submission 294207,227      
Changes : HTML ResumeContent coumn from DisplayCandidateResume is added
    
*/    
    
@SubmissionID INT = 0,    
@ClientID INT=0    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             DECLARE @OpenSlotOver INT= 0;    
             DECLARE @CallConfirm BIT= 0;    
             DECLARE @CandidateID INT= 0;    
             DECLARE @ResumeID INT= 0;    
                 
    SELECT @CandidateID=S.CandidateID,@ResumeID=SM.ResumeID    
    FROM [dbo].SubmissionMaster SM WITH (NOLOCK)    
     INNER JOIN SubmissionTXN sTxn WITH (NOLOCK)     
      ON sTxn.SubmissionID = Sm.SubmissionID    
     INNER JOIN MultipleSelection MS WITH (NOLOCK)     
      ON MS.MultipleSelectionID = sTxn.MultipleSelectionID    
     INNER JOIN Selection S WITH (NOLOCK)     
      ON S.SelectionID = MS.SelectionID    
    
             SELECT SM.SubmissionID    
    ,BillRateFromClient=CASE WHEN SM.BillRateFromClient IS NULL OR SM.BillRateFromClient = 0.00 THEN RR.BillRateFromClient ELSE SM.BillRateFromClient END     
    ,PayRateToCandidate=CASE WHEN SM.PayRateToCandidate IS NULL OR SM.PayRateToCandidate = 0.00 THEN RR.PayRateToCandidate ELSE SM.PayRateToCandidate END           
    ,RR.BillRateFromClientCurrencyID    
    ,RR.PayRateToCandidateCurrencyID    
    ,PayRateToCandidateCurrencyCode=ISNULL(CURR.Code, 'USD')    
                ,SM.PayRateTypeID    
                ,SM.SubmissionStatus    
    ,RST.RequirementShiftTimingFrom +'-'+RST.RequirementShiftTimingTo RequirementShift    
    ,RST.RequirementHoursPerWeek AS HoursPerWeek     
    
    ,ROT.DisplayCaption  as WorkLocation    
    ,RM.RequirementDuration as WorkDuration    
                ,SM.[Availability]    
                ,SM.ResumeID    
                ,SC.SubmissionComment    
                ,SCA.AccountManagerComment    
                ,SU.UserID    
    ,UM.DisplayUserName UserName    
                ,SU.SubmissionDate    
                ,SU.IsSubmitted    
                ,S.RequirementID    
                ,S.CandidateID    
    ,CM.Birthdate    
    ,CM.Email    
    ,CLM.clientName    
    ,CM.FirstName    
    ,isnull(CM.FirstName,'')+' '+isnull(CM.LastName,'')CandidateName    
    ,JT.JobTypeText    
    ,JTM.JobTitleText    
    ,RM.RequirementCode    
                ,S.SelectionID    
                ,CFLAG.CandidateFlagID    
    ,RM.JobTypeID    
    ,SM.ShiftPreference    
    ,CLM.ClientName    
    ,IsBackGroundCheck = SM.IsReadyForBackgroundCheck    
                ,IsDrugTest = SM.IsReadyForDrugTest    
    ,SM.CurrencyID    
    ,PRT.PayRateTypeText    
    ,CHM.Email HiringManagerEmail     
    ,SupplierName='Rangam Consultant Inc.', 
	DCR.DisplayCandidateResumeID,
	DCR.HTMLResumeContent
               FROM [dbo].SubmissionMaster SM WITH (NOLOCK)    
     INNER JOIN SubmissionTXN sTxn WITH (NOLOCK)     
      ON sTxn.SubmissionID = Sm.SubmissionID    
     INNER JOIN MultipleSelection MS WITH (NOLOCK)     
      ON MS.MultipleSelectionID = sTxn.MultipleSelectionID    
     INNER JOIN Selection S WITH (NOLOCK)     
      ON S.SelectionID = MS.SelectionID    
     INNER JOIN CandidateMaster CM WITH (NOLOCK)     
      ON S.CandidateID = CM.CandidateID    
     INNER JOIN SingleSelection SS WITH (NOLOCK)     
      ON SS.SelectionID = S.SelectionID    
     LEFT OUTER JOIN SubmissionComment SC WITH (NOLOCK)     
      ON SC.SubmissionID = SM.SubmissionID    
     LEFT OUTER JOIN SubmissionAccountManagerComment SCA WITH (NOLOCK)     
      ON SCA.SubmissionID = SM.SubmissionID    
     LEFT OUTER JOIN SubmissionByUser SU WITH (NOLOCK)     
      ON SU.SubmissionID = SM.SubmissionID    
     INNER JOIN RequirementMaster RM WITH(NOLOCK)    
      ON RM.RequirementID=S.RequirementID    
     Left Join RequirementHiringManagerTxn RH WITH (NOLOCK)    
         ON RH.RequirementID = rm.RequirementID    
           Left Join ClientHiringManagerMaster CHM WITH (NOLOCK)     
         ON CHM.ClientHiringManagerID = RH.ClientHiringManagerID      
     LEFT JOIN RemoteOptionTypeMaster ROT WITH (NOLOCK)      
      on ROT.RemoteOptionTypeID = RM.RemoteOptionTypeID    
     INNER JOIN RequirementShiftTimings RST WITH(NOLOCK)     
      ON RM.RequirementID=RST.RequirementID    
     LEFT JOIN RequirementRate RR WITH(NOLOCK)    
      ON RR.RequirementID=S.RequirementID    
      INNER JOIN JobTypeMaster JT WITH (NOLOCK)      
      ON JT.JobTypeID = RM.JobTypeID     
     INNER JOIN JobTitleMaster JTM WITH (NOLOCK)      
      ON JTM.JobTitleID = RM.JobTitleID    
     INNER JOIN PayRateTypeMaster PRT WITH (NOLOCK)     
      ON PRT.PayRateTypeID = SM.PayRateTypeID     
     INNER JOIN ClientMaster CLM WITH (NOLOCK)     
      ON  CLM.ClientID =RM.ClientID     
     LEFT JOIN CurrencyMaster CURR WITH(NOLOCK)    
      ON CURR.currencyid =RR.BillRateFromClientCurrencyID    
      LEFT JOIN UserMaster UM WITH(NOLOCK)    
      ON UM.UserID=SU.UserId    
             LEFT JOIN(SELECT CandidateFlagID,CandidateID,FlagID    
      FROM CandidateFlag WITH (NOLOCK)    
                        WHERE CandidateID = @CandidateID AND FlagID = 6    
      ) CFLAG ON CFLAG.CandidateID = S.CandidateID 
	  LEFT JOIN DisplayCandidateResume DCR WITH(NOLOCK)
			ON DCR.CandidateID = S.CandidateID 
                     WHERE SM.SubmissionID = @SubmissionID    
      AND RM.ClientID=@ClientID    
      
      SELECT ResumeID,    
                            CandidateID,    
                            [FileName]    
                     FROM [dbo].SubmissionResume WITH (NOLOCK)    
                     WHERE CandidateID = @CandidateID;    
                     
    
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

