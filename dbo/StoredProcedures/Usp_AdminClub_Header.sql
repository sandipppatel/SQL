CREATE PROCEDURE [Usp_AdminClub_Header] 

/*
Author		: Nehal.
Created On	: 02/22/2021
Description	: Get detail of Admin Header...
Parameters	: 
Exec [Beta_usp_AdminHeader_1]@CompanyID=1,@Type   = 3,@LocationID   = 1,@StartDate   = '2021-12-01',@EndDate   = '2021-12-31', 
@LogInUserID = 1078, @ClubID = 1, @RoleID = 2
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
				
		DECLARE @Prospective INT   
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
			,@HeadCount INT 
			,@InProgressOnBoarding INT
			,@InterviewPending INT
			,@InterviewCompleted INT
			,@RequirementCount INT
			,@FilledPos INT
			,@OpenPos INT
			,@ActiveReqCount int
			,@ActiveFiledPos int
			,@ActiveOpenPos int
			,@ConvertToPermanent INT
			,@Concluded INT
			,@TerminateDueToCovid INT
			,@NotHiredDueToCovid INT
			,@ActiveHeadCount INT

		SELECT @FilledPos=count(0) 
		FROM Selection S WITH(NOLOCK)
			INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
			INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK) ON OTXN.MultipleSelectionID=MS.MultipleSelectionID
			INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK) ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID
			INNER JOIN Employment E ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
			INNER JOIN #TempClientAccountRequirment TCAR ON TCAR.RequirementID = RM.RequirementID
		WHERE RM.CompanyID=@CompanyID
			AND RM.CreatedDate BETWEEN @StartDate AND @EndDate

		SELECT @ActiveFiledPos=count(0) 
		FROM Selection S WITH(NOLOCK)
			INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
			INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK) ON OTXN.MultipleSelectionID=MS.MultipleSelectionID
			INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK) ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID
			INNER JOIN Employment E ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
			INNER JOIN #TempClientAccountRequirment TCAR ON TCAR.RequirementID = RM.RequirementID
		WHERE RM.CompanyID=@CompanyID
			AND RM.RequirementID IN (
				SELECT s.RequirementID 
				FROM Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
				WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
				)

		SELECT @RequirementCount = COUNT(RM.RequirementID),
			@OpenPos=(sum(rm.PositionsOpened)-ISNULL(@FilledPos,0))
		FROM RequirementMaster RM WITH (NOLOCK)
			INNER JOIN #TempClientAccountRequirment TCAR ON TCAR.RequirementID = RM.RequirementID
		WHERE RM.CompanyID=@CompanyID
			AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
	
		SELECT @ActiveReqCount=COUNT(RM.RequirementID),
			@ActiveOpenPos=(sum(rm.PositionsOpened) - ISNULL(@ActiveFiledPos,0))
		FROM RequirementMaster RM WITH (NOLOCK) 
			INNER JOIN #TempClientAccountRequirment TCAR ON TCAR.RequirementID = RM.RequirementID
		WHERE RM.CompanyID=@CompanyID
				AND RM.RequirementID IN (
					SELECT s.RequirementID 
					FROM Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
				)

		SELECT @Prospective = COUNT(1) 
		FROM [dbo].[VW_Prospective] vwp
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=vwp.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=vwp.ActionTakenByUserID
		WHERE vwp.ActionTakenDate BETWEEN  @StartDate
					AND @EndDate
		
		CREATE Table #TempSubmission(RequirementID int, ActionTakenDate date, ActionTakenByUserID int, SubmissionStatus int)
		INSERT INTO #TempSubmission
			SELECT RequirementID, ActionTakenDate, ActionTakenByUserID, SubmissionStatus
			FROM [dbo].[VW_Submission]

		SELECT @ReadyToSubmit = COUNT(1)
				FROM #TempSubmission tempSubmission			
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempSubmission.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempSubmission.ActionTakenByUserID
				WHERE (tempSubmission.SubmissionStatus = 1)
					AND tempSubmission.ActionTakenDate BETWEEN @StartDate AND @EndDate

		SELECT @Submission =COUNT(1) 
				FROM #TempSubmission tempSubmission
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempSubmission.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempSubmission.ActionTakenByUserID
				WHERE (tempSubmission.SubmissionStatus = 2)
					AND tempSubmission.ActionTakenDate BETWEEN @StartDate AND @EndDate
		
		SELECT @Shortlisted = count(1)
				FROM [dbo].[VW_Shortlist] vwshl
					INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = vwshl.RequirementID					
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwshl.ActionTakenByUserID
				WHERE vwshl.ActionTakenDate BETWEEN  @StartDate AND @EndDate
		
		CREATE Table #TempInterview(RequirementID int, ActionTakenDate date, InterviewTakenDate date, InterviewResultID int, ActionTakenByUserID int)
		INSERT INTO #TempInterview
			SELECT RequirementID, ActionTakenDate, InterviewTakenDate, InterviewResultID, ActionTakenByUserID
			FROM [dbo].[VW_Interview]

		SELECT @Interview = COUNT(1)
		FROM #TempInterview tempInterview
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempInterview.RequirementID					
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempInterview.ActionTakenByUserID
		WHERE tempInterview.ActionTakenDate	BETWEEN @StartDate AND @EndDate
		
		SELECT @InterviewPending = COUNT(1)
		FROM #TempInterview tempInterview
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempInterview.RequirementID					
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempInterview.ActionTakenByUserID
		WHERE tempInterview.InterviewResultID = 1 ----- Pending
			AND tempInterview.InterviewTakenDate BETWEEN  @StartDate AND @EndDate

		SELECT @InterviewCompleted = COUNT(1)
		FROM #TempInterview tempInterview
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempInterview.RequirementID					
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempInterview.ActionTakenByUserID
		WHERE tempInterview.InterviewResultID = 3 ----- Completed
			AND tempInterview.InterviewTakenDate BETWEEN  @StartDate AND @EndDate

		SELECT @Hired = COUNT(1)
		FROM [dbo].[VW_Hired] vwh
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwh.ActionTakenByUserID
		WHERE (vwh.ClientID <> 110) 
			AND ActionTakenDate BETWEEN @StartDate AND @EndDate
				
		SELECT @InProgress =  COUNT(1) 
		FROM [dbo].[VW_OnBorading] vwob
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = vwob.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwob.ActionTakenByUserID
		WHERE vwob.ActionTakenDate BETWEEN  @StartDate AND @EndDate
		
		SELECT @InProgressOnBoarding =  COUNT(1) 
		FROM [dbo].[VW_OnBorading] vwob
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = vwob.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwob.ActionTakenByUserID
		
		DECLARE @TotalHired DECIMAL(8,2)=0
		SELECT @TotalHired = COUNT(1)
             FROM [dbo].[VW_Hired] vwh
				INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwh.ActionTakenByUserID
			WHERE vwh.ClientID<>@InHouseClientID

		CREATE Table #TempNotHired(RequirementID int, ActionTakenDate date, ActionTakenByUserID int, ReasonForNotHiredID int)
		INSERT INTO #TempNotHired
			SELECT RequirementID, ActionTakenDate, ActionTakenByUserID, ReasonForNotHiredID
			FROM [dbo].[VW_NotHired]

		SELECT @NotHired = COUNT(1) 
		FROM #TempNotHired vwnh
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwnh.ActionTakenByUserID
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = vwnh.RequirementID
		WHERE vwnh.ActionTakenDate BETWEEN  @StartDate AND @EndDate
				
		SELECT @NotHiredDueToCovid = COUNT(1) 
		FROM #TempNotHired vwnh
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwnh.ActionTakenByUserID
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = vwnh.RequirementID
		WHERE (vwnh.ReasonForNotHiredID=11) AND vwnh.ActionTakenDate BETWEEN  @StartDate AND @EndDate
		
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

		CREATE Table #TempConcluded(ClientID int, RequirementID int, ActionTakenDate date, ActionTakenByUserID int, EmploymentProjectStatusMasterID int)
		INSERT INTO #TempConcluded
			SELECT ClientID, RequirementID, ActionTakenDate, ActionTakenByUserID, EmploymentProjectStatusMasterID
			FROM [dbo].[VW_Concluded]

		SELECT @Terminated = COUNT(1)
		FROM #TempConcluded tempConcluded
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempConcluded.ActionTakenByUserID
		WHERE tempConcluded.EmploymentProjectStatusMasterID = 8
			AND tempConcluded.ActionTakenDate BETWEEN @StartDate AND @EndDate
			AND tempConcluded.ClientID <> @InHouseClientID
			AND tempConcluded.EmploymentProjectStatusMasterID NOT IN (1,10,11)

		SELECT @TotalConcluded = COUNT(1)
		FROM #TempConcluded tempConcluded
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempConcluded.ActionTakenByUserID
		WHERE tempConcluded.ActionTakenDate BETWEEN @StartDate AND @EndDate
			AND tempConcluded.ClientID <> @InHouseClientID
			AND tempConcluded.EmploymentProjectStatusMasterID NOT IN (1,10,11)

		SELECT @Concluded = COUNT(1)
		FROM #TempConcluded tempConcluded
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempConcluded.ActionTakenByUserID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (2,3,4,5,6,7)
			AND tempConcluded.ActionTakenDate BETWEEN @StartDate AND @EndDate
			AND tempConcluded.ClientID <> @InHouseClientID

		SELECT @ConvertToPermanent = COUNT(1)
		FROM #TempConcluded tempConcluded
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempConcluded.ActionTakenByUserID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (9)
			AND tempConcluded.ActionTakenDate BETWEEN @StartDate AND @EndDate
			AND tempConcluded.ClientID <> @InHouseClientID

		SELECT @TerminateDueToCovid = COUNT(1)
		FROM #TempConcluded tempConcluded
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempConcluded.ActionTakenByUserID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (12)
			AND tempConcluded.ActionTakenDate BETWEEN @StartDate AND @EndDate
			AND tempConcluded.ClientID <> @InHouseClientID

		DECLARE @TotalContractorResignation INT= 0;
		SELECT @TotalContractorResignation = COUNT(1)
		FROM #TempConcluded tempConcluded
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempConcluded.ActionTakenByUserID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (6)
			AND tempConcluded.ClientID <> @InHouseClientID

		DECLARE @TotalTerminated INT= 0;
		SELECT @TotalTerminated = COUNT(1)
		FROM #TempConcluded tempConcluded
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempConcluded.ActionTakenByUserID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (8)
			AND tempConcluded.ClientID <> @InHouseClientID

		DECLARE @ContractorResignation INT= 0;
		SELECT @ContractorResignation = COUNT(1)
		FROM #TempConcluded tempConcluded
			INNER JOIN #TempClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = tempConcluded.ActionTakenByUserID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (6)
			AND tempConcluded.ActionTakenDate BETWEEN @StartDate AND @EndDate
			AND tempConcluded.ClientID <> @InHouseClientID

			--Head count (goes by date filter)
			SELECT @HeadCount = COUNT(1)
			FROM [dbo].[VW_ActiveHeadCount] vwahc
			WHERE ((CONVERT(VARCHAR(6),vwahc.EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
						AND CONVERT(VARCHAR(6),vwahc.EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12))
						OR (CONVERT(VARCHAR(6),vwahc.EmploymentStartDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
						AND CONVERT(VARCHAR(6),vwahc.EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)
						))
						AND ((CONVERT(VARCHAR(6),vwahc.EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)) 
						AND vwahc.EmploymentProjectStatusMasterID  not in (3))



		SELECT @ActiveHeadCount = COUNT(1)
		FROM [dbo].[VW_ActiveHeadCount]

		SELECT @Prospective AS 'Prospective'
			,@ReadyToSubmit AS 'ReadyToSubmit'
			,@Submission AS 'Submission'--,ROUND((CONVERT(FLOAT, @Submission) / @SubmissionPerDay), 2) AS 'SubmissionIndex'--,ROUND(((ROUND((CONVERT(FLOAT, @Submission) / @SubmissionPerDay * 100), 2)) / @ResourceWorked), 2) AS 'SubmissionIndexPercentage'
			,@Shortlisted AS 'Shortlisted'
			,@Interview AS 'Interview'--,ROUND((CONVERT(FLOAT, @Interview) / @InterviewPerMonth), 2) AS 'InterviewIndex'--,ROUND(((ROUND((CONVERT(FLOAT, @Interview) / @InterviewPerMonth * 100), 2)) / @ResourceWorked), 2) AS 'InterviewIndexPercentage'
			,@Hired AS 'Hired'--,ROUND((CONVERT(FLOAT, @Hired) / @HiresPerMonth), 2) AS 'HiredIndex'--,ROUND(((ROUND((CONVERT(FLOAT, @Hired) / @HiresPerMonth * 100), 2)) / @ResourceWorked), 2) AS 'HiredIndexPercentage'
			,@Terminated AS 'Terminated'--,@OpenReqCount AS 'OpenReqCount'--,@CloseReqCount AS 'CloseReqCount'
			,@Calls AS 'Calls'--,ROUND((CONVERT(FLOAT, @Calls) / @CallsPerDay), 2) AS 'CallsIndex'--,ROUND(((ROUND((CONVERT(FLOAT, @Calls) / @CallsPerDay * 100), 2)) / @ResourceWorked), 2) AS 'CallsIndexPercentage'
			,@EmailSent AS 'EmailSent'
			,@Concluded as Concluded
			,@TotalConcluded as TotalConcluded
			,@ConvertToPermanent as ConvertToPermanent
			,@TerminateDueToCovid as TerminateDueToCovid
			,@InProgress as InProgress
			,@NotHired as NotHired
			,@NotHiredDueToCovid as NotHiredDueToCovid 
			,@HeadCount as HeadCount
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
			,@ActiveHeadCount as ActiveHeadCount
			
		SELECT soa.SurveyOfferedAnswerID, 
			soa.OfferedAnswerText,
			ans.UnsubscribeCounts 
		FROM SurveyOfferedAnswer SOA WITH(NOLOCK) 
			LEFT JOIN (SELECT ss.SurveyOfferedAnswerID,
							COUNT(DISTINCT cc.CandidateID) AS UnsubscribeCounts 
						FROM CandidateRepliedWith cc WITH(NOLOCK)
							INNER JOIN SurveyOfferedAnswer ss  WITH(NOLOCK) ON ss.SurveyOfferedAnswerID=cc.SurveyOfferedAnswerID
								INNER JOIN SurveyQuestion s  WITH(NOLOCK) ON s.SurveyQuestionID=ss.SurveyQuestionID
							WHERE s.SurveyQuestionID=15--- 15 --> on live	
								AND RepliedDate BETWEEN  @StartDate AND @EndDate
								AND CC.CompanyID=@CompanyID
							GROUP BY ss.SurveyOfferedAnswerID)ans on ans.SurveyOfferedAnswerID=soa.SurveyOfferedAnswerID
		WHERE SurveyQuestionID=15 --- 15 --> on live	
			AND soa.CompanyID=@CompanyID
		UNION 
			SELECT 0,
				'Total Candidates',Count(0)
			FROM candidateMaster CM WITH(NOLOCK)
			WHERE CM.Createddate BETWEEN  @StartDate AND @EndDate
				AND CM.CompanyID=@CompanyID
	
		SELECT  SM.StatusName,
				SM.StatusID, 
				Count(0) AS RequirementCount 
		FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementstatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID=RST.StatusID
				INNER JOIN #TempClientAccountRequirment TCAR ON TCAR.RequirementID = RM.RequirementID
		WHERE RM.CompanyID=@CompanyID
			AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
		GROUP BY SM.StatusName, SM.StatusID
		ORDER BY SM. StatusName
		
		DROP TABLE #UserByLocation
		DROP TABLE #TempClientAccountRequirment
		DROP TABLE #TempSubmission

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

