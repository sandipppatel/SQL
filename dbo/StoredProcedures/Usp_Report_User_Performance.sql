
CREATE PROCEDURE [Usp_Report_User_Performance]
	/*
	Author: Sandip Patel
	Created On : 29-08-2015
	Decription : Summary Report of TR Performance detials. (FOR EXE: ONE USER (TR/TL) CAN SUBMITE A CANDIDATE ON SUBMISSION STAGE THEN THIS CANDIDATE IS MOVED ANY STAGES BY ANOTHER USER. BUT IN THIS REPORT THIS CANDIDATE IS CONSIDERED FOR SUBMITTED USER ONLY AFTER SUBMISSION STAGES.)
					Change-26/8-Nikita-Updated All Counts
	Parameters : Exec Usp_Report_User_Performance   1, 20,1, '2017-06-05 00:00:00'  , '2017-06-10 00:00:00', 308,0
DECLARE 
--    */
	@PageNo INT = 1
	,@PageSize INT = 20
	,@Active BIT = 1
	,@StartDate DATETIME =   NULL ---'2017-06-05'
	,@EndDate DATETIME =  NULL --- '2017-06-10'
	,@UserID INT = 0
	,@IsTRRole BIT = 0
 AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		SET NOCOUNT ON;

		IF @PageSize IS NULL
		BEGIN
			SET @PageSize = 10
		END

		IF @UserID IS NULL
		BEGIN
			SET @UserID = 0
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 365, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;

	     IF @EndDate IS NOT NULL 
		BEGIN
		  --SET @EndDate = DATEADD(HH, 24, @EndDate); -- This query adds a day and giving additional day records.
		  SET @EndDate = DATEADD(ms, -3, DATEADD(HH, 24, @EndDate)) --This query adds a day and then minus 3 ms.
          END;
		  --Sweta Rana -- Number of working days between startdate and enddate
		DECLARE @NumberOfDays INT=0
		SET @NumberOfDays = dbo.UDF_GetWorkDaysRemoveWeekend (@StartDate,@EndDate)

	  ; WITH USERPERF
	  AS (
		SELECT 
		  CASE WHEN @UserID > 0 THEN 
			  CASE WHEN TLUM.UserID = @UserID AND EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = @UserID AND RoleID in(14,28)) 
				    THEN TLUM.UserID
				WHEN TLUM.UserID <> @UserID AND EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = @UserID AND RoleID = 8)    
				   THEN TLUM.UserID
				 WHEN TLUM.UserID <> @UserID AND EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = @UserID AND RoleID = 14)    
				   THEN UM.UserID
				     END   
			 ELSE 
				CASE WHEN EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = UM.UserID AND RoleID = 14) 
					   THEN UM.UserID 
					WHEN EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = UM.UserID AND RoleID = 8) 
					   THEN TLUM.UserID
					END
				END	AS  TLUserID
					
			,
			CASE WHEN @UserID > 0 THEN 
				CASE WHEN TLUM.UserID = @UserID AND EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = @UserID AND RoleID in(14,28)) 
					   THEN TLUM.DisplayUserName
				    WHEN TLUM.UserID <> @UserID AND EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = @UserID AND RoleID = 8)    
					  THEN TLUM.DisplayUserName
					WHEN TLUM.UserID <> @UserID AND EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = @UserID AND RoleID = 14)    
					  THEN UM.DisplayUserName
				     END 
				ELSE 
				    	CASE WHEN EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = UM.UserID AND RoleID = 14) 
					   THEN UM.DisplayUserName 
					WHEN EXISTS (SELECT 1 FROM UserMaster WHERE USERID  = UM.UserID AND RoleID = 8) 
					   THEN ISNULL(TLUM.DisplayUserName,'--')   	
					END
				END AS TLName
			,UM.UserID
			,UM.DisplayUserName   AS DisplayUserName
			,AssignRequirement = ISNULL((
					SELECT COUNT(DISTINCT ETC.RequirementID)
					FROM EmailToCandidate ETC WITH (NOLOCK)
					WHERE ETC.RequirementID IS NOT NULL
						AND ETC.UserID = UM.UserID
						AND ETC.EmailSentDate BETWEEN @StartDate
							AND @EndDate
					), 0)
			--,AssignRequirement = ISNULL((
			--		SELECT COUNT(*) AS ActualAssign
			--		FROM RequirementAssignTxn RAT WITH (NOLOCK)
			--		WHERE RAT.UserID = UM.UserID
			--			AND RAT.RequirementAssignDate BETWEEN @StartDate
			--				AND @EndDate
			--		), 0)
			,TotalSubmissions = ISNULL((
					SELECT COUNT(MS.ActionTaken) AS Submitted
					FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					WHERE MS.UserID = UM.UserID
						AND MS.ActionTakenDate BETWEEN @StartDate
							AND @EndDate
						AND SM.SubmissionStatus = 2
						AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
					), 0)
			--,Rejected = ISNULL((
			--		SELECT COUNT(MS.ActionTaken) AS Rejected
			--		FROM MultipleSelection MS WITH (NOLOCK)
			--		WHERE MS.UserID = UM.UserID
			--			AND MS.ActionTakenDate BETWEEN @StartDate
			--				AND @EndDate
			--			AND ActionTaken = 9
			--		), 0)
			 ,Rejected = ISNULL((
					SELECT COUNT(MS.ActionTaken)
					FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN (
						SELECT Ms.SelectionID AS SelectionID
						FROM MultipleSelection MS WITH (NOLOCK)
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
						WHERE MS.ActionTakenDate BETWEEN @StartDate
							AND @EndDate
							AND ActionTaken = 9
							AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
						) short ON short.SelectionID = ms.SelectionID
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					WHERE MS.UserID = UM.UserID
						AND ActionTaken = 3
						AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
					), 0)

			--,ActualInterview = ISNULL((
			--		SELECT COUNT(MS.ActionTaken) AS Interview
			--		FROM MultipleSelection MS WITH (NOLOCK)
			--		WHERE MS.UserID = UM.UserID
			--			AND MS.ActionTakenDate BETWEEN @StartDate
			--				AND @EndDate
			--			AND ActionTaken = 5
			--		), 0)
			,Shortlisted = ISNULL((
					SELECT COUNT(MS.ActionTaken)
					FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN (
						SELECT Ms.SelectionID AS SelectionID
						FROM MultipleSelection MS WITH (NOLOCK)
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
						WHERE ActionTaken = 4
						AND MS.ActionTakenDate BETWEEN @StartDate
							AND @EndDate
							AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
						) short ON short.SelectionID = ms.SelectionID
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					WHERE MS.UserID = UM.UserID
						AND ActionTaken = 3
						AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
					), 0)
			--,Interview = isnull((Select COUNT(1) from SingleSelection S WITH(NOLOCK) 
			--			--Changes Add Multipleselection Table by sandip patel
			--				INNER JOIN MultipleSelection MS WITH (NOLOCK) on S.SelectionID = Ms.SelectionID 
			--			Where S.SelectionID in 
			--			(
			--			SELECT Ms.SelectionID 
			--			FROM MultipleSelection MS WITH (NOLOCK)
			--				LEFT JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
			--				LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
			--				INNER JOIN SingleSelection SS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID
			--				WHERE --MS.UserID = UM.UserID  ----------Commented by Sandip Patel
			--					--Commented by Nehal
			--					--AND MS.ActionTakenDate BETWEEN @StartDate								
			--					--AND IM.InterviewDateTime BETWEEN @StartDate
			--					--AND @EndDate
			--					--AND 
			--					CAST( IM.InterviewDateTime AS DATE)
			--					BETWEEN  CAST(ISNULL(@StartDate, IM.InterviewDateTime) AS DATE)
			--						AND CAST(ISNULL(@EndDate, IM.InterviewDateTime) AS DATE)
			--					AND ActionTaken = 5
			--					AND SS.ActionID not in (8,9,10)
			--			)
			--			--Changes by sandip patel
			--			AND MS.ActionTaken = 3
			--			AND MS.UserID = UM.UserID
			--			), 0)
			,Interview = isnull((
					SELECT Count(0)
					FROM MultipleSelection ms WITH (NOLOCK)
					INNER JOIN (
						SELECT Ms.SelectionID AS SelectionID
						FROM MultipleSelection MS WITH (NOLOCK)
						INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
						INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
						WHERE 
						  IM.InterviewDateTime BETWEEN @StartDate
								AND @EndDate
							AND 
							ActionTaken = 5
							AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
						) interview ON interview.SelectionID = ms.SelectionID
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					WHERE ms.UserID = UM.UserID
						AND ActionTaken = 3
						AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
					), 0)
			,ActualRequirementAssign = ISNULL((
					SELECT COUNT(*) AS ActualAssign
					FROM RequirementAssignTxn RAT WITH (NOLOCK)
					WHERE RAT.UserID = UM.UserID
						AND rat.IsRequirementAssignedActive = 1
						AND RAT.RequirementAssignDate BETWEEN @StartDate
							AND @EndDate
					), 0)
			--,PlacementsNew = (
			--	SELECT Count(1)
			--	FROM (
			--		SELECT S.SelectionID AS a
			--		FROM dbo.Selection AS S WITH (NOLOCK)
			--		INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			--		INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			--		INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
			--		INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
			--		LEFT JOIN (
			--			SELECT MS1.UserID
			--				,MS1.SelectionID
			--			FROM MultipleSelection MS1 WITH (NOLOCK)
			--			WHERE MS1.ActionTaken = 3
			--			) UMst ON UMst.SelectionID = S.SelectionID
			--		LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			--		LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			--		LEFT OUTER JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			--		WHERE SS.ActionID = 7
			--			AND Ms.actionTaken = 7
			--			AND OAM.HiringStatusID = 2
						--AND OAM.CreatedDate BETWEEN @StartDate
						--	AND @EndDate
						--AND EPSD.EmploymentProjectStatusMasterID IN (
						--	1
						--	,3
						--	)
					
					--UNION
					
					--SELECT S.SelectionID AS a
					--FROM dbo.Selection AS S WITH (NOLOCK)
					--INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					--INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					--INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					--INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					--LEFT JOIN (
					--	SELECT MS1.UserID
					--		,MS1.SelectionID
					--	FROM MultipleSelection MS1 WITH (NOLOCK)
					--	WHERE MS1.ActionTaken = 3
					--	) UMst ON UMst.SelectionID = S.SelectionID
					--WHERE SS.ActionID = 7
					--	AND Ms.actionTaken = 7
					--	AND OAM.HiringStatusID = 1
					--	AND CAST(OAM.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
					--		AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)
					--	AND Umst.UserID = Um.UserID
				--	) AS xx
				--)


			,Placements =isNull( (SELECT Count(s.SelectionID)
					FROM dbo.Selection AS S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					LEFT JOIN (
						SELECT MS1.UserID
							,MS1.SelectionID
						FROM MultipleSelection MS1 WITH (NOLOCK)
						WHERE MS1.ActionTaken = 3
						) UMst ON UMst.SelectionID = S.SelectionID
					LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
					LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					LEFT OUTER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					WHERE SS.ActionID = 7
						AND Ms.ActionTaken = 7
						AND OAM.HiringStatusID = 2 
						--AND OAM.CreatedDate BETWEEN @StartDate AND @EndDate
						--AND ((OAM.HiringStatusID=2 and EPSD.EmploymentProjectStatusMasterID IN (1,3))
						--		OR
						--		OAM.HiringStatusID=1)
						AND CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
											BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
												AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
						AND Umst.UserID = Um.UserID
						AND S.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
						),0)
			,Backouts = ISNULL((
					SELECT COUNT(MS.MultipleSelectionID) AS Placements
					FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					LEFT JOIN (
						SELECT MS1.UserID
							,MS1.SelectionID
						FROM MultipleSelection MS1 WITH (NOLOCK)
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS1.SelectionID
						WHERE MS1.ActionTaken = 3
						AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
						) UMst ON UMst.SelectionID = MS.SelectionID
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					WHERE UMst.UserID = UM.UserID
						AND OAM.CreatedDate BETWEEN @StartDate
							AND @EndDate
						AND ActionTaken = 7
						AND HiringStatusID = 3 -- Status : Terminated and/or Not Hired at Offer Accepted stage
						AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
					), 0)
			,Emails = ISNULL((
					SELECT COUNT(1) AS Emails
					FROM EmailToCandidate etc WITH (NOLOCK)
					INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID
					WHERE ETC.UserID = UM.UserID
						AND RequirementID IS NOT NULL
						AND ETC.EmailSentDate BETWEEN @StartDate
							AND @EndDate
					), 0)
			,Calls = ISNULL((
					SELECT COUNT(1) AS Calls
					FROM CallConversation CC WITH (NOLOCK)
					INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID
					WHERE CCCT.UserID = UM.UserID
						AND CandidateCallConversationDate BETWEEN @StartDate
							AND @EndDate
							AND CCCT.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
					), 0)
			,SubmissionComment = ISNULL((
					SELECT COUNT(1)
					FROM IntensityDetailSelection IDS WITH (NOLOCK)
					WHERE IDS.UserID = UM.UserID
						AND IDS.CommentDate BETWEEN @StartDate
							AND @EndDate
					), 0)
			,DateOfJoining = (
				SELECT TOP 1 UserActiveFromDate
				FROM UserActiveFrom UAF WITH (NOLOCK)
				WHERE UAF.UserID = UM.UserID
				)
			,Location = ( 
				SELECT LM.LocationName 
				FROM LocationMaster LM 
				WITH(NOLOCK) 
				WHERE LM.LocationID = UM.LocationID
				)
		,SubmissionsGoalCount = (CAST( ISNULL((
					SELECT (CASE WHEN UM.RoleID=14 THEN COUNT(1) * 2 * @NumberOfDays -- KPI Counts(Overallperformace report)
							WHEN UM.RoleID=8 THEN COUNT(1) * 1.6 * @NumberOfDays -- KPI Counts(Overallperformace report)
							END)
							FROM UserMaster U WITH (NOLOCK)
							JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
							WHERE  U.IsActive=1 AND U.UserID=UM.UserID
							),0) AS NUMERIC))
		,InterviewsGoalCount = (CAST( ISNULL((
					SELECT (CASE WHEN UM.RoleID=14 THEN ((COUNT(1) * 2 * @NumberOfDays)*20)/100 -- KPI Counts(Overallperformace report)
							WHEN UM.RoleID=8 THEN ((COUNT(1) * 1.6 * @NumberOfDays)*20)/100  -- KPI Counts(Overallperformace report)
							END)
							FROM UserMaster U WITH (NOLOCK)
							JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
							WHERE  U.IsActive=1 AND U.UserID=UM.UserID
							),0) AS NUMERIC))
		,StartsGoalCount = (CAST( ISNULL((
					SELECT (CASE WHEN UM.RoleID=14 THEN ((COUNT(1) * 2 * @NumberOfDays)*5)/100 -- KPI Counts(Overallperformace report)
							WHEN UM.RoleID=8 THEN ((COUNT(1) * 1.6 * @NumberOfDays)*5)/100  -- KPI Counts(Overallperformace report)
							END)
							FROM UserMaster U WITH (NOLOCK)
							JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
							WHERE  U.IsActive=1 AND U.UserID=UM.UserID
							),0) AS NUMERIC))
			
		FROM UserMaster UM WITH (NOLOCK)
		  LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = UM.UserID
		  LEFT JOIN UserMaster TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID

		WHERE ((@Active = 1 AND UM.IsActive = 1) OR (@Active = 0 AND 1 = 1))
			--AND (((@UserID <> 0 AND @UserID IS NOT NULL) AND um.UserID = @UserID ) 
			--	    OR ((@UserID = 0 OR @UserID IS NULL) AND 1 = 1))
			AND UM.RoleID IN (8,14,28)
			--AND (
			--	(
			--		@IsTRRole = 0
			--		AND 1 = 1
			--		AND UM.RoleID IN (
			--			8	 ------- Recruiter
			--			,14	  ------- Team Leader
			--			)
			--		)
			--	OR (
			--		@IsTRRole = 1
			--		AND UM.RoleID IN (8)
			--		)
			--	)
			)
			SELECT *, Count(1) OVER () AS TotalCount,
			(CASE WHEN StartsGoalCount < 1 THEN 1 ELSE StartsGoalCount END) as StartGoalCount,
			(CASE WHEN InterviewsGoalCount < 1 THEN 1 ELSE InterviewsGoalCount END) as InterviewGoalCount,
			(CASE WHEN SubmissionsGoalCount < 1 THEN 1 ELSE SubmissionsGoalCount END) as SubmissionGoalCount
			FROM USERPERF
			 WHERE (((@UserID <> 0 AND @UserID IS NOT NULL) AND (UserID = @UserID OR TLUserID = @UserID)) 
			 	    OR ((@UserID = 0 OR @UserID IS NULL) AND 1 = 1))
		ORDER BY TLName, DisplayUserName OFFSET @firstRecord Rows

		FETCH NEXT @pageSize Rows ONLY
		OPTION (RECOMPILE);

		--================================================
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

