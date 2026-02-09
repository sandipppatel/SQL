
CREATE PROCEDURE [USP_SC_Get_CandidateRequirement_Stages]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	10th June 2022
-- Description:	Get Candidate Stages History based on requirement
-- EXEC USP_SC_Get_CandidateRequirement_Stages 45355,1077441
-- =============================================
-- Add the parameters for the stored procedure here
(
	@RequirementID INT = 0
	,@CandidateID INT = 0	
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
			--,s.RequirementID
			--,s.CandidateID
			--,RM.RequirementCode
			--,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
			,am.ActionName
			,ms.UserID
			,um.DisplayUserName
			,ms.ActionTakenDate
			--,JTM.JobTitleText
			--,ms.SelectionID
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
		WHERE ActionTaken IN (3,4,5,6,7)
		 AND s.CandidateID =@CandidateID
			AND s.RequirementID =@RequirementID

		
		SELECT * INTO #tmpResult FROM(

		SELECT sc.SubmissionComment  AS Comments
				, 'Pending Action'AS  CurrentStatus
				,tt.MultipleSelectionID
				,NULL as InterviewDetailID
				,NULL as UserID
				,NULL as InterviewDateTime
				,'Review Stage' as Stage				
			FROM SubmissionMaster SM  WITh(NOLOCK)
			LEFT JOIN SubmissionComment SC  WITh(NOLOCK)
				ON sm.SubmissionID=sc.SubmissionID	
			INNER JOIN  SubmissionTXN ST  WITh(NOLOCK)
				ON st.SubmissionID=sm.SubmissionID	 
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=st.MultipleSelectionID
			WHERE tt.ActionTaken=3 and SM.SubmissionStatus = 1 --AND INS.ResumeStatus<>4			
			UNION ALL
			
			SELECT sc.SubmissionComment  AS Comments,
				 'Submitted'  AS  CurrentStatus
				,tt.MultipleSelectionID
				,NULL as InterviewDetailID				
				,NULL as UserID
				,NULL as InterviewDateTime
				,'Review Stage' as Stage				
			FROM SubmissionMaster SM  WITh(NOLOCK)
			LEFT JOIN SubmissionComment SC  WITh(NOLOCK)
				ON sm.SubmissionID=sc.SubmissionID	
			INNER JOIN  SubmissionTXN ST  WITh(NOLOCK)
				ON st.SubmissionID=sm.SubmissionID	 
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=st.MultipleSelectionID
			
			WHERE tt.ActionTaken=3 AND SM.SubmissionStatus = 2 --AND INS.ResumeStatus<>4			
	
		UNION ALL
			SELECT SM.ShortlistedStatusComment
				,CASE WHEN SM.ShortlistedStatus=0 THEN 'Pending'
					WHEN ShortlistedStatus=1 THEN 'Rejected'
					WHEN ShortlistedStatus=2 THEN 'Interview Received'
					WHEN ShortlistedStatus=3 THEN 'Declined'
				END  AS CurrentStatus,
				tt.MultipleSelectionID
				,NULL as InterviewDetailID
				,NULL AS UserID
				,NULL as InterviewDateTime
				,'Review Stage' as Stage
			FROM ShortlistedMaster SM WITh(NOLOCK) 
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=SM.MultipleSelectionID
			AND tt.ActionTaken=4

		UNION ALL
			SELECT ID.Notes
			,IRM.InterviewResultText
			,tt.MultipleSelectionID 
			,ID.InterviewDetailID
			,ID.UserID
			,ID.InterviewDateTime as InterviewDateTime
			,'Interview Stage' as Stage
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
			SELECT ORM.OfferReceivedComment
			,'' AS  CurrentStatus
			,tt.MultipleSelectionID
			,NULL as InterviewDetailID
			,NULL AS UserID
			,NULL as InterviewDateTime
			,'Decision Stage' as Stage 
			FROM OfferReceivedMaster ORM WITh(NOLOCK) 
			INNER JOIN OfferReceivedTXN oTxn WITh(NOLOCK) 
				ON oTxn.OfferReceivedID=ORM.OfferReceivedID
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=oTxn.MultipleSelectionID
			AND tt.ActionTaken=6
		UNION ALL
			SELECT OAM.Comment
			,HSM.HiringStatusText
			,tt.MultipleSelectionID
			,NULL as InterviewDetailID
			,OAM.CreatedBy
			,NULL as InterviewDateTime
			,'Decision Stage' as Stage  
			FROM 
			--OfferAcceptedCommentTxn OAT 
			--INNER JOIN 
			OfferAcceptedMaster OAM WITh(NOLOCK) 
				--ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			INNER JOIN OfferAcceptedTXN oTxn WITh(NOLOCK) 
				ON oTxn.OfferAcceptedID=OAM.OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITh(NOLOCK) 
				ON hsm.HiringStatusID=OAM.HiringStatusID
			INNER JOIN #tmpMultipleSelection tt 
				ON tt.MultipleSelectionID=oTxn.MultipleSelectionID
			AND tt.ActionTaken=7

		--UNION ALL
		--	SELECT NSM.NotSubmittedComment
		--	,'' AS CurrentStatus
		--	,tt.MultipleSelectionID
		--	,NULL AS UserID 
		--	,'Decision Stage' as Stage 
		--	FROM NotSubmittedMaster NSM WITh(NOLOCK) 
		--	INNER JOIN #tmpMultipleSelection tt 
		--		ON tt.MultipleSelectionID=NSM.MultipleSelectionID
		--	AND tt.ActionTaken=8
		--UNION ALL
		--	SELECT RM.RejectedComment
		--	,am.ActionName
		--	,tt.MultipleSelectionID
		--	,NULL AS UserID 
		--	FROM RejectedMaster RM WITh(NOLOCK) 
		--	INNER JOIN ActionMaster AM WITh(NOLOCK) 
		--		ON am.ActionID=rm.RejectedFromAction
		--	INNER JOIN #tmpMultipleSelection tt 
		--		ON tt.MultipleSelectionID=RM.MultipleSelectionID
		--	AND tt.ActionTaken=9
		--UNION ALL
		--	SELECT WM.WithdrawComment
		--	,'' AS  ActionName
		--	,tt.MultipleSelectionID
		--	,NULL AS UserID 
		--	FROM WithdrawMaster WM  WITh(NOLOCK)
		--	INNER JOIN #tmpMultipleSelection tt 
		--		ON tt.MultipleSelectionID=WM.MultipleSelectionID
		--	AND tt.ActionTaken=10
		
		----TERMINATED 
		--UNION ALL
		--	SELECT EPSD.ProjectStatusComment
		--	,'Terminated' AS  CurrentStatus
		--	,tt.MultipleSelectionID
		--	,E.CreatedBy AS UserID 					
		--	FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
		--		INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
		--			ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
		--		INNER JOIN #tmpMultipleSelection tt 
		--			ON tt.MultipleSelectionID=oTxn.MultipleSelectionID
		--		INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)		
		--			ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
		--		INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	
		--			ON HSM.HiringStatusID=OAM.HiringStatusID
		--		LEFT JOIN Employment E WITH (NOLOCK) 
		--			ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID
		--		INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
		--			ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
		--		LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
		--			ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID						
		--	WHERE EPSD.EmploymentProjectStatusMasterID in (8)
		)AS tmp

		
		--SELECT TR.Comments
		--	,CASE WHEN tr.CurrentStatus IS NULL OR tr.CurrentStatus = '' 
		--		THEN MS.ActionName ELSE 
		--			tr.CurrentStatus 
		--		END CurrentStatus
		--	,UserID=CASE WHEN tr.UserID IS NULL THEN ms.UserID ELSE tr.UserID END
		--	,um.DisplayUserName
		--	,MS.ActionName
		--	,CASE WHEN CurrentStatus = 'Pending Action' THEN 2 ELSE ms.ActionTaken END AS ActionTaken
		--	,ms.ActionTakenDate
		--	,TR.Stage
		--	,TR.InterviewDetailID
		--	--,ms.RequirementCode
		--	--,ms.RequirementID
		--	--,ms.CandidateID
		--	--,ms.CandidateName
		--	--,JobTitleText
		--	,tr.MultipleSelectionID
		--	--,ms.MultipleSelectionID
		-- FROM #tmpResult TR
		--	INNER JOIN #tmpMultipleSelection MS 
		--		ON MS.MultipleSelectionID=TR.MultipleSelectionID
		--	LEFT JOIN UserMaster um  WITh(NOLOCK)
		--		ON um.UserID=ISNULL(tr.UserID,ms.UserID)
		--	--GROUP BY TR.Stage
		--	--, TR.Comments
		--	--,TR.CurrentStatus
		--	--,TR.UserID
		--	--,ms.UserID
		--	--,um.DisplayUserName
		--	--,MS.ActionName
		--	--,ms.ActionTaken
		--	--,ms.ActionTakenDate
		--	ORDER BY ActionTaken ASC ,ActionTakenDate desc


			 ;WITH CTE
                  AS (
				  SELECT ROW_NUMBER() OVER(
					PARTITION BY TR.Stage 
					ORDER BY ActionTaken DESC,ActionTakenDate desc,InterviewDetailID desc
					) RN,
						 --TR.Comments
						CASE WHEN tr.CurrentStatus IS NULL OR tr.CurrentStatus = '' 
						THEN MS.ActionName ELSE 
							tr.CurrentStatus 
						END CurrentStatus
						--,UserID=CASE WHEN tr.UserID IS NULL THEN ms.UserID ELSE tr.UserID END
						,um.DisplayUserName
						,MS.ActionName
						,CASE WHEN CurrentStatus = 'Pending Action' THEN 2 ELSE ms.ActionTaken END AS ActionTaken
						,ms.ActionTakenDate
						,TR.InterviewDateTime
						,TR.Stage
							 FROM #tmpResult TR
							INNER JOIN #tmpMultipleSelection MS 
								ON MS.MultipleSelectionID=TR.MultipleSelectionID
							LEFT JOIN UserMaster um  WITh(NOLOCK)
								ON um.UserID=ISNULL(tr.UserID,ms.UserID)
					)

			SELECT CurrentStatus,ActionName,ActionTakenDate,InterviewDateTime,Stage FROM CTE WHERE RN=1
			ORDER BY CASE WHEN CTE.Stage = 'Review Stage' THEN 1
						  WHEN CTE.Stage = 'Interview Stage' THEN 2
						  WHEN CTE.Stage = 'Decision Stage' THEN 3
						 END
						  
			

			--SELECT r.*
			--FROM
			--(
			--	SELECT
			--		r.*,
			--		ROW_NUMBER() OVER(PARTITION BY TR.Stage
			--						  ORDER BY ms.ActionTakenDate DESC) rn
			--	 FROM #tmpResult TR
			--INNER JOIN #tmpMultipleSelection MS 
			--	ON MS.MultipleSelectionID=TR.MultipleSelectionID
			--LEFT JOIN UserMaster um  WITh(NOLOCK)
			--	ON um.UserID=ISNULL(tr.UserID,ms.UserID)
			--) r
			--WHERE r.rn <= 10
			--ORDER BY r.[ActionTakenDate] DESC



	
			DROP TABLE #tmpResult
			DROP TABLE #tmpMultipleSelection
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

