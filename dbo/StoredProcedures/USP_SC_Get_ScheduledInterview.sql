
CREATE PROCEDURE [USP_SC_Get_ScheduledInterview]
-- =============================================
/*
Author		 :	Sunil Patel
Created date :	20th May 2022
Description  :	Get Interview Master data
Parameter	 :	EXEC [USP_SC_Get_ScheduledInterview] 17   
*/
-- =============================================
@InterviewID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @CandidateID INT = 0;
		
			SELECT TOP 1
				* INTO #tmp_InterviewDetail
			FROM InterviewDetail WITH (NOLOCK)
			WHERE InterviewID = @InterviewID
			ORDER BY 1 DESC;

			SELECT
				IM.InterviewID
			   ,IM.InterviewAppeal			   
			   ,TID.InterviewDetailID
			   ,IM.InterviewResultID
			   ,IM.InterviewType
			   --,SM.StateName AS STATE			   
			   ,INOT.Notes
			   --,S.CandidateID
			   --,S.RequirementID			   
			   --,S.SelectionID
			   --,RM.ClientID
			   --,MS.MultipleSelectionID
			   --,UM.DisplayUserName AS RCIUserName
			   --,UM.UserEmail AS RCIUserEmail
			   ,TID.VideoUrl AS VideoLink
			   ,ISNULL(TID.TimeZoneId, 15) AS TimeZoneId
			   ,IM.Duration
			   --,ISNULL(TZ.Identifier, 'Eastern Standard Time') AS Identifier
			   --,IM.InterviewStartTime AS InterviewTimeFrom
			   --,IM.InterviewEndTime AS InterviewTimeTo
			--IDT.ManagerPhone
			FROM [dbo].InterviewMaster IM WITH (NOLOCK)
			--INNER JOIN InterviewTXN iTxn WITH (NOLOCK)
			--	ON iTxn.InterviewID = IM.InterviewID
			--INNER JOIN MultipleSelection MS WITH (NOLOCK)
			--	ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
			--INNER JOIN Selection S WITH (NOLOCK)
			--	ON S.SelectionID = MS.SelectionID
			--INNER JOIN RequirementMaster RM WITH (NOLOCK)
			--	ON RM.RequirementID = S.RequirementID 
			
			LEFT OUTER JOIN #tmp_InterviewDetail TID WITH (NOLOCK)
				ON IM.InterviewID = TID.InterviewID
			LEFT OUTER JOIN [dbo].InterviewNotes INOT WITH (NOLOCK)
				ON IM.InterviewID = INOT.InterviewID
			--LEFT OUTER JOIN [dbo].FeedbackFromCandidate FFC WITH (NOLOCK)
			--	ON IM.InterviewID = FFC.InterviewID
			--LEFT OUTER JOIN [dbo].FeedbackFromClient FFCL WITH (NOLOCK)
			--	ON IM.InterviewID = FFCL.InterviewID
			--LEFT OUTER JOIN [dbo].InterviewReferenceDocument IRD WITH (NOLOCK)
			--	ON IM.InterviewID = IRD.InterviewID
			--LEFT OUTER JOIN [dbo].InterviewDressCode IDC WITH (NOLOCK)
			--	ON IM.InterviewID = IDC.InterviewID
			--LEFT OUTER JOIN [dbo].InterviewLocation IL WITH (NOLOCK)
			--	ON IM.InterviewID = IL.InterviewID
			--LEFT OUTER JOIN [dbo].AddressMaster AM WITH (NOLOCK)
			--	ON AM.AddressID = IL.AddressID
			--LEFT OUTER JOIN [dbo].ZIPCodeMaster ZCM WITH (NOLOCK)
			--	ON AM.ZIPCodeID = ZCM.ZIPCodeID
			--LEFT OUTER JOIN [dbo].CityMaster CT WITH (NOLOCK)
			--	ON CT.CityID = ZCM.CityID
			--LEFT OUTER JOIN [dbo].StateMaster SM WITH (NOLOCK)
			--	ON SM.StateID = CT.StateID			
			--LEFT OUTER JOIN InterviewRCIUserTxn IRCIU WITH (NOLOCK)
			--	ON IRCIU.InterviewID = IM.InterviewID
			--LEFT OUTER JOIN UserMAster UM WITH (NOLOCK)
			--	ON IRCIU.UserID = UM.UserID
			--LEFT OUTER JOIN Timezone TZ WITH (NOLOCK) ON TID.TimeZoneId = TZ.Id
			--Client hiring manager master join is remaining
			WHERE IM.InterviewID = @InterviewID;

		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END;

GO

