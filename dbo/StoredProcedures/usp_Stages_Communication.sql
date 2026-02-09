


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_Stages_Communication]
/*
Author		:	Haresh 
Created date:	23-03-2018
Description	:	Requirement OR Candidate stages communication				
Parameters	:	EXEC [dbo].[usp_Stages_Communication] 
				@Flag =1, 
				@ID  = 33225
*/
(
@Flag INT = NULL
,@ID INT = NULL
)
AS
BEGIN
	BEGIN TRY
		IF OBJECT_ID('tempdb..#tmpMultipleSelection') IS NOT NULL
			BEGIN 
				DROP TABLE #tmpMultipleSelection
			END 
		IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
			BEGIN 
				DROP TABLE #tmpResult
			END 
			
		SELECT ms.MultipleSelectionID
			,ms.ActionTaken
			,s.RequirementID
			,s.CandidateID
			,RM.RequirementCode
			,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
			,am.ActionName
			,ms.UserID
			,um.DisplayUserName
			,ms.ActionTakenDate
			,JTM.JobTitleText
			INTO #tmpMultipleSelection
			FROM MultipleSelection ms WITh(NOLOCK)
			INNER JOIN Selection s WITh(NOLOCK) 
				ON s.SelectionID=ms.SelectionID
			INNER JOIN RequirementMaster RM WITh(NOLOCK) 
				ON rm.RequirementID=s.RequirementID
			INNER JOIN vw_CandidateBasicDetail  CM 
				ON cm.CandidateID=s.CandidateID
			INNER JOIN ActionMaster AM WITh(NOLOCK) 
				ON am.ActionID=ms.ActionTaken
			INNER JOIN UserMaster um WITh(NOLOCK) 
				ON um.UserID=ms.UserID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
				ON JTM.JobTitleID = RM.JobTitleID
		WHERE ActionTaken>1 
		 AND((@Flag = 1 AND s.CandidateID =@ID) OR
			 (@Flag = 2 AND s.RequirementID=@ID)
		   )

		SELECT * INTO #tmpResult FROM(
			SELECT pm.Comments,'' as CurrentStatus
				,tt.MultipleSelectionID
				,NULL AS UserID 
			FROM ProspectiveMaster PM WITh(NOLOCK)
			INNER JOIN ProspectiveTXN PT WITh(NOLOCK)
				ON pt.ProspectiveID=pm.ProspectiveID
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=pt.MultipleSelectionID
			AND tt.ActionTaken=2	
		UNION ALL
			SELECT sc.SubmissionComment
			,CASE WHEN sm.SubmissionStatus=1 THEN 'Pending' ELSE 'Submitted' END
			,tt.MultipleSelectionID
			,NULL
			FROM SubmissionComment SC  WITh(NOLOCK)
			INNER JOIN SubmissionMaster SM  WITh(NOLOCK)
				ON sm.SubmissionID=sc.SubmissionID	
			INNER JOIN  SubmissionTXN ST  WITh(NOLOCK)
				ON st.SubmissionID=sm.SubmissionID	 
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=st.MultipleSelectionID
			AND tt.ActionTaken=3	
		UNION ALL
			SELECT SM.ShortlistedStatusComment
			,CASE WHEN SM.ShortlistedStatus=0 THEN 'Pending'
				WHEN ShortlistedStatus=1 THEN 'Rejected'
				WHEN ShortlistedStatus=2 THEN 'Interview Received'
				WHEN ShortlistedStatus=3 THEN 'Declined'
			END,tt.MultipleSelectionID,NULL AS UserID
			FROM ShortlistedMaster SM WITh(NOLOCK) 
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=SM.MultipleSelectionID
			AND tt.ActionTaken=4

		UNION ALL
			SELECT ID.Notes,IRM.InterviewResultText,tt.MultipleSelectionID 
			,ID.UserID
			FROM InterviewDetail ID 
			INNER JOIN InterviewMaster IM WITh(NOLOCK)  
				ON IM.InterviewID=ID.InterviewID
			INNER JOIN InterviewTXN iTxn WITh(NOLOCK) 
				ON iTxn.InterviewID=IM.InterviewID
			INNER JOIN InterviewResultMaster IRM WITh(NOLOCK) 
				ON IRM.InterviewResultID=ID.InterviewResultID
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=iTxn.MultipleSelectionID
			AND tt.ActionTaken=5
		UNION ALL
			SELECT ORM.OfferReceivedComment,'',tt.MultipleSelectionID ,NULL AS UserID 
			FROM OfferReceivedMaster ORM WITh(NOLOCK) 
			INNER JOIN OfferReceivedTXN oTxn WITh(NOLOCK) 
				ON oTxn.OfferReceivedID=ORM.OfferReceivedID
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=oTxn.MultipleSelectionID
			AND tt.ActionTaken=6
		UNION ALL
			SELECT OAT.Comments,HSM.HiringStatusText,tt.MultipleSelectionID,OAT.CreatedBy from OfferAcceptedCommentTxn OAT 
			INNER JOIN OfferAcceptedMaster OAM WITh(NOLOCK) 
				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			INNER JOIN OfferAcceptedTXN oTxn WITh(NOLOCK) 
				ON oTxn.OfferAcceptedID=OAM.OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITh(NOLOCK) 
				ON hsm.HiringStatusID=OAM.HiringStatusID
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=oTxn.MultipleSelectionID
			AND tt.ActionTaken=7

		UNION ALL
			SELECT NSM.NotSubmittedComment,'',tt.MultipleSelectionID,NULL AS UserID 
			FROM NotSubmittedMaster NSM WITh(NOLOCK) 
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=NSM.MultipleSelectionID
			AND tt.ActionTaken=8
		UNION ALL
			SELECT RM.RejectedComment,am.ActionName,tt.MultipleSelectionID,NULL AS UserID 
			FROM RejectedMaster RM WITh(NOLOCK) 
			INNER JOIN ActionMaster AM WITh(NOLOCK) 
				ON am.ActionID=rm.RejectedFromAction
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=RM.MultipleSelectionID
			AND tt.ActionTaken=9
		UNION ALL
			SELECT WM.WithdrawComment,'' ,tt.MultipleSelectionID,NULL AS UserID 
			FROM WithdrawMaster WM  WITh(NOLOCK)
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=WM.MultipleSelectionID
			AND tt.ActionTaken=10
		)AS tmp


		SELECT TR.Comments
			,tr.CurrentStatus
			,UserID=CASE WHEN tr.UserID IS NULL THEN ms.UserID ELSE tr.UserID END
			,um.DisplayUserName
			,ms.ActionName
			,ms.ActionTaken
			,ms.ActionTakenDate
			,ms.RequirementCode
			,ms.RequirementID
			,ms.CandidateID
			,ms.CandidateName
			,JobTitleText
		 FROM #tmpResult TR
			INNER JOIN #tmpMultipleSelection MS 
				ON MS.MultipleSelectionID=TR.MultipleSelectionID
			LEFT JOIN UserMaster um  WITh(NOLOCK)
				ON um.UserID=ISNULL(tr.UserID,ms.UserID)
			ORDER BY MS.ActionTaken,ActionTakenDate desc
	
			DROP TABLE #tmpResult
			DROP TABLE #tmpMultipleSelection
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

