
CREATE PROCEDURE [Usp_Report_DailyInterview] 
/*
Author		:	Sandip Patel.
Created ON.	:	29/09/2015
Description :	Summery Report of Daily Interview.....
Parameter	:	Test Case 1
		Exec [Usp_Report_DailyInterview]  
				@PageNo  = 1,
				@PageSize  = 10,
				@FilterBy  = 0,
				@UserID  = 15,
				@ClientID = 55,
				@ActionID = 5,
				@StartDate = NULL,
				@EndDate = NULL
				
		Test Case 2		
		Exec [Usp_Report_DailyInterview]  
				@PageNo  = 1,
				@PageSize  = 10,
				@FilterBy  = 2,
				@UserID  = 277,
				@ClientID = null,
				@ActionID = 0,
				@StartDate = '2014/01/01',
				@EndDate = '2014/12/31'
*/
	@PageNo INT = 1
	,@PageSize INT = 20
	,@FilterBy INT = 0
	,@UserID INT = null
	,@ClientID INT = null
	,@ActionID INT = NULL
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 20

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 

		

		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;
		
		Print (@StartDate)
		
		IF @ActionID IS NULL OR @ActionID=0
		BEGIN
			SET @ActionID= 5 -- INTERVIEW Stages
		END;


		
		SELECT ROW_NUMBER() OVER (ORDER BY IM.InterviewID) AS RecordNo,
				IM.InterviewID AS InterviewID
				--,UM.DisplayUserName AS RecruiterName
				,RecruiterName  = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
								INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
								WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3)
				,CM.CandidateID AS CandidateID
				,isnull(CM.FirstName, '') + ' ' + isnull(CM.LastName, '') AS Consultant
				,CltM.ClientName AS ClientName
				,RM.RequirementID AS RequirementID
				,RM.RequirementCode AS RequirementCode
				,JTM.JobTitleText AS JobTitle
				,InterviewType = CASE ID.InterviewType
					WHEN 1
						THEN 'In Person'
					WHEN 2
						THEN 'Telephonic'
					WHEN 3
						THEN 'HireVue'
					WHEN 4
						THEN 'Skype'
					END
				,InterviewResult = CASE IRM.InterviewResultID
					WHEN 1
						THEN 'Pending'
					WHEN 2
						THEN 'Not Attended'
					WHEN 3
						THEN 'Completed'
					WHEN 4
						THEN 'Not Pass Out'
					WHEN 5
						THEN 'Cancelled'
					ELSE 'Not Set'
					END
				,ACuser.DisplayUserName AS AccountManager
				,(
					SELECT isnull(DisplayUserName, '')
					FROM UserMaster WITH(NOLOCK)
					INNER JOIN MultipleSelection DTL  WITH(NOLOCK) ON UserMaster.UserID = DTL.UserID
					WHERE DTL.ActionTaken = 1
						AND UserMaster.RoleID = 10
						AND DTL.SelectionID = S.SelectionID
					) AS SA
				,HiringMGR = STUFF((
						SELECT ',' + b.ClientHiringManagerName
						FROM RequirementHiringManagerTxn a  WITH(NOLOCK)
							,ClientHiringManagerMaster b WITH(NOLOCK)
						WHERE a.RequirementID = RM.RequirementID
							AND a.ClientHiringManagerID = b.ClientHiringManagerID
						FOR XML PATH('')
						), 1, 1, '')
				--,InterviewNotes = STUFF((
				--			SELECT ',' + a.Notes
				--			FROM InterviewNotes a  WITH(NOLOCK)
				--			WHERE a.InterviewID = IM.InterviewID
				--			FOR XML PATH('')
				--			), 1, 1, '')
				,  ID.Notes as InterviewNotes
				,  CandidateFeedback = STUFF((
							SELECT ',' + a.CandidateFeedbackDescription
							FROM FeedbackFromCandidate a  WITH(NOLOCK)
							WHERE a.InterviewID = IM.InterviewID
							FOR XML PATH('')
							), 1, 1, '')
				, ClientFeedback = 	STUFF((
							SELECT ',' + a.ClientFeedbackDescription
							FROM FeedbackFromClient a  WITH(NOLOCK)
							WHERE a.InterviewID = IM.InterviewID
							FOR XML PATH('')
							), 1, 1, '')
				,COUNT(1) over() as TotalCount 
				,Im.InterviewID
				,MS.SelectionID  --Added by Shailesh Desai
				,FORMAT(ID.InterviewDateTime , 'MM/dd/yyyy HH:mm') as 'InterviewDateTime' --Added by Nikita Shah 
			FROM InterviewMaster IM WITH (NOLOCK)
			INNER JOIN InterviewDetail ID WITH (NOLOCK) ON ID.InterviewID = IM.InterviewID 
			INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
			INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
			LEFT OUTER JOIN InterviewResultMaster IRM WITH (NOLOCK) ON IRM.InterviewResultID = ID.InterviewResultID
			LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
			LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RM.RequirementID = RUT.RequirementID
			LEFT OUTER JOIN UserMaster ACuser WITH (NOLOCK) ON ACuser.UserID = RUT.AccountManager
			LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON MS.UserID = UM.UserID
			LEFT OUTER JOIN ClientMaster CltM WITH (NOLOCK) ON RM.ClientID = CltM.ClientID
			LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
			LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID

		  WHERE  SS.ActionID >=  @ActionID AND MS.ActionTaken = @ActionID
							AND SS.ActionID NOT IN (8,9,10)
				and CAST( ID.InterviewDateTime AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate, ID.InterviewDateTime) AS DATE)
									AND CAST(ISNULL(@EndDate, ID.InterviewDateTime) AS DATE)
				-- AND (((@UserID IS NULL OR @UserID = 0)  AND 1=1)
				--   OR ((@UserID IS NOT NULL AND @UserID <> 0) AND Ms.UserID = @UserID ))

				--AND (((@ClientID IS NULL OR @ClientID = 0)  AND 1=1)
				--   OR ((@ClientID IS NOT NULL AND @ClientID <> 0) AND RM.ClientID = @ClientID ))

		ORDER BY IM.InterviewID

		--Offset @firstRecord rows
		--Fetch Next @pageSize rows only OPTION (RECOMPILE);
		

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		IF (@@ERROR <> 0)
			Rollback transaction
		EXEC uspErrorHandling
	END CATCH;
END

GO

