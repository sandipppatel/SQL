


CREATE PROCEDURE [Usp_SC_GetMoveToOfferExtend]
-- ==========================================================================================
-- Author		:Haresh Kyada		
-- Create date	:08 SEPT 2022	
-- Description:	Get detail when move to offer extend
-- EXEC Usp_SC_GetMoveToOfferExtend 10945704

-- Revised History:
--  Name : Sunil Patel
--	Date : 21st Sept 2022
--	DESC : added AccountManagerID column
-- ==========================================================================================
@SelectionID INT=0
AS
BEGIN
        SET NOCOUNT ON;
        BEGIN TRY           
			SELECT RM.RequirementID
				,S.CandidateID
				,S.SelectionID
				,RM.RequirementCode
				,CLM.ClientName
				,MS.ActionTakenDate	
				,UM.UserID			
				,SubmittedBy=UM.DisplayUserName 
				,im.InterviewID
				,irm.InterviewResultText
				,irm.InterviewResultID
				,AD.MainAddress	
				,AD.BaseAddress
				,JTM.JobTitleText
				,InvRating.InterviewRating
				,sTxn.SubmissionID
				,RM.ClientID	
				,CONCAT(CM.FirstName,' ', CM.LastName) CandidateName			
			   ,COUNT(S.SelectionID) OVER () TotalCount
			   ,RR.BillRateFromClient
			   ,RR.PayRateToCandidate
			   ,RR.PayRateTypeID
			   ,RR.PayRateToCandidateCurrencyID
			   ,RM.TentativeDate 
			   ,CAST(dbo.[RemoveNonNumericCharacters](rm.RequirementDuration) AS INT) as WorkDuration
			   ,JT.JobTypeText 
			   ,ROT.DisplayCaption as WorkLocation		
			   ,RST.RequirementHoursPerWeek AS ShiftDuration
			   ,RUT.AccountManager AS AccountManagerID  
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
			LEFT JOIN SubmissionMaster SM WITH(NOLOCK)
				ON sTxn.SubmissionID=SM.SubmissionID
			LEFT JOIN RequirementShiftTimings RST WITH(NOLOCK)
				ON SM.ShiftPreference=RST.REquirementShiftTImingID
			LEFT JOIN (SELECT Avg(convert(int,AnswerText))as InterviewRating,InterviewID FROM InterviewFeedbackTxn iFeed WITH(NOLOCK)
				INNER JOIN InterviewFeedbackMaster IFM WITH(NOLOCK)
					ON IFM.InterviewFeedbackID=iFeed.InterviewFeedbackID
				WHERE IFM.QuestionType=1
				GROUP BY InterviewID) InvRating ON InvRating.InterviewID=IM.InterviewID

			LEFT JOIN RequirementRate RR WITH (NOLOCK) 
				on RR.RequirementID = RM.RequirementID
			LEFT JOIN RemoteOptionTypeMaster ROT WITH (NOLOCK) 
				on ROT.RemoteOptionTypeID = RM.RemoteOptionTypeID
			LEFT JOIN JobTypeMaster JT WITH (NOLOCK) 
				on JT.JobTypeID = RM.JobTypeID
			LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
			WHERE S.SelectionID=@SelectionID			                  
              
	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
    SET NOCOUNT OFF;
END;

GO

