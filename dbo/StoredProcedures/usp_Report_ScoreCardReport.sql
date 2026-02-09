
CREATE PROCEDURE [usp_Report_ScoreCardReport]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 27-10-2016
	-- Description	: Get ScoreCard Report 
	--Parameters	: Exec [usp_Get_ScoreCardReport ]	
--SELECT * FROM ClientMaster WHERE ClientName LIKE '%ABB%'
	-- =============================================
--Declare 	
	@PageNo INT = 1
	,@PageSize INT = 20
	,@ClientID INT =   0---191 --- 39 ---- J & J
	,@StartDate DATETIME = NULL-- '2017-01-01 00:00:00'
	,@EndDate DATETIME =  NULL--'2017-03-31 00:00:00'
	
AS
BEGIN
	BEGIN TRY
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
			SET NOCOUNT ON;
			
		
		IF @PageSize IS NULL
			SET @PageSize = 100

		DECLARE @firstRecord INT, @TCount INT = 0
	 	SET @firstRecord = (@pageNo - 1) * @pageSize  
		 

		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = dateadd(month, - 6, GETDATE())
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;

		 
		   
	   IF @ClientID IS not NULL AND  @ClientID > 0
		  BEGIN 
		 
	   		
			
			IF OBJECT_ID('tempdb..#TRequirementIDs') IS NOT NULL
			    BEGIN
				    DROP TABLE #TRequirementIDs
			    END

			IF OBJECT_ID('tempdb..#T') IS NOT NULL
			    BEGIN
				    DROP TABLE #T
			    END

			IF OBJECT_ID('tempdb..#Cal') IS NOT NULL
			    BEGIN
				    DROP TABLE #Cal
			    END	

			CREATE TABLE #Cal (ClientID INT,SCCategory VARCHAR(100), SCCDescription VARCHAR(1000),SCCalculation VARCHAR(1000),SCGoals NUMERIC(5,2),SCPoints NUMERIC(5,2))    	
					
			IF NOT EXISTS(SELECT 1 FROM ScoreCardCategory WITH(NOLOCK) WHERE  ClientID = @ClientID)
				BEGIN

				    INSERT INTO #Cal (ClientID,
						    SCCategory,
						    SCCDescription,
						    SCCalculation,
						    SCGoals,
						    SCPoints	)
					   SELECT  @ClientID ,
						    SCCategory,
						    SCCDescription,
						    SCCalculation,
						    SCGoals,
						    SCPoints						
					    from ScoreCardCategory SCC WITH(NOLOCK) INNER JOIN ScoreCardCalculation SCal WITH(NOLOCK)
									    ON SCC.ScoreCardCategoryID = Scal.ScoreCardCategoryID									
									    Where ClientID = 39 --- DEFAULT VALUES TAKEN OF J&J.


				  

				END
			 ELSE
				BEGIN
				INSERT INTO #Cal (ClientID,
						SCCategory,
						SCCDescription,
						SCCalculation,
						SCGoals,
						SCPoints	)
				select  ClientID,
						SCCategory,
						SCCDescription,
						SCCalculation,
						SCGoals,
						SCPoints						
					from ScoreCardCategory SCC WITH(NOLOCK) INNER JOIN ScoreCardCalculation SCal WITH(NOLOCK)
									ON SCC.ScoreCardCategoryID = Scal.ScoreCardCategoryID									
									Where ClientID = @ClientID
				END




			
			Create Table #TRequirementIDs(RequirementID INT )
			Create Clustered Index IX_TRequirementIDs_RequirementID on #TRequirementIDs(RequirementId desc)

			INSERT INTO #TRequirementIDs(RequirementID)
		--Select distinct S.RequirementID FROM  Selection S WITH(NOLOCK) 
		--		INNER JOIN MultipleSelection MS WITH (NOLOCK) on s.SelectionID = ms.SelectionID
		--		INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
		--		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
		--		WHERE   CAST( MS.ActionTakenDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
		--			AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)	
			 
		--	UNION 		
		--	Select distinct S.RequirementID FROM MultipleSelection MS WITH (NOLOCK)
		--		INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
		--		INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
		--		INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
		--		INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
		--		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID	
		--		INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
		--		LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
		--		LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
		--		WHERE SS.ActionID = 7
		--			AND Ms.actionTaken = 7
		--			AND OAM.HiringStatusID = 2
		--			AND ((CAST( ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE) 
		--								BETWEEN  CAST(ISNULL(@StartDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE)
		--									AND CAST(ISNULL(@EndDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE)
		--					)																			
		--				OR
		--					(CAST( OAM.CreatedDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
		--					AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)))
					
		--	UNION 		
		--	Select distinct S.RequirementID FROM InterviewMaster IM WITH (NOLOCK)
		--		INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
		--		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
		--		INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
		--		INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
		--		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
		--		WHERE 
		--		 SS.ActionID >=  5 and MS.ActionTaken = 5
		--					and SS.ActionID not IN (8,9,10)
		--		and CAST( IM.InterviewDateTime AS DATE) 
		--						BETWEEN  CAST(ISNULL(@StartDate, IM.InterviewDateTime) AS DATE)
		--							AND CAST(ISNULL(@EndDate, IM.InterviewDateTime) AS DATE)			
		--	UNION 
			Select RM.RequirementID from RequirementMaster RM WITH(NOLOCK) INNER JOIN RequirementDates RD WITH(NOLOCK) ON RM.RequirementID  = RD.RequirementID
				Where CAST( RD.CreatedDate AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate, RD.CreatedDate) AS DATE)
									AND CAST(ISNULL(@EndDate, RD.CreatedDate) AS DATE)	


			
		 
			--IF (@ClientID is not null and @ClientID <> '')
			--	BEGIN
		 --			Select @TCount = Count(1) from #TRequirementIDs  T inner join  RequirementMaster RM WITH(NOLOCK) on T.RequirementID = RM.RequirementID 
			--		Where RM.ClientID = @ClientID
			--	END 
			--ELSE
			--	BEGIN
			--		Select @TCount = Count(1) from #TRequirementIDs 
			--	END		  



				SELECT RM.RequirementID
					
					,SubmissionBillRate = ((SELECT AVG(SM.BillRateFromClient) 
										FROM MultipleSelection AS MS WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
											INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
											inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
											INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
											WHERE MS.ActionTaken = 3
												AND SM.SubmissionStatus = 2
												AND SS.ActionID >= 3
												--AND SS.ActionID Not IN (8,9,10)
												--AND CAST( MS.ActionTakenDate AS DATE) 
												--	BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
												--		AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)			 
												AND  S.RequirementID = TM.RequirementID
									)*100 / RR.BillRateFromClient)
					 
					,Submission = (SELECT COUNT(0) 
										FROM MultipleSelection AS MS WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
											INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
											inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
											INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
											WHERE MS.ActionTaken = 3
												AND SM.SubmissionStatus = 2
												AND SS.ActionID >= 3
												--AND SS.ActionID Not IN (8,9,10)
												--AND CAST( MS.ActionTakenDate AS DATE) 
												--	BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
												--		AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)			 
												AND  S.RequirementID = TM.RequirementID
									)
 					 ,Shortlisted = (SELECT count(0)
										FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
											inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
										WHERE MS.ActionTaken = 4
											AND SS.ActionID >= 4
											AND (Ss.ActionID NOT IN (8,9,10))
											AND (MS.ActionTaken NOT IN (8,9,10))
											--AND CAST( MS.ActionTakenDate AS DATE) 
											--	BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
											--		AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)	
											AND S.RequirementID = TM.RequirementID
									)	
					 ,Interview =  (SELECT COUNT(0)
									FROM InterviewMaster IM WITH (NOLOCK)
											INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
											INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
											INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
											INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
											WHERE 
											  SS.ActionID >=  5 and MS.ActionTaken = 5
																and SS.ActionID not IN (8,9,10)
													--and CAST( IM.InterviewDateTime AS DATE) 
													--				BETWEEN  CAST(ISNULL(@StartDate, IM.InterviewDateTime) AS DATE)
													--					AND CAST(ISNULL(@EndDate, IM.InterviewDateTime) AS DATE)			 
										AND S.RequirementID = TM.RequirementID
									)
					 --,[OfferReceived] = ( SELECT count(0)
						--				FROM dbo.Selection AS S WITH (NOLOCK)
						--					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
						--					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
						--					INNER JOIN DBO.OfferReceivedTXN AS ORT WITH(NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
						--					INNER JOIN dbo.OfferReceivedMaster AS SM WITH (NOLOCK) ON SM.OfferReceivedID  =  ORT.OfferReceivedID
						--					inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
						--				WHERE MS.ActionTaken >= 6
						--					AND (Ss.ActionID NOT IN (8,9,10))
						--					AND (MS.ActionTaken NOT IN (8,9,10))
						--					AND CAST( MS.ActionTakenDate AS DATE) 
						--						BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
						--							AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)	
						--					AND S.RequirementID = TM.RequirementID)
					 
						,[OfferAccepted] = ( Select Count(1) from ---------------  Hired
						(SELECT S.SelectionID as a
								FROM dbo.Selection AS S WITH (NOLOCK)
								INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
								INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
								INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
								INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
								inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
								INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
								LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								WHERE SS.ActionID = 7
									AND Ms.actionTaken = 7
									AND OAM.HiringStatusID = 2
									--AND CAST( ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE) 
									--	BETWEEN  CAST(ISNULL(@StartDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE)
									--		AND CAST(ISNULL(@EndDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE)
									AND  S.RequirementID = RM.RequirementID
							UNION
							SELECT S.SelectionID as a FROM dbo.Selection AS S WITH (NOLOCK)
									INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
									INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
									INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
									INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
									inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
									WHERE SS.ActionID = 7
										AND Ms.actionTaken = 7
										AND OAM.HiringStatusID = 1
										--AND CAST( OAM.CreatedDate AS DATE) 
										--	BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
										--		AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)		
										AND S.RequirementID = RM.RequirementID) as xx
					 )
					 	,Hired =  
						(SELECT Count(S.SelectionID) 
								FROM dbo.Selection AS S WITH (NOLOCK)
								INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
								INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
								INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
								INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
								inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
								INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
								LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								WHERE SS.ActionID = 7
									AND Ms.actionTaken = 7
									AND OAM.HiringStatusID = 2
									--AND CAST( ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE) 
									--	BETWEEN  CAST(ISNULL(@StartDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE)
									--		AND CAST(ISNULL(@EndDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE)
									AND  S.RequirementID = RM.RequirementID)
				,[NotHired] =
					(SELECT  Count(1) 
					 from  OfferAcceptedMaster OAM WITH(NOLOCK)	
						inner join OfferAcceptedTXN OAT WITH(NOLOCK)		on OAM.OfferAcceptedID=OAT.OfferAcceptedID
						inner join MultipleSelection MS WITH(NOLOCK)		on MS.MultipleSelectionID=OAT.MultipleSelectionID
						inner join Selection S WITH(NOLOCK)					on S.SelectionID=MS.SelectionID
						inner join RequirementMaster RM1 WITH(NOLOCK)		on RM1.RequirementID=S.RequirementID
						inner join JobTitleMaster JTM WITH(NOLOCK)			on JTM.JobTitleID=RM1.JobTitleID
						inner join ClientMaster CM WITH(NOLOCK)				on CM.ClientID=RM1.ClientID
						INNER JOIN CategoryMaster CatM WITH (NOLOCK)		on CatM.CategoryID = RM1.CategoryID -- Added by Nehal for Export
						inner join RequirementUserTxn RUT WITH(NOLOCK)		on RUT.RequirementID=RM1.RequirementID
						left outer join UserMaster RCName WITH(NOLOCK)		on RCName.UserID=RUT.ResourceCoordinator
						left outer join UserMaster ACname WITH(NOLOCK)		on ACname.UserID=RUT.AccountManager
						inner join CandidateMaster CC WITH(NOLOCK)			on CC.CandidateID=S.CandidateID
						inner join SingleSelection SS WITH(NOLOCK)			on SS.SelectionID=S.SelectionID
						inner join ActionMaster AM WITH(NOLOCK)				on AM.ActionID=SS.ActionID
						inner join HiringStatusMaster HSM WITH(NOLOCK)				on HSM.HiringStatusID=OAM.HiringStatusID
						WHERE 
						-- CAST( ISNULL(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
						--			BETWEEN  CAST(ISNULL(@StartDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)
						--					AND CAST(ISNULL(@EndDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)	
							--AND 
							OAM.HiringStatusID = 3
							AND SS.ActionID =  7 								
							AND Ms.ActionTaken = 7
							and cm.ClientID<>110
							AND RM1.RequirementID = RM.RequirementID)

			,[Concluded] = (SELECT  COUNT(1)
				FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
				INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
					ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) 
					ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
						AND MS.ActionTaken=7
				INNER JOIN Selection SS WITH(NOLOCK)
					ON SS.SelectionID=MS.SelectionID
				INNER JOIN SingleSelection SLS WITH(NOLOCK)	
					ON SLS.SelectionID=SS.SelectionID
				INNER JOIN ActionMaster ATM WITH (NOLOCK) ON 
					SLS.ActionID = ATM.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)
					ON CM.CandidateID=SS.CandidateID
				INNER JOIN RequirementMaster RM1 WITH(NOLOCK)
					ON RM1.RequirementID=SS.RequirementID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) 
					ON JTM.JobTitleID=RM1.JobTitleID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)		
					on OAM.OfferAcceptedID = oTxn.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	
					on HSM.HiringStatusID=OAM.HiringStatusID

				INNER JOIN ClientMaster CLI WITH(NOLOCK)
					ON CLI.ClientID=RM1.ClientID
				LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)
						ON RVM.RequirementID=RM1.RequirementID
					LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)
						ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
					LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
						ON RUT.RequirementID=RM1.RequirementID
					LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)
						ON AM.UserID=RUT.AccountManager
					INNER JOIN Employment E WITH(NOLOCK)
						ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
					LEFT OUTER JOIN (			
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  WITH(NOLOCK)
						) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1					
					INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
						ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
					LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
						ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				WHERE EPSD.EmploymentProjectStatusMasterID  = 8
									 --AND CAST( ISNULL(enddate.EEDate, E.ModifiedDate)  AS DATE) 
						--				BETWEEN  CAST(ISNULL(@StartDate, ISNULL(enddate.EEDate, E.ModifiedDate) ) AS DATE)
						--					AND CAST(ISNULL(@EndDate, ISNULL(enddate.EEDate, E.ModifiedDate) ) AS DATE)			
						AND CLI.ClientID <> 110
						AND RM1.RequirementID =   RM.RequirementID)

				

					,RM.RequirementCode
					--,isnull(rcm.CityName,'') as CityName
					--,isnull(stateMst.StateName,'') as StateName
					,CM.ClientName
					--,JTM.JobTitleText
					--,CCM.CategoryName
					,SM.StatusName
					,RM.PositionsOpened
					,RM.Slots
					,CASE 
						WHEN PositionsOpened = 0
							OR PositionsOpened IS NULL
							THEN CASE 
									WHEN Slots = 0
										OR Slots IS NULL
										THEN 0
									ELSE Slots
									END
						ELSE CASE 
								WHEN Slots = 0
									OR Slots IS NULL
									THEN PositionsOpened
								ELSE (PositionsOpened * Slots)
								END
						END AS TotalPS
					,CAST(RM.CREATEDDATE AS DATE) AS CreatedDate 
					,AccountManagerID=UAM.UserID
					,AccountManager=UAM.DisplayUserName
					,TeamLeadID = UTL.UserID 
					,TeamLead=UTL.DisplayUserName
					,TotalResources = (Select Count(1) from UserReportAuthority URA inner join UserMaster UM 
									ON UM.UserID = URA.UserID   Where IsActive = 1 AND  ParentUserID = ISNULL(UTL.UserID,UAM.UserID)) 
					,PresentResources = (Select COUNT(1) from UserAttendance UA WITH(NOLOCK) 
							Where CAST(UA.InTime as DATE) = CAST(@StartDate AS date)
							AND Exists (Select UserID  from UserReportAuthority WITH(NOLOCK) Where UserID = UA.UserID AND ParentUserID = ISNULL(UTL.UserID,UAM.UserID))) 
					--,(
					--	SELECT count(0)
					--	FROM EmailReceiveFromSvcRequirement WITH(NOLOCK)
					--	WHERE RequirementID = RM.RequirementID
					--	) AS InBox
					--,(
					--	SELECT count(0)
					--	FROM EmailToCandidate WITH(NOLOCK)
					--	WHERE RequirementID = RM.RequirementID
					--	) AS OutBox
					--,(
					--	SELECT Count(0)
					--	FROM CandidateCallConversationTxn WITH(NOLOCK)
					--	WHERE RequirementID = RM.RequirementID
					--	) AS CallCount
					--,@TCount as TotalCount 
					INTO #T
					FROM #TRequirementIDs TM
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON tm.RequirementID = RM.RequirementID
					INNER JOIN RequirementUserTxn rmTxn WITH(NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
					LEFT OUTER JOIN UserMaster UAM WITH(NOLOCK) ON UAM.UserID = rmTxn.AccountManager
					LEFT OUTER JOIN UserMaster UTL WITH(NOLOCK) ON UTL.UserID= rmTxn.TeamLead
					LEFT OUTER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
					LEFT OUTER JOIN CategoryMaster CCM WITH(NOLOCK) ON CCM.CategoryID = RM.CategoryID
					INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
					LEFT OUTER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID = RST.StatusID
					--LEFT OUTER JOIN RequirementDates RD WITH(NOLOCK) ON Rm.RequirementID = Rd.RequirementID
					LEFT OUTER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
					left join RequirementLocation rl on rl.RequirementID=RM.RequirementID
					left join RequirementRate rr on rr.RequirementID=RM.RequirementID
					left join AddressMaster ram on ram.AddressID=rl.AddressID
					left join ZIPCodeMaster rzm on rzm.ZIPCodeID=ram.ZIPCodeID
					left join CityMaster rcm on rcm.CityID=rzm.CityID
					left join StateMaster stateMst on rcm.StateID=stateMst.StateID					 
					WHERE 
						(
							((@ClientID is null or @ClientID = '') and 1=1)
								OR
							((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)
						)
					AND SM.StatusID not in (7,10,5)
					
				ORDER BY RM.RequirementID desc

		 	--	SELECT * FROM #T -- Where Submission = 0---
				--Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
			 

			  
			 
		 	 --SELECT  ClientID,
					--	SCCategory,
					--	SCCDescription,
					--	SCCalculation,
					--	SCGoals,
					--	SCPoints FROM #Cal  

			Declare @ResponceRate decimal(5,2) =0.00, @ShortListRate decimal(5,2) =0.00,@InterviewRate decimal(5,2) =0.00,
					@HitRate decimal(5,2) =0.00,@FalseStart decimal(5,2) =0.00,@Assignment decimal(5,2) =0.00,
					@Competitiveness decimal(5,2) =0.00, @SubAgainstPosition decimal(5,2) = 0.00, @PositionsOpened int =0.00,
					 @SubBillRate decimal(5,2) = 0.00, @PostedBillRate decimal(5,2) = 0.00

			Select @Competitiveness = AVG(SubmissionBillRate) from #T Where Submission <> 0 and CreatedDate >= @StartDate and CreatedDate <= @EndDate
			--Select @PostedBillRate = AVG(BillRateFromClient) from #T Where Submission <> 0 and CreatedDate >= @StartDate and CreatedDate <= @EndDate

			 Select  @PositionsOpened = (Sum(PositionsOpened) - (Select Count(1) from #T Where Submission = 0 and CreatedDate >= @StartDate and CreatedDate <= @EndDate)  ) from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
			 
			 Select  @ResponceRate = ((@PositionsOpened * 100) /  CASE WHEN Sum(PositionsOpened) > 0 THEN Sum(PositionsOpened) ELSE 1 END ) from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
			 

			 Select  @ShortListRate = ((Sum(Shortlisted) * 100) /  CASE WHEN Sum(PositionsOpened) > 0 THEN Sum(PositionsOpened) ELSE 1 END ) from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
			 --Select @ShortListRate as ShortListRate

			 Select @InterviewRate =  ((Sum(Interview) * 100) /  CASE WHEN Sum(PositionsOpened) > 0 THEN Sum(PositionsOpened) ELSE 1 END ) from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
			 --Select @InterviewRate as InterviewRate

			 Select @HitRate =  ((Sum(OfferAccepted) * 100) / CASE WHEN Sum(PositionsOpened) > 0 THEN Sum(PositionsOpened) ELSE 1 END  ) from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
			 --SELECT @HitRate  AS HitRate

			 Select @FalseStart =  ((Sum(NotHired) * 100) / CASE WHEN Sum(OfferAccepted) > 0 THEN Sum(OfferAccepted) ELSE 1 END ) from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
			 --SELECT @FalseStart AS FalseStart

			 --Select   ((Sum(Concluded) * 100) / CASE WHEN Sum(Hired) > 0 THEN Sum(Hired) ELSE 1 END) from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
			 
			 Select @Assignment =  100 - ((Sum(Concluded) * 100) / CASE WHEN Sum(Hired) > 0 THEN Sum(Hired) ELSE 1 END) from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
			-- Select @Assignment AS Assignment
			 --Print str(@Assignment)

			-- Select @Competitiveness =  ((Sum(Interview) * 100) / Sum(TotalPS)) from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate

			 --Select @ResponceRate as ResponceRate1--, @ShortListRate as ShortListRate--,@InterviewRate as InterviewRate,
					--@HitRate as HitRate,@FalseStart as FalseStart,@Assignment as Assignment,@Competitiveness as Competitiveness

				 

				Select --'Rangam Consultants Inc.' AS CompanyName, 
						 (SELECT ClientName FROM ClientMaster WHERE ClientID = @ClientID )AS  CompanyName,
					    Convert(decimal(8,2),Res.Rate) as  [ResponseRate], 
                        Convert(decimal(8,2),Res.Score) as [ResponseScore], 
                        
						Convert(decimal(8,2),Sho.Rate) as [ShortlistRate],
                        Convert(decimal(8,2),Sho.Score) as [ShortlistScore],
                        
						Inte.Rate as [InterviewRate],
                        Convert(decimal(8,2),Inte.Score) as [InterviewScore],

                        Hit.Rate as [HitRate],
                        Convert(decimal(8,2),Hit.Score) as [HitScore],
                        
						Fals.Rate as [FalseStartRate],
                        Convert(decimal(8,2),Fals.Score) as [FalseStartScore],

                        Ass.Rate as [AssignmentCompletionRate],
                        Convert(decimal(8,2),Ass.Score) as [AssignmentCompletionScore],
                        
						Comp.Rate as [CompetitivenessRate], 
                        Convert(decimal(8,2),Comp.Score) as [CompetitivenessScore],

                        Convert(decimal(8,2),Res.Score) + Convert(decimal(8,2),Sho.Score) + Convert(decimal(8,2),Inte.Score) + 
                        Convert(decimal(8,2),Hit.Score) + Convert(decimal(8,2),Fals.Score) + Convert(decimal(8,2),Ass.Score) + 
                        Convert(decimal(8,2),Comp.Score) as TotalScore,
                        Count(0) Over() as TotalCount 

						from 
				(  
					Select SCCategory, 
								@ResponceRate Rate, 
								Case When @ResponceRate < SCPoints then
									((SCGoals * @ResponceRate) /	SCPoints)				
								else
									SCGoals
								end  Score, 1 as S  from #Cal Where PATINDEX('%Response%', LTRIM(RTRIM(SCCategory))) >= 1
				)Res 
				LEFT JOIN 
				(  
					Select SCCategory, 
								@ShortListRate Rate, 
								Case When @ShortListRate < SCPoints then
									((SCGoals * @ShortListRate) / SCPoints)				
								else
									SCGoals
								end Score, 1 as S  from #Cal Where PATINDEX('%Shortlist%', LTRIM(RTRIM(SCCategory))) >= 1
				)Sho on Sho.S = Res.S
				LEFT JOIN 
				(  
					Select SCCategory, 
								@InterviewRate Rate, 
								Case When @InterviewRate < SCPoints then
									((SCGoals * @InterviewRate) / SCPoints)				
								else
									SCGoals
								end  Score, 1 as S  from #Cal Where PATINDEX('%Interview%', LTRIM(RTRIM(SCCategory))) >= 1
				)Inte on Inte.S = Res.S					
				LEFT JOIN 
				(  
					Select SCCategory, 
								@HitRate Rate, 
								Case When @HitRate < SCPoints then
									((SCGoals * @HitRate) / SCPoints)				
								else
									SCGoals
								end  Score, 1 as S  from #Cal Where PATINDEX('%Hit%', LTRIM(RTRIM(SCCategory))) >= 1
				)Hit on Hit.S = Res.S
				LEFT JOIN 
				(  
					Select SCCategory, 
								@FalseStart Rate, 
								Case When @FalseStart < SCPoints then
									((SCGoals * @FalseStart) / SCPoints)				
								else
									SCGoals
								end  Score, 1 as S  from #Cal Where PATINDEX('%False%', LTRIM(RTRIM(SCCategory))) >= 1
				)Fals on Fals.S = Res.S
				LEFT JOIN 
				(  
					Select SCCategory, 
								@Assignment Rate, 
								Case When @Assignment <= SCPoints then
									((SCGoals * @Assignment) /SCPoints)				
								else
									SCGoals
								end  Score, 1 as S  from #Cal Where PATINDEX('%Assignment%', LTRIM(RTRIM(SCCategory))) >= 1
				)Ass on Ass.S = Res.S
				LEFT JOIN 
				(  
					Select SCCategory, 
								@Competitiveness Rate, 
								Case When @Competitiveness > SCPoints then
									0
								else
									SCGoals
								end  Score, 1 as S  from #Cal Where PATINDEX('%Competitiveness%', LTRIM(RTRIM(SCCategory))) >= 1
				)Comp on Comp.S = Res.S

				--Select * from  #Cal
 
			
			END	
			
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		IF (@@ERROR<>0)
		BEGIN 
			EXEC uspErrorHandling
		End	
	END CATCH;
END

GO

