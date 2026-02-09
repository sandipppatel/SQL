

CREATE PROCEDURE [Beta_usp_AdminHeader_1] 

/*
Author		: Nehal.
Created On	: 02/22/2021
Description	: Get detail of Admin Header...
Parameters	: 
Exec [Beta_usp_AdminHeader_1]@CompanyID=1,@Type   = 3,@LocationID   = 1,@StartDate   = '2021-11-01',@EndDate   = '2021-11-30', 
@LogInUserID = 1078, @ClubID = 1
*/
@CompanyID INT  = 0
,@Type INT = 1
,@LocationID INT=0
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@ClientAccountTypeID INT=0
,@LogInUserID INT=0
--Admin/Club parameter
,@ClubID INT=0
,@ClientIDs VARCHAR(2000)=NULL
,@UserIDs VARCHAR(2000)=NULL
,@RoleID INT=0
,@MspMasterID INT=0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID


		SET @EndDate=DATEADD(ms, 86399997,@EndDate)
		
		--DECLARE @SubmissionPerDay INT
		--	,@CallsPerDay INT
		--	,@InterviewPerMonth INT
		--	,@HiresPerMonth INT
		--	,@ResourceWorked INT

		--SELECT @SubmissionPerDay = 
		--			CASE WHEN (@Type = 3) 
		--					THEN   (SUBMISSIONPERDAY * 20)	
		--			ELSE SUBMISSIONPERDAY 
		--			END ,
		--	@CallsPerDay = CallsPerDay, @InterviewPerMonth = InterviewPerMonth
		--	,@HiresPerMonth = HiresPerMonth
		--	,@ResourceWorked = ResourceWorked
		--FROM PerformanceParameter
		--START Admin/Club parameter
		IF @ClubID=0
			BEGIN
				SET @ClubID=NULL
			END

		IF @ClientIDs = '' OR @ClientIDs = '""'
			BEGIN
				SET @ClientIDs = null;
			END
		DECLARE @IsClient INT=0
        IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
		
		IF @UserIDs = ''
			BEGIN
				SET @UserIDs = null;
			END
		DECLARE @UserTemp TABLE (UserID INT );
		IF @UserIDs IS NOT NULL AND @UserIDs <> '' AND @UserIDs <> '""'
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT Data FROM DBO.Split(@UserIDs, ',')							  
            END;
		ELSE IF @RoleID>0
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT DISTINCT UM.UserID
				FROM UserMaster UM WITH (NOLOCK) 
					INNER JOIN RoleMaster RM WITH (NOLOCK) 
						ON RM.RoleID=UM.RoleID
				WHERE UM.CompanyID= @CompanyID
					AND (((@RoleID = 2) AND (UM.RoleID IN (2,21,29,33,34) OR  UM.userID=444)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND UM.RoleID IN (11,12,28,30))--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND UM.RoleID IN (13,14)) -- Team Leader,Assistance Team Lead
					OR ((@RoleID = 10) AND UM.RoleID IN (10,31,32,37)) --Search Associate,Sr. Search Associate,Jr. Search Associate,Search Associate Team Lead
					OR ((@RoleID=8)	AND UM.RoleID in (8,35,36))--Recruiter,Sr. Recruiter,Jr. Recruiter
					)
					AND um.IsActive=1					
			END
		ELSE 
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE IsActive=1	
			END

		IF @MspMasterID=0
			BEGIN
				SET @MspMasterID=NULL
			END
		--END

		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END
		IF @LocationID=0
			BEGIN
				SET @LocationID=1
			END

		-- get requirement ats by client account
		CREATE Table #TempClientAccountRequirment(RequirementID int)
		CREATE Table #UserByLocation(UserID int)

		IF @LocationID = 1
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK)
			END
		ELSE
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE LocationID=@LocationID
			END


		INSERT INTO #TempClientAccountRequirment
				SELECT distinct rm.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
						--For Filters--
					LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
					LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=RM.RequirementID
					LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID=RM.RequirementID
					WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
					AND  ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								--(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
								--		union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
								--		union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
									(select RequirementID FROM RequirementAssignTxn a 
										INNER JOIN @UserTemp amuser ON amuser.UserID= a.UserID
										WHERE a.RequirementID = RM.RequirementID  AND a.IsRequirementAssignedActive=1 and a.UserID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.TeamLead
												WHERE a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.AccountManager
												WHERE a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.SDMID
												WHERE a.RequirementID = RM.RequirementID and a.SDMID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.DSDID
												WHERE a.RequirementID = RM.RequirementID and a.DSDID = @LogInUserID
										)
									)
								))))
							--For Filters--
				AND CM.ClubID=ISNULL(@ClubID, CM.ClubID)
				AND ((@IsClient=0 AND 1 = 1) 
					OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
					)
				AND CLIENT.MSPMasterID=ISNULL(@MSPMasterID,CLIENT.MSPMasterID)
				AND (((@RoleID = 0) AND (1=1)) OR ((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
						OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
						OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
						OR ((@RoleID=8)	AND RAT.UserID IN(SELECT UserID FROM @UserTemp) )
					)


		CREATE NONCLUSTERED INDEX [IX_#TempClientAccountRequirment_ReqID]
				ON #TempClientAccountRequirment ([RequirementID])				

				select count(RequirementID) from #TempClientAccountRequirment

		DECLARE @Assessment INT   ----------- Assessment means Prospective consider in this sp. 
			,@ReadyToSubmit INT
			,@Submission INT
			,@Shortlisted INT
			,@Interview INT
			,@Hired INT
			,@Terminated INT
			,@Calls INT
			,@EmailSent INT
			,@TotalConcluded INT
			,@InProgress INT 
			,@NotHired INT 
			,@HeadCountonBilling INT
			,@InProgressOnBoarding INT
			,@InterviewPending INT
			,@InterviewCompleted INT
			,@RequirementCount INT
			,@FilledPos INT
			,@OpenPos INT
			,@ActiveReqCount int
			,@ActiveFiledPos int
			,@ActiveOpenPos int
			,@ConvertToPermenent INT
			,@Concluded INT
			,@TerminateDueToCovid INT
			,@NotHiredDueToCovid INT
			,@HeadCountonBillingStatic INT
			--addedd new tile
			DECLARE @OpenRequirement INT=0,@ClosedRequirement INT=0,@CancleRequiremnt INT,@PipelinedRequirement INT=0,@TotalCandidateCount INT=0,
			@AverageInterviewToHired DECIMAL(8,2)=0.0,@AverageTimeToHired DECIMAL(8,2)=0.0
			,@RetentionRate DECIMAL(8,2)=0.0,@OverallRetentionRate DECIMAL(8,2)=0.0

			--end of new tile
			SELECT @FilledPos=count(0) FROM Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK)
						ON OTXN.MultipleSelectionID=MS.MultipleSelectionID
					INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK)
						ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID
					INNER JOIN Employment E ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID
					INNER JOIN RequirementMaster RM WITH (NOLOCK)
						ON RM.RequirementID=S.RequirementID
					INNER JOIN #TempClientAccountRequirment TCAR ON TCAR.RequirementID = RM.RequirementID
				WHERE RM.CompanyID=@CompanyID
				--comment by Nehal
				--AND  ((@Inhouse>0 AND 1=1)
				--				OR( @Inhouse=0 AND 
				--				(RM.ClientID<>@InHouseClientID
				--				OR (RM.RequirementID IN (
				--				(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID 
				--					and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.SDMID= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.DSDID= @LogInUserID
				--						)
				--				))))

				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate

		SELECT @ActiveFiledPos=count(0) FROM Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK)
						ON OTXN.MultipleSelectionID=MS.MultipleSelectionID
					INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK)
						ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID
					INNER JOIN Employment E ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID
					INNER JOIN RequirementMaster RM WITH (NOLOCK)
						ON RM.RequirementID=S.RequirementID
					INNER JOIN #TempClientAccountRequirment TCAR ON TCAR.RequirementID = RM.RequirementID
				WHERE RM.CompanyID=@CompanyID
				AND RM.RequirementID IN(
				--select requirementID from CandidateCallConversationTxn cct with(nolock) 
				--	where cct.CandidateCallConversationDate  BETWEEN  @StartDate AND @EndDate
				--union 
					select s.RequirementID from Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					where MS.ActionTakenDate BETWEEN   @StartDate AND @EndDate
				--union select e.RequirementID
				--from EmailToCandidate e with(nolock)
				--where e.EmailSentDate BETWEEN  @StartDate AND @EndDate
				)
				--comment by Nehal
				--AND  ((@Inhouse>0 AND 1=1)
				--				OR( @Inhouse=0 AND 
				--				(RM.ClientID<>@InHouseClientID
				--				OR (RM.RequirementID IN (
				--				(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.SDMID= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.DSDID= @LogInUserID)
				--				))))

		SELECT @RequirementCount = COUNT(RM.RequirementID),@OpenPos=(sum(rm.PositionsOpened)-ISNULL(@FilledPos,0))
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #TempClientAccountRequirment TCAR ON TCAR.RequirementID = RM.RequirementID
				WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				--commented by Nehal
				--AND  ((@Inhouse>0 AND 1=1)
				--				OR( @Inhouse=0 AND 
				--				(RM.ClientID<>@InHouseClientID
				--				OR (RM.RequirementID IN (
				--				(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.SDMID= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.DSDID= @LogInUserID)
				--				))))
		
		

		SELECT  @ActiveReqCount=COUNT(RM.RequirementID),@ActiveOpenPos=(sum(rm.PositionsOpened)-ISNULL(@ActiveFiledPos,0))
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #TempClientAccountRequirment TCAR ON TCAR.RequirementID = RM.RequirementID
				WHERE RM.CompanyID=@CompanyID
				AND RM.RequirementID IN(
				--select requirementID from CandidateCallConversationTxn cct with(nolock) 
				--	where cct.CandidateCallConversationDate  BETWEEN  @StartDate AND @EndDate
				--union 
					select s.RequirementID from Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					where MS.ActionTakenDate BETWEEN   @StartDate AND @EndDate
				--union select e.RequirementID
				--from EmailToCandidate e with(nolock)
				--where e.EmailSentDate BETWEEN  @StartDate AND @EndDate
				)
				--AND  ((@Inhouse>0 AND 1=1)
				--				OR( @Inhouse=0 AND 
				--				(RM.ClientID<>@InHouseClientID
				--				OR (RM.RequirementID IN (
				--				(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.SDMID= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.DSDID= @LogInUserID)
				--				))))
		SELECT @Assessment = COUNT(MS.ActionTaken)
				FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE Ms.CompanyID=@CompanyID
					AND MS.ActionTaken = 2
					AND  MS.ActionTakenDate BETWEEN  @StartDate
					AND @EndDate
					
		SELECT @ReadyToSubmit = COUNT(0)
				FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID				
				WHERE Ms.CompanyID=@CompanyID
					AND (MS.ActionTaken= 3)
					AND (SM.SubmissionStatus = 1)
					AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate
					
		SELECT @Submission =COUNT(0) 
				FROM MultipleSelection AS MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) 
					ON SS.SelectionID = MS.SelectionID
				INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) 
					ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 
					ON SM.SubmissionID = ST.SubmissionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE Ms.CompanyID=@CompanyID 
					AND MS.ActionTaken = 3
					AND SM.SubmissionStatus = 2
					AND SS.ActionID >= 3
					AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate
					
		SELECT @Shortlisted = count(0)
				FROM dbo.Selection AS S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID					
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE Ms.CompanyID=@CompanyID
					AND MS.ActionTaken = 4
					AND SS.ActionID >= 4
					AND (Ss.ActionID NOT IN (8,9,10))
					AND (MS.ActionTaken NOT IN (8,9,10))
					AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate
					
		SELECT @Interview = COUNT(0)
				FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
					INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
					INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID					
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE Ms.CompanyID=@CompanyID
					AND MS.ActionTaken>= 5
					AND (MS.ActionTaken NOT IN (8,9,10))
					AND MS.ActionTakenDate	BETWEEN  @StartDate AND @EndDate
					

		  SELECT @InterviewPending = COUNT(0)
			FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
					INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
					INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE Ms.CompanyID=@CompanyID
					AND MS.ActionTaken>= 5
					AND (MS.ActionTaken NOT IN (8,9,10))
					AND IM.InterviewResultID = 1 ----- Pending
					AND IM.InterviewDateTime BETWEEN  @StartDate AND @EndDate
												 
		  SELECT @InterviewCompleted = COUNT(0)
			FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
					INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
					INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE Ms.CompanyID=@CompanyID
					AND MS.ActionTaken>= 5
					AND (MS.ActionTaken NOT IN (8,9,10))
					AND IM.InterviewResultID = 3 ----- Pending
					AND  IM.InterviewDateTime BETWEEN  @StartDate AND @EndDate
										

		SELECT @Hired = COUNT(0)
				FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
 				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110

		
		
		SELECT @InProgress =  COUNT(1) FROM dbo.Selection AS S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 1
					AND OAM.CreatedDate BETWEEN  @StartDate AND @EndDate							
					
		SELECT @NotHired =  COUNT(1) FROM dbo.Selection AS S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				WHERE SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 3
					AND isnull(oam.ModifiedDate,oam.CreatedDate)
						BETWEEN  @StartDate AND @EndDate							
					
					
			SELECT @NotHiredDueToCovid =  COUNT(1) FROM dbo.Selection AS S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				WHERE SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 3
					and Oam.ReasonForNotHiredID=11
					AND isnull(oam.ModifiedDate,oam.CreatedDate)
						BETWEEN  @StartDate AND @EndDate							
					
					
		
		SELECT @Calls = COUNT(0)
				FROM dbo.CandidateCallConversationTxn  CCT WITH (NOLOCK)
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=CCT.UserID
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=CCT.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE CCT.CompanyID=@CompanyID
					AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate
					
		SELECT @EmailSent =COUNT(temp.EmailToCandidateID)
			from (	
				SELECT  ETC.EmailToCandidateID
				FROM EmailToCandidate ETC WITH (NOLOCK)
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=ETC.UserID
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=ETC.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE ETC.CompanyID=@CompanyID
					AND EmailSentTypeID = 2
					AND EmailSentDate BETWEEN  @StartDate AND @EndDate
				UNION
					SELECT  ETC.EmailToCandidateID
                            FROM ArchiveDBData.Sourcepros.EmailToCandidate ETC WITH (NOLOCK)
                                INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=ETC.UserID
								INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=ETC.RequirementID
								INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
                            WHERE ETC.CompanyID=@CompanyID
					AND EmailSentTypeID = 2
					AND EmailSentDate BETWEEN  @StartDate AND @EndDate
					)as temp
	
	SELECT @Terminated = COUNT(0)
				FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7
				INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID=MS.SelectionID
				INNER JOIN SingleSelection SLS WITH(NOLOCK)	ON SLS.SelectionID=SS.SelectionID
				INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=SS.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)ON RM.RequirementID=SS.RequirementID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID=OAM.HiringStatusID
				INNER JOIN ClientMaster CLI WITH(NOLOCK) ON CLI.ClientID=RM.ClientID
				LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID
				LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
				LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID=RUT.AccountManager
				INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN (			
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd  WITH(NOLOCK)
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1					
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=SS.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=MS.UserID
				WHERE eOTxn.CompanyID=@CompanyID
					AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND CLI.ClientID <> 110
					AND EPSD.EmploymentProjectStatusMasterID = 8
	SELECT  @TotalConcluded = COUNT(1)
			FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7
				INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID=MS.SelectionID
				INNER JOIN SingleSelection SLS WITH(NOLOCK)	ON SLS.SelectionID=SS.SelectionID
				INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=SS.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)ON RM.RequirementID=SS.RequirementID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID=OAM.HiringStatusID
				INNER JOIN ClientMaster CLI WITH(NOLOCK) ON CLI.ClientID=RM.ClientID
				LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID
				LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
				LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID=RUT.AccountManager
				INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN (			
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd  WITH(NOLOCK)
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1					
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=SS.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=MS.UserID
				WHERE eOTxn.CompanyID=@CompanyID
					AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND CLI.ClientID <> 110
		SELECT  @Concluded = COUNT(1)
			FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7
				INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID=MS.SelectionID
				INNER JOIN SingleSelection SLS WITH(NOLOCK)	ON SLS.SelectionID=SS.SelectionID
				INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=SS.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)ON RM.RequirementID=SS.RequirementID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID=OAM.HiringStatusID
				INNER JOIN ClientMaster CLI WITH(NOLOCK) ON CLI.ClientID=RM.ClientID
				LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID
				LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
				LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID=RUT.AccountManager
				INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN (			
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd  WITH(NOLOCK)
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1					
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=SS.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=MS.UserID
				WHERE eOTxn.CompanyID=@CompanyID
					AND EPSD.EmploymentProjectStatusMasterID IN (2,3,4,5,6,7)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND CLI.ClientID <> 110
		 

		 SELECT  @ConvertToPermenent =  COUNT(1)
			FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7
				INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID=MS.SelectionID
				INNER JOIN SingleSelection SLS WITH(NOLOCK)	ON SLS.SelectionID=SS.SelectionID
				INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=SS.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)ON RM.RequirementID=SS.RequirementID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID=OAM.HiringStatusID
				INNER JOIN ClientMaster CLI WITH(NOLOCK) ON CLI.ClientID=RM.ClientID
				LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID
				LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
				LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID=RUT.AccountManager
				INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN (			
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd  WITH(NOLOCK)
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1					
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=SS.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=MS.UserID
				WHERE eOTxn.CompanyID=@CompanyID
					AND EPSD.EmploymentProjectStatusMasterID  in (9)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND CLI.ClientID <> 110
					

		SELECT  @TerminateDueToCovid = COUNT(1)
			FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7
				INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID=MS.SelectionID
				INNER JOIN SingleSelection SLS WITH(NOLOCK)	ON SLS.SelectionID=SS.SelectionID
				INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=SS.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)ON RM.RequirementID=SS.RequirementID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID=OAM.HiringStatusID
				INNER JOIN ClientMaster CLI WITH(NOLOCK) ON CLI.ClientID=RM.ClientID
				LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID
				LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
				LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID=RUT.AccountManager
				INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN (			
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd  WITH(NOLOCK)
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1					
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=SS.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=MS.UserID
				WHERE eOTxn.CompanyID=@CompanyID
					AND EPSD.EmploymentProjectStatusMasterID in (12)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND CLI.ClientID <> 110

			--Head count (goes by date filter)
			 SELECT @HeadCountonBilling =  COUNT(1)
					FROM Selection S WITH(NOLOCK)
					INNER JOIN SingleSelection SS WITH(NOLOCK)					on S.SelectionID=SS.SelectionID
					INNER JOIN CandidateMaster CM WITH(NOLOCK)					on CM.CandidateID=S.CandidateID
					INNER JOIN RequirementMaster RM WITH(NOLOCK)					on S.RequirementID=RM.RequirementID
					INNER JOIN ClientMaster CL WITH(NOLOCK)							on RM.ClientID=CL.ClientID
					INNER JOIN MultipleSelection MS WITH(NOLOCK)					on MS.SelectionID=S.SelectionID
					INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)					on OAT.MultipleSelectionID=MS.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)					on OAM.OfferAcceptedID=OAT.OfferAcceptedID
					LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	on HSM.HiringStatusID=OAM.HiringStatusID
					LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)	ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)					on CCTX.CandidateID=CM.CandidateID --Change made by Nehal
					LEFT OUTER JOIN Employment E WITH(NOLOCK)					on EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
					LEFT OUTER JOIN (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
					WHERE SS.CompanyID=@CompanyID
						AND SS.ActionID=7	
						AND MS.ActionTaken=7  
						and ((CONVERT(VARCHAR(6),EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
						AND CONVERT(VARCHAR(6),EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12))
						OR (CONVERT(VARCHAR(6),EmploymentStartDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
						AND CONVERT(VARCHAR(6),EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)
						))
						AND ((CONVERT(VARCHAR(6),EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)) 
						AND EmploymentProjectStatusMasterID  not in (3))

						AND CL.ClientID <> 110 
						AND ClientAccountTypeID = 1
						AND (HSM.HiringStatusID = 2  
						AND EPSD.EmploymentProjectStatusMasterID IN (1,10,11) )	 
 							

			 SELECT @InProgressOnBoarding = COUNT(1) 
					FROM dbo.Selection AS S WITH (NOLOCK) INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID 
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID 
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID 
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID 
					WHERE SS.CompanyID=@CompanyID
						AND SS.ActionID = 7 
						AND Ms.actionTaken = 7 
						AND OAM.HiringStatusID = 1

			--Active head count (static)
				SELECT @HeadCountonBillingStatic =  COUNT(1)FROM Selection S WITH(NOLOCK)
					inner join SingleSelection SS WITH(NOLOCK)					on S.SelectionID=SS.SelectionID
					inner join CandidateMaster CM WITH(NOLOCK)					on CM.CandidateID=S.CandidateID
					inner join RequirementMaster RM WITH(NOLOCK)					on S.RequirementID=RM.RequirementID
					inner join ClientMaster CL WITH(NOLOCK)							on RM.ClientID=CL.ClientID
					inner join MultipleSelection MS WITH(NOLOCK)					on MS.SelectionID=S.SelectionID
					inner join OfferAcceptedTXN OAT WITH(NOLOCK)					on OAT.MultipleSelectionID=MS.MultipleSelectionID
					inner join OfferAcceptedMaster OAM WITH(NOLOCK)					on OAM.OfferAcceptedID=OAT.OfferAcceptedID
					left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)					on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					inner join HiringStatusMaster HSM WITH(NOLOCK)					on HSM.HiringStatusID=OAM.HiringStatusID
					LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)					ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)					on CCTX.CandidateID=CM.CandidateID --Change made by Nehal
					LEFT OUTER JOIN Employment E WITH(NOLOCK)					on EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
					LEFT OUTER JOIN (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
					where SS.ActionID=7	and MS.ActionTaken=7  
						and   CL.ClientID <> 110 
						and   ClientAccountTypeID = 1
						AND  (HSM.HiringStatusID = 2  
							 and EmploymentProjectStatusMasterID in (1,10,11) )
			--end of head count static 
			----new added tiles count
			
			DECLARE @TotalHired DECIMAL(8,2)=0
			SELECT @TotalHired = COUNT(0)
             FROM dbo.Selection AS S WITH (NOLOCK)
                INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
             WHERE SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND RM.ClientID<>@InHouseClientID
					AND RM.CompanyID=@CompanyID

		DECLARE @TotalContractorResignation INT= 0;
             SELECT @TotalContractorResignation = COUNT(1)
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID
                                                                   AND MS.ActionTaken = 7
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
                  INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=Ss.RequirementID
				  INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
             WHERE EPSD.EmploymentProjectStatusMasterID IN(6)
				AND RM.ClientID<>@InHouseClientID
				AND RM.CompanyID=@CompanyID
                  
			 DECLARE @TotalTerminated INT= 0;
             SELECT @TotalTerminated = COUNT(1)
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID
                                                                   AND MS.ActionTaken = 7
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID                  
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				  INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=Ss.RequirementID
				  INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID                  
             WHERE EPSD.EmploymentProjectStatusMasterID IN(8)
				AND RM.ClientID<>@InHouseClientID
				AND RM.CompanyID=@CompanyID

			DECLARE @ContractorResignation INT= 0;
             SELECT @ContractorResignation = COUNT(1)
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID                                                                   
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID                  
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID
				  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                  LEFT OUTER JOIN
             (
                 SELECT EmploymentOATXNID,
                        EmploymentExpectedEndDate AS EEDate,
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                 FROM EmploymentEnd WITH (NOLOCK)
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                          AND enddate.destrank = 1
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
                 INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=Ss.RequirementID
				  INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID                  
             WHERE EPSD.EmploymentProjectStatusMasterID IN(6)
				AND RM.ClientID<>@InHouseClientID
				AND RM.CompanyID=@CompanyID
				AND ISNULL(ISNULL(E.ModifiedDate, E.CreatedDate), enddate.EEDate) BETWEEN @StartDate AND @EndDate
				--end of new added count



		SELECT @Assessment AS 'Prospective'
			,@ReadyToSubmit AS 'ReadyToSubmit'
			,@Submission AS 'Submission'
			--,ROUND((CONVERT(FLOAT, @Submission) / @SubmissionPerDay), 2) AS 'SubmissionIndex'
			--,ROUND(((ROUND((CONVERT(FLOAT, @Submission) / @SubmissionPerDay * 100), 2)) / @ResourceWorked), 2) AS 'SubmissionIndexPercentage'
			,@Shortlisted AS 'Shortlisted'
			,@Interview AS 'Interview'
			--,ROUND((CONVERT(FLOAT, @Interview) / @InterviewPerMonth), 2) AS 'InterviewIndex'
			--,ROUND(((ROUND((CONVERT(FLOAT, @Interview) / @InterviewPerMonth * 100), 2)) / @ResourceWorked), 2) AS 'InterviewIndexPercentage'
			,@Hired AS 'Hired'
			--,ROUND((CONVERT(FLOAT, @Hired) / @HiresPerMonth), 2) AS 'HiredIndex'
			--,ROUND(((ROUND((CONVERT(FLOAT, @Hired) / @HiresPerMonth * 100), 2)) / @ResourceWorked), 2) AS 'HiredIndexPercentage'
			,@Terminated AS 'Terminated'
			--,@OpenReqCount AS 'OpenReqCount'
			--,@CloseReqCount AS 'CloseReqCount'
			,@Calls AS 'Calls'
			--,ROUND((CONVERT(FLOAT, @Calls) / @CallsPerDay), 2) AS 'CallsIndex'
			--,ROUND(((ROUND((CONVERT(FLOAT, @Calls) / @CallsPerDay * 100), 2)) / @ResourceWorked), 2) AS 'CallsIndexPercentage'
			,@EmailSent AS 'EmailSent'
			,@Concluded as Concluded
			,@TotalConcluded as TotalConcluded
			,@ConvertToPermenent as ConvertToPermenent
			,@TerminateDueToCovid as TerminateDueToCovid

			,@InProgress as InProgress
			,@NotHired as NotHired
			,@NotHiredDueToCovid as NotHiredDueToCovid 
			,@HeadCountonBilling as HeadCountonBilling
			,@InProgressOnBoarding as InProgressOnBoarding
			,@InterviewPending as InterviewPending
			,@InterviewCompleted as InterviewCompleted
			,@RequirementCount as RequirementCount
			,@OpenPos as OpenPos
			,@ActiveReqCount as  ActiveRequirementCount
			,@ActiveOpenPos as ActiveOpenPos
			,RetentionRate=FORMAT((((CASE WHEN @Hired=0 THEN 100 ELSE @Hired END -(@Concluded+@Terminated))/CONVERT(DECIMAL(8,2),CASE WHEN @Hired=0 THEN 100 ELSE @Hired END ))*100),'N2')
			,OverRetentionRate=FORMAT((((CASE WHEN @TotalHired=0 THEN 100 ELSE @TotalHired END -(@TotalContractorResignation+@TotalTerminated))/CASE WHEN @TotalHired=0 THEN 100.0 ELSE @TotalHired END)*100),'N2')         
			,@TotalHired as TotalHired
			,@TotalContractorResignation as TotalContractorResignation
			,@TotalTerminated as TotalTerminated
			,@ContractorResignation as ContractorResignation
			,@HeadCountonBillingStatic as HeadCountonBillingStatic
			------For Filters
			--FROM #TempClientAccountRequirment RM 
			----For Filters--
			--		LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
			--		LEFT JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID=RM.ClientID
			--		LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=RM.RequirementID
			--		LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID=RM.RequirementID
			--	WHERE 
			--	CM.ClubID=ISNULL(@ClubID, CM.ClubID)
			--	AND ((@IsClient=0 AND 1 = 1) 
			--		OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
			--		)
			--	AND CLM.MSPMasterID=ISNULL(@MSPMasterID,CLM.MSPMasterID)
			--	AND (((@RoleID = 0) AND (1=1)) OR ((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
			--			OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
			--			OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
			--			OR ((@RoleID=8)	AND RAT.UserID IN(SELECT UserID FROM @UserTemp) )
			--		)

			SELECT soa.SurveyOfferedAnswerID, soa.OfferedAnswerText,ans.UnsubscribeCounts from SurveyOfferedAnswer SOA With(nolock) 
			LEFT JOIN (SELECT ss.SurveyOfferedAnswerID,COUNT(DISTINCT cc.CandidateID) AS UnsubscribeCounts 
				FROM CandidateRepliedWith cc WITH(NOLOCK)
				INNER JOIN SurveyOfferedAnswer ss  WITH(NOLOCK) 
					ON ss.SurveyOfferedAnswerID=cc.SurveyOfferedAnswerID
				INNER JOIN SurveyQuestion s  WITH(NOLOCK) 
					ON s.SurveyQuestionID=ss.SurveyQuestionID
				WHERE s.SurveyQuestionID=15--- 15 --> on live	
				AND RepliedDate BETWEEN  @StartDate AND @EndDate
				AND CC.CompanyID=@CompanyID
				GROUP BY ss.SurveyOfferedAnswerID)ans on ans.SurveyOfferedAnswerID=soa.SurveyOfferedAnswerID
			WHERE SurveyQuestionID=15 --- 15 --> on live	
			AND soa.CompanyID=@CompanyID
			UNION 
			SELECT 0,'Total Candidates',Count(0)
			FROM candidateMaster CM WITH(NOLOCK)
			WHERE CM.Createddate BETWEEN  @StartDate AND @EndDate
			AND CM.CompanyID=@CompanyID
			
		--added new tile 
			SELECT  SM.StatusName,SM.StatusID ,Count(0)as RequirementCount FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementstatusTxn RST WITH(NOLOCK) ON RST.RequirementID=RM.RequirementID
				INNER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID=RST.StatusID
				WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				AND  ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.SDMID= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.DSDID= @LogInUserID)
								))))
				GROUP BY SM.StatusName,SM.StatusID
			
			
			--end of new tile

		
		DROP TABLE #UserByLocation
		DROP TABLE #TempClientAccountRequirment

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

