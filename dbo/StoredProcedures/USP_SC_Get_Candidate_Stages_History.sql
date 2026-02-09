


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


CREATE PROCEDURE [USP_SC_Get_Candidate_Stages_History]
/*
Author		:	Haresh Kyada
Created date:	26 JUL 2022
Description	:	Candidate stages communication				
Parameters	:	EXEC [dbo].[Usp_SC_Get_Candidate_Stages_History] 
				@CandidateID  = 2555
				,@RequirementID=0
				,@ClientID=110
				,@CompanyID =1
*/

@CandidateID INT =0
,@RequirementID INT=0
,@ClientID INT=0
,@CompanyID INT = 0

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
		
SELECT * 
	INTO #tmpMultipleSelection
	FROM (
		SELECT ms.MultipleSelectionID
			,ms.ActionTaken
			,s.RequirementID
			,s.CandidateID
			,RM.RequirementCode
			,am.ActionName
			,ms.UserID
			,um.DisplayUserName
			,ms.ActionTakenDate
			,ms.SelectionID			
			FROM MultipleSelection ms WITh(NOLOCK)
			INNER JOIN Selection s WITh(NOLOCK) 
				ON s.SelectionID=ms.SelectionID
			INNER JOIN RequirementMaster RM WITh(NOLOCK) 
				ON rm.RequirementID=s.RequirementID
			INNER JOIN ActionMaster AM WITh(NOLOCK) 
				ON am.ActionID=ms.ActionTaken
			INNER JOIN UserMaster um WITh(NOLOCK) 
				ON um.UserID=ms.UserID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
				ON JTM.JobTitleID = RM.JobTitleID
		WHERE S.CandidateID=@CandidateID
		AND S.RequirementID=@RequirementID
		-- AND RM.ClientID=@ClientID
		 AND MS.ActionTaken IN (1,2)
		UNION ALL 
		SELECT 
			0 AS MultipleSelectionID
			,0 AS ActionTaken
			,Match.RequirementID
			,Match.CandidateID
			,RM.RequirementCode
			,ReviewStage='Macth by TalentArbor AI'
			,Match.UserID
			,DisplayUserName='TalentArbor AI'
			,ActionTakenDate=Match.CreatedDate 
			,0 AS SelectionID 
			FROM ResumeMatch Match WITH(NOLOCK)
			INNER JOIN RequirementMaster RM WITh(NOLOCK) 
				ON rm.RequirementID=Match.RequirementID 
			INNER JOIN vw_CandidateBasicDetail  CM 
				ON cm.CandidateID=Match.CandidateID
			INNER JOIN UserMaster um WITh(NOLOCK) 
				ON um.UserID=Match.UserID
			WHERE Match.CandidateID=@CandidateID
		    AND Match.RequirementID=@RequirementID
		 AND RM.ClientID=@ClientID
	
	)result

        select * from (
		SELECT '' Comments
			,MS.ActionName CurrentStatus
			,UserID=CASE WHEN MS.UserID IS NULL THEN ms.UserID ELSE MS.UserID END
			,um.DisplayUserName
			,ActionName =CASE WHEN MS.ActionTaken=2 THEN 'Candidate Applied' ELSE MS.ActionName END
			,CASE WHEN ActionTaken = 2 THEN 2 ELSE ms.ActionTaken END AS ActionTaken
			,ms.ActionTakenDate
			,ms.RequirementID
			,ms.CandidateID
			,MultipleSelectionID			
		  FROM #tmpMultipleSelection MS
			LEFT JOIN UserMaster um  WITh(NOLOCK)
				ON um.UserID=ms.UserID
			Union All

			select 
			  jh.Comment AS Comments,
			  jh.CurrentStage AS CurrentStatus,
			  jh.UserID,
			  um.DisplayUserName,
			  jh.CurrentStage AS ActionName,
			  MS.ActionTaken,
			  jh.CreatedDate AS ActionTakenDate,
			  s.RequirementID,
			  s.CandidateID,
			  MS.MultipleSelectionID	
			 from JobHistoryOverview jh
			 LEFT JOIN UserMaster um  WITh(NOLOCK)
			 ON um.UserID=jh.UserID
			 Inner join MultipleSelection MS  WITh(NOLOCK) 
			 ON jh.MultipleSelectionID=MS.MultipleSelectionID
			 Inner join Selection S  WITh(NOLOCK) 
			 ON Ms.SelectionID=S.SelectionID
			 Inner join RequirementMaster RM  WITh(NOLOCK) 
			 ON S.RequirementID = RM.RequirementID
			 	WHERE S.CandidateID=@CandidateID
		    AND S.RequirementID=@RequirementID
		   AND RM.ClientID=@ClientID	
				
				) result 
			ORDER BY CandidateID, ActionTaken ASC ,ActionTakenDate desc	

        DROP TABLE #tmpMultipleSelection
	--SELECT * 
	--INTO #tmpMultipleSelection
	--FROM (
	--	SELECT ms.MultipleSelectionID
	--		,ms.ActionTaken
	--		,s.RequirementID
	--		,s.CandidateID
	--		,RM.RequirementCode
	--		,am.ActionName
	--		,ms.UserID
	--		,um.DisplayUserName
	--		,ms.ActionTakenDate
	--		,ms.SelectionID			
	--		FROM MultipleSelection ms WITh(NOLOCK)
	--		INNER JOIN Selection s WITh(NOLOCK) 
	--			ON s.SelectionID=ms.SelectionID
	--		INNER JOIN RequirementMaster RM WITh(NOLOCK) 
	--			ON rm.RequirementID=s.RequirementID
	--		INNER JOIN ActionMaster AM WITh(NOLOCK) 
	--			ON am.ActionID=ms.ActionTaken
	--		INNER JOIN UserMaster um WITh(NOLOCK) 
	--			ON um.UserID=ms.UserID
	--		INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
	--			ON JTM.JobTitleID = RM.JobTitleID
	--	WHERE S.CandidateID=@CandidateID
	--	 AND S.RequirementID=@RequirementID
	--	 AND RM.ClientID=@ClientID
	--	UNION ALL 
	--	SELECT 
	--		0 AS MultipleSelectionID
	--		,0 AS ActionTaken
	--		,Match.RequirementID
	--		,Match.CandidateID
	--		,RM.RequirementCode
	--		,ReviewStage='Macth by TalentArbor AI'
	--		,Match.UserID
	--		,DisplayUserName='TalentArbor AI'
	--		,ActionTakenDate=Match.CreatedDate 
	--		,0 AS SelectionID 
	--		FROM ResumeMatch Match WITH(NOLOCK)
	--		INNER JOIN RequirementMaster RM WITh(NOLOCK) 
	--			ON rm.RequirementID=Match.RequirementID 
	--		INNER JOIN vw_CandidateBasicDetail  CM 
	--			ON cm.CandidateID=Match.CandidateID
	--		INNER JOIN UserMaster um WITh(NOLOCK) 
	--			ON um.UserID=Match.UserID
	--		WHERE Match.CandidateID=@CandidateID
	--	 AND Match.RequirementID=@RequirementID
	--	 AND RM.ClientID=@ClientID
	--)result
	
 --   SELECT * INTO #tmpResult FROM(
		
	--	SELECT sc.SubmissionComment  AS Comments
	--			, 'Pending Action'AS  CurrentStatus
	--			,tt.MultipleSelectionID
	--			,NULL as UserID				
	--		FROM SubmissionMaster SM  WITh(NOLOCK)
	--		LEFT JOIN SubmissionComment SC  WITh(NOLOCK)
	--			ON sm.SubmissionID=sc.SubmissionID	
	--		INNER JOIN  SubmissionTXN ST  WITh(NOLOCK)
	--			ON st.SubmissionID=sm.SubmissionID	 
	--		INNER JOIN #tmpMultipleSelection tt 
	--			ON tt.MultipleSelectionID=st.MultipleSelectionID
	--		WHERE tt.ActionTaken=3 and SM.SubmissionStatus = 1 --AND INS.ResumeStatus<>4			
	--		UNION ALL
			
	--		SELECT sc.SubmissionComment  AS Comments,
	--			 'Submitted'  AS  CurrentStatus
	--			,tt.MultipleSelectionID
	--			,NULL as UserID				
	--		FROM SubmissionMaster SM  WITh(NOLOCK)
	--		LEFT JOIN SubmissionComment SC  WITh(NOLOCK)
	--			ON sm.SubmissionID=sc.SubmissionID	
	--		INNER JOIN  SubmissionTXN ST  WITh(NOLOCK)
	--			ON st.SubmissionID=sm.SubmissionID	 
	--		INNER JOIN #tmpMultipleSelection tt 
	--			ON tt.MultipleSelectionID=st.MultipleSelectionID
			
	--		WHERE tt.ActionTaken=3 AND SM.SubmissionStatus = 2 --AND INS.ResumeStatus<>4			
	
	--	UNION ALL
	--		SELECT SM.ShortlistedStatusComment
	--			,CASE WHEN SM.ShortlistedStatus=0 THEN 'Pending'
	--				WHEN ShortlistedStatus=1 THEN 'Rejected'
	--				WHEN ShortlistedStatus=2 THEN 'Interview Received'
	--				WHEN ShortlistedStatus=3 THEN 'Declined'
	--			END  AS CurrentStatus,
	--			tt.MultipleSelectionID
	--			,NULL AS UserID
	--		FROM ShortlistedMaster SM WITh(NOLOCK) 
	--		INNER JOIN #tmpMultipleSelection tt 
	--			ON tt.MultipleSelectionID=SM.MultipleSelectionID
	--		AND tt.ActionTaken=4

	--	UNION ALL
	--		SELECT ID.Notes
	--		,IRM.InterviewResultText
	--		,tt.MultipleSelectionID 
	--		,ID.UserID
	--		FROM InterviewDetail ID 
	--		INNER JOIN InterviewMaster IM WITh(NOLOCK)  
	--			ON IM.InterviewID=ID.InterviewID
	--		INNER JOIN InterviewTXN iTxn WITh(NOLOCK) 
	--			ON iTxn.InterviewID=IM.InterviewID
	--		INNER JOIN InterviewResultMaster IRM WITh(NOLOCK) 
	--			ON IRM.InterviewResultID=ID.InterviewResultID
	--		INNER JOIN #tmpMultipleSelection tt 
	--			ON tt.MultipleSelectionID=iTxn.MultipleSelectionID
	--		AND tt.ActionTaken=5
	--	UNION ALL
	--		SELECT ORM.OfferReceivedComment
	--		,'' AS  CurrentStatus
	--		,tt.MultipleSelectionID
	--		,NULL AS UserID 
	--		FROM OfferReceivedMaster ORM WITh(NOLOCK) 
	--		INNER JOIN OfferReceivedTXN oTxn WITh(NOLOCK) 
	--			ON oTxn.OfferReceivedID=ORM.OfferReceivedID
	--		INNER JOIN #tmpMultipleSelection tt 
	--			ON tt.MultipleSelectionID=oTxn.MultipleSelectionID
	--		AND tt.ActionTaken=6
	--	UNION ALL
	--		SELECT OAM.Comment
	--		,HSM.HiringStatusText
	--		,tt.MultipleSelectionID
	--		,OAM.CreatedBy 
	--		FROM 
	--		OfferAcceptedMaster OAM WITh(NOLOCK) 			
	--		INNER JOIN OfferAcceptedTXN oTxn WITh(NOLOCK) 
	--			ON oTxn.OfferAcceptedID=OAM.OfferAcceptedID
	--		INNER JOIN HiringStatusMaster HSM WITh(NOLOCK) 
	--			ON hsm.HiringStatusID=OAM.HiringStatusID
	--		INNER JOIN #tmpMultipleSelection tt 
	--			ON tt.MultipleSelectionID=oTxn.MultipleSelectionID
	--		AND tt.ActionTaken=7

	--	UNION ALL
	--		SELECT NSM.NotSubmittedComment
	--		,'' AS CurrentStatus
	--		,tt.MultipleSelectionID
	--		,NULL AS UserID 
	--		FROM NotSubmittedMaster NSM WITh(NOLOCK) 
	--		INNER JOIN #tmpMultipleSelection tt 
	--			ON tt.MultipleSelectionID=NSM.MultipleSelectionID
	--		AND tt.ActionTaken=8
	--	UNION ALL
	--		SELECT RM.RejectedComment
	--		,am.ActionName
	--		,tt.MultipleSelectionID
	--		,NULL AS UserID 
	--		FROM RejectedMaster RM WITh(NOLOCK) 
	--		INNER JOIN ActionMaster AM WITh(NOLOCK) 
	--			ON am.ActionID=rm.RejectedFromAction
	--		INNER JOIN #tmpMultipleSelection tt 
	--			ON tt.MultipleSelectionID=RM.MultipleSelectionID
	--		AND tt.ActionTaken=9
	--	UNION ALL
	--		SELECT WM.WithdrawComment
	--		,'' AS  ActionName
	--		,tt.MultipleSelectionID
	--		,NULL AS UserID 
	--		FROM WithdrawMaster WM  WITh(NOLOCK)
	--		INNER JOIN #tmpMultipleSelection tt 
	--			ON tt.MultipleSelectionID=WM.MultipleSelectionID
	--		AND tt.ActionTaken=10
		
	--	--TERMINATED 
	--	UNION ALL
	--		SELECT EPSD.ProjectStatusComment
	--		,'Terminated' AS  CurrentStatus
	--		,tt.MultipleSelectionID
	--		,E.CreatedBy AS UserID 					
	--		FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
	--			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
	--				ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
	--			INNER JOIN #tmpMultipleSelection tt 
	--				ON tt.MultipleSelectionID=oTxn.MultipleSelectionID
	--			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)		
	--				ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
	--			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	
	--				ON HSM.HiringStatusID=OAM.HiringStatusID
	--			LEFT JOIN Employment E WITH (NOLOCK) 
	--				ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID
	--			INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
	--				ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
	--			LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
	--				ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID						
	--		WHERE EPSD.EmploymentProjectStatusMasterID in (8)
	--	)AS tmp

 --    SELECT TR.Comments
	--		,CASE WHEN tr.CurrentStatus IS NULL OR tr.CurrentStatus = '' 
	--			THEN MS.ActionName ELSE 
	--				tr.CurrentStatus 
	--			END CurrentStatus
	--		,UserID=CASE WHEN tr.UserID IS NULL THEN ms.UserID ELSE tr.UserID END
	--		,um.DisplayUserName
	--		,ActionName =CASE WHEN MS.ActionTaken=2 THEN 'Candidate Applied' ELSE MS.ActionName END
	--		,CASE WHEN CurrentStatus = 'Pending Action' THEN 2 ELSE ms.ActionTaken END AS ActionTaken
	--		,ms.ActionTakenDate
	--		,ms.RequirementID
	--		,ms.CandidateID
	--		,tr.MultipleSelectionID			
	--	 FROM #tmpResult TR
	--		INNER JOIN #tmpMultipleSelection MS 
	--			ON MS.MultipleSelectionID=TR.MultipleSelectionID
	--		LEFT JOIN UserMaster um  WITh(NOLOCK)
	--			ON um.UserID=ISNULL(tr.UserID,ms.UserID)
	--		ORDER BY CandidateID, ActionTaken ASC ,ActionTakenDate desc	
	--		DROP TABLE #tmpResult
	--		DROP TABLE #tmpMultipleSelection
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

