CREATE PROCEDURE [Usp_AdminHeader] 

/*
Author		: Haresh.
Updated On	: 25/08/2015
Description	: Get detail of Admin Header...
Parameters	: 
Exec [Usp_AdminHeader] @Mode   = 3
			  ,@LocationID   = 1
			  ,@StartDate   = '2017-01-01'
			  ,@EndDate   = '2018-01-31'
*/

	 @Mode INT = 1
	,@LocationID INT  = 1
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@ClientAccountTypeID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			SET @EndDate=DATEADD(ms, 86399997,@EndDate)

		IF @LocationID = 0 OR @LocationID IS NULL	
			BEGIN
				SET @LocationID = 1
			END  

		DECLARE @SubmissionPerDay INT
			,@CallsPerDay INT
			,@InterviewPerMonth INT
			,@HiresPerMonth INT
			,@ResourceWorked INT

		SELECT @SubmissionPerDay = 
					CASE WHEN (@MODE = 3) 
							THEN   (SUBMISSIONPERDAY * 20)	
					ELSE SUBMISSIONPERDAY 
					END ,
			@CallsPerDay = CallsPerDay, @InterviewPerMonth = InterviewPerMonth
			,@HiresPerMonth = HiresPerMonth
			,@ResourceWorked = ResourceWorked
		FROM PerformanceParameter

		CREATE Table #UserByLocation(UserID int)
		
		--get  user by location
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

		-- get requirement ats by client account
		CREATE Table #ClientAccountRequirment(RequirementID int)
		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END


		INSERT INTO #ClientAccountRequirment
				SELECT rm.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
					WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	

		CREATE NONCLUSTERED INDEX [IX_ClientAccountRequirment_ReqID]
				ON #ClientAccountRequirment ([RequirementID])				
						
			
		DECLARE @Assessment INT   ----------- Assessment means Prospective consider in this sp. 
			,@ReadyToSubmit INT
			,@Submission INT
			,@Shortlisted INT
			,@Interview INT
			,@Hired INT
			,@Terminated INT
			--,@OpenReqCount INT
			--,@CloseReqCount INT
			,@Calls INT
			,@EmailSent INT
			,@Concluded INT
			,@InProgress INT 
			,@NotHired INT 
			,@HeadCountonBilling INT
			,@InProgressOnBoarding INT
			,@InterviewPending INT
			,@InterviewCompleted INT
			,@RequirementCount INT
		
		SELECT @RequirementCount = COUNT(RM.RequirementID)
				FROM RequirementMaster RM WITH (NOLOCK)
				WHERE RM.CreatedDate BETWEEN  @StartDate
					AND @EndDate

		SELECT @Assessment = COUNT(MS.ActionTaken)
				FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE MS.ActionTaken = 2
					AND  MS.ActionTakenDate BETWEEN  @StartDate
					AND @EndDate
					
		SELECT @ReadyToSubmit = COUNT(0)
				FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE (SS.ActionID = 3)
					AND (SM.SubmissionStatus = 1)
					AND  MS.ActionTakenDate 
						BETWEEN  @StartDate
							AND @EndDate
					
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
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE MS.ActionTaken = 3
					AND SM.SubmissionStatus = 2
					AND SS.ActionID >= 3
					AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate
					
		SELECT @Shortlisted = count(0)
				FROM dbo.Selection AS S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE MS.ActionTaken = 4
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
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE MS.ActionTaken>= 5
					AND (MS.ActionTaken NOT IN (8,9,10))
					AND  MS.ActionTakenDate	BETWEEN  @StartDate AND @EndDate
					

		  SELECT @InterviewPending = COUNT(0)
			FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
					INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
					INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE MS.ActionTaken>= 5
					AND (MS.ActionTaken NOT IN (8,9,10))
					AND IM.InterviewResultID = 1 ----- Pending
					AND  IM.InterviewDateTime BETWEEN  @StartDate AND @EndDate
												 
		  SELECT @InterviewCompleted = COUNT(0)
			FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
					INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
					INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE MS.ActionTaken>= 5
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
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE SS.ActionID = 7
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
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE SS.ActionID = 7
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
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				WHERE SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 3
					AND isnull(oam.ModifiedDate,oam.CreatedDate)
						BETWEEN  @StartDate AND @EndDate							
					
					
		SELECT @Terminated = COUNT(0)
				FROM dbo.Selection AS S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
					INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK) on EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID 
					INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) on EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID 
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate
					AND EPSD.EmploymentProjectStatusMasterID = 8	
		
		SELECT @Calls = COUNT(0)
				FROM dbo.CandidateCallConversationTxn  CCT WITH (NOLOCK)
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=CCT.UserID
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=CCT.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE  CandidateCallConversationDate BETWEEN @StartDate AND @EndDate
					
					
		SELECT @EmailSent = count(0)
				FROM EmailToCandidate ETC WITH (NOLOCK)
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=ETC.UserID
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=ETC.RequirementID
					INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE EmailSentTypeID = 2
					AND EmailSentDate BETWEEN  @StartDate AND @EndDate
					
		 
		SELECT  @Concluded = COUNT(1)
			FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
						AND MS.ActionTaken=7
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
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=SS.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=MS.UserID
				WHERE EPSD.EmploymentProjectStatusMasterID not in (1,10,11)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND CLI.ClientID <> 110
		 

			 SELECT @HeadCountonBilling =  COUNT(1)
					FROM Selection S WITH(NOLOCK)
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
 							-- OR EmploymentProjectStatusMasterID in (4,5,7,8) -- Removed terminated candidates
						--and (CONVERT(VARCHAR(6),EmploymentStartDate,12) <=  CONVERT(VARCHAR(6),convert(date,@EndDate),12) 
						--   AND CONVERT(VARCHAR(6),enddate.EEDate,12) >= CONVERT(VARCHAR(6),convert(date,@StartDate),12))

			 SELECT @InProgressOnBoarding = COUNT(1) 
					FROM dbo.Selection AS S WITH (NOLOCK) INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID 
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID 
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID 
					INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID 
					WHERE SS.ActionID = 7 
							AND Ms.actionTaken = 7 
							AND OAM.HiringStatusID = 1

		SELECT @Assessment AS 'Assessment'
			,@ReadyToSubmit AS 'ReadyToSubmit'
			,@Submission AS 'Submission'
			,ROUND((CONVERT(FLOAT, @Submission) / @SubmissionPerDay), 2) AS 'SubmissionIndex'
			,ROUND(((ROUND((CONVERT(FLOAT, @Submission) / @SubmissionPerDay * 100), 2)) / @ResourceWorked), 2) AS 'SubmissionIndexPercentage'
			,@Shortlisted AS 'Shortlisted'
			,@Interview AS 'Interview'
			,ROUND((CONVERT(FLOAT, @Interview) / @InterviewPerMonth), 2) AS 'InterviewIndex'
			,ROUND(((ROUND((CONVERT(FLOAT, @Interview) / @InterviewPerMonth * 100), 2)) / @ResourceWorked), 2) AS 'InterviewIndexPercentage'
			,@Hired AS 'Hired'
			,ROUND((CONVERT(FLOAT, @Hired) / @HiresPerMonth), 2) AS 'HiredIndex'
			,ROUND(((ROUND((CONVERT(FLOAT, @Hired) / @HiresPerMonth * 100), 2)) / @ResourceWorked), 2) AS 'HiredIndexPercentage'
			,@Terminated AS 'Terminated'
			--,@OpenReqCount AS 'OpenReqCount'
			--,@CloseReqCount AS 'CloseReqCount'
			,@Calls AS 'Calls'
			,ROUND((CONVERT(FLOAT, @Calls) / @CallsPerDay), 2) AS 'CallsIndex'
			,ROUND(((ROUND((CONVERT(FLOAT, @Calls) / @CallsPerDay * 100), 2)) / @ResourceWorked), 2) AS 'CallsIndexPercentage'
			,@EmailSent AS 'EmailSent'
			,@Concluded as Concluded
			,@InProgress as InProgress
			,@NotHired as NotHired 
			,@HeadCountonBilling as HeadCountonBilling
			,@InProgressOnBoarding as InProgressOnBoarding
			,@InterviewPending as InterviewPending
			,@InterviewCompleted as InterviewCompleted
			,@RequirementCount as RequirementCount
		DROP TABLE #UserByLocation
		DROP TABLE #ClientAccountRequirment

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

