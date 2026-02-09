CREATE PROCEDURE [Beta_Usp_SPBoard_InterviewList]
/*
Author		: Nehal
Created On	: 06/13/2022
Description	: SPBoard Interview details.
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@InterViewResultID INT=0
	,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		CREATE TABLE #AllReqIDs(RequirementID INT);
		INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);

		CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]
				ON #AllReqIDs ([RequirementID]);

		IF @PageSize IS NULL
			BEGIN
				SET @PageSize = 10
			END
		
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 

		 IF(@InterViewResultID IS NULL)
			BEGIN
				SET @InterViewResultID=0
			END
		
		SELECT 
			vwin.RequirementID
			,CMs.ClientName
				,ISNULL(cct.ClientContactName,'--') as ClientContactName
				,ISNULL(cct.ContactNumber,'') as ContactNumber
				,vwin.RequirementCode
				,REQAD.BaseAddress as RequirementLocation				
				,JTM.JobTitleText
				,CM.CandidateID
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName
				,CM.Email
				,CM.Home
				,CM.Mobile
				,CM.Fax
				,CM.Work
				,CM.WorkExt
				,Ad.BaseAddress	as CandidateLocation

				,am.ActionName as CurrentAction
				,CONVERT(VARCHAR(12),vwin.ActionTakenDate,101)as ActionTakenDate
				,UM.DisplayUserName
				,irm.InterviewResultID
				,irm.InterviewResultText
				,ReminderSendDate=CONVERT(VARCHAR(12),IReminder.ReminderSendDate,101)
				,vwin.InterviewID
				,FORMAT(vwin.InterviewTakenDate , 'MM/dd/yyyy HH:mm') as 'InterviewDateTime'
				,COUNT(vwin.MultipleSelectionID) OVER() TotalCount
				,vwin.SelectionID
		FROM [dbo].[VW_Interview] vwin
			LEFT JOIN dbo.InterviewResultMaster AS IRM WITH (NOLOCK) ON IRM.InterviewResultID= vwin.InterviewResultID
			LEFT JOIN (
						SELECT 
							MAX(ReminderSendDate)AS ReminderSendDate,
							IR.InterviewID 
						FROM InterviewReminder IR WITH (NOLOCK) 
						GROUP BY IR.InterviewID
					) AS IReminder ON IReminder.InterviewID = vwin.InterviewID
			INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = vwin.SubmissionByUserID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) ON vwin.CandidateID = CM.CandidateID
			LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwin.RequirementID	
			LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID=RL.AddressID

			INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwin.JobTitleID
			INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = vwin.ClientID 
			LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID = vwin.RequirementID
			LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = RVM.ClientContactTxnID
			INNER JOIN ActionMaster AM WITH (NOLOCK) ON vwin.ActionID = AM.ActionID
			LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID = vwin.RequirementID

			 LEFT JOIN 
			(Select top 1 CCTX1.CandidateID, Ad.BaseAddress  from CandidateContactTxn CCTX1 
				WITH (NOLOCK) LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX1.AddressID
				Order by CandidateContactTxnID desc
			)Ad ON  Ad.CandidateID = CM.CandidateID 

			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwin.RequirementID
		WHERE (
				(
					@InterViewResultID = 0 AND 
					CAST(vwin.ActionTakenDate  AS DATE) BETWEEN CAST( @StartDate  AS DATE)
											AND CAST(@EndDate AS DATE) 
											AND vwin.Statusid not in (5,7,8,10,12,13,14,15)
				)
				 OR 
					(
					@InterViewResultID > 0 AND  
					vwin.InterviewResultID = @InterViewResultID AND CAST(vwin.InterviewTakenDate as DATE) BETWEEN  CAST( @StartDate  AS DATE) AND CAST(@EndDate AS DATE) 
									AND vwin.Statusid not in (5,7,8,10,12,13,14,15)
					)
			)
			ORDER BY vwin.MultipleSelectionID asc

		DROP TABLE #AllReqIDs
		--Offset @firstRecord rows
		--Fetch Next @pageSize rows only option (recompile);		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

