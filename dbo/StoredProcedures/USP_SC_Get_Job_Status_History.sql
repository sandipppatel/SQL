
CREATE PROCEDURE [USP_SC_Get_Job_Status_History]
/*
Author		:	Haresh Kyada
Created date:	26 JUL 2022
Description	:	Candidate stages communication				
Parameters	:	EXEC [dbo].[USP_SC_Get_Job_Status_History] 
				@CandidateID  = 10783
				,@RequirementID=3663
				,@ClientID=3462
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
		 AND RM.ClientID=@ClientID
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
		SELECT MS.ActionName
			,CASE WHEN MS.ActionTaken IS NULL OR MS.ActionTaken = '' 
				THEN MS.ActionName ELSE 
					MS.ActionTaken 
				END CurrentStatus
			,UserID=CASE WHEN MS.UserID IS NULL THEN ms.UserID ELSE MS.UserID END
			,um.DisplayUserName
			,ActionName =CASE WHEN MS.ActionTaken=2 THEN 'Candidate Applied' ELSE MS.ActionName END
			,CASE WHEN ActionTaken = 'Pending Action' THEN 2 ELSE ms.ActionTaken END AS ActionTaken
			,ms.ActionTakenDate
			,ms.RequirementID
			,ms.CandidateID
			,MultipleSelectionID			
		  FROM #tmpMultipleSelection MS
			LEFT JOIN UserMaster um  WITh(NOLOCK)
				ON um.UserID=ms.UserID
			ORDER BY CandidateID, ActionTaken ASC ,ActionTakenDate desc	
			DROP TABLE #tmpMultipleSelection
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

