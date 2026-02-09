CREATE PROCEDURE [Beta_usp_Report_ScoreCardReport]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 15-7-2021
	-- Description	: Get ScoreCard Report 
	--Parameters	: Exec [Beta_usp_Report_ScoreCardReport ]	1,20,7,39,'2017-01-01 00:00:00','2017-03-31 00:00:00',1

	-- ============================================= 	
	@PageNo INT = 1
	,@PageSize INT = 20
	,@MSPID INT=0
	,@ClientID INT = 0---191 --- 39 ---- J & J
	,@StartDate DATETIME = NULL-- '2017-01-01 00:00:00'
	,@EndDate DATETIME =  NULL--'2017-03-31 00:00:00'
	,@CompanyID TINYINT = 1
	
AS
BEGIN
	BEGIN TRY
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
		DECLARE @ClientIDs varchar(250)

		IF(@MSPID > 0 and @MSPID is not null)
		BEGIN
			IF(@ClientID=0 OR @ClientID IS NULL)
			BEGIN
				SELECT @ClientIDs = coalesce(@ClientIDs + ', ', '') + cast(ClientID as nvarchar(5))
				from ClientMaster WITH(NOLOCK) WHERE MSPMasterID=@MSPID
			END
			ELSE 
			BEGIN
				SELECT @ClientIDs = @ClientID  --coalesce(@ClientIDs + ', ', '') + cast(@ClientID as nvarchar(5))
			END
		END
		ELSE IF(@MSPID = 0 OR @MSPID IS NULL)
		BEGIN
			IF(@ClientID=0 OR @ClientID IS NULL)
			BEGIN
				SELECT @ClientIDs = null
				--coalesce(@ClientIDs + ', ', '') + cast(ClientID as nvarchar(5))
				--from ClientMaster WITH(NOLOCK) WHERE IsActive = 1
			END
			ELSE 
			BEGIN
				SELECT @ClientIDs = @ClientID  --coalesce(@ClientIDs + ', ', '') + cast(@ClientID as nvarchar(5))
			END

		END

		 
		  DECLARE @IsClient INT=0
             IF (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND @ClientIDs <> '""')
				BEGIN
					SET	@IsClient = 1;
				END
		   


	   IF @ClientIDs IS NOT NULL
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
			IF OBJECT_ID('tempdb..#AvailableIds') IS NOT NULL
			    BEGIN
				    DROP TABLE #AvailableIds
			    END
			IF OBJECT_ID('tempdb..#NotAvailableIds') IS NOT NULL
			    BEGIN
				    DROP TABLE #NotAvailableIds
			    END
			IF OBJECT_ID('tempdb..#SCPointsCal') IS NOT NULL
			    BEGIN
				    DROP TABLE #SCPointsCal
			    END

			
			CREATE Table #AvailableIds(CID INT)

				--IDs available in Score Card Category
			INSERT INTO #AvailableIds
			SELECT Distinct data  FROM DBO.Split(@ClientIDs, ',')
			INNER JOIN ScoreCardCategory SCC WITH(NOLOCK)  ON data=Scc.ClientID

			--IDs not available in score card category
			CREATE Table #NotAvailableIds(CID INT)

			INSERT INTO #NotAvailableIds
			SELECT  data  FROM DBO.Split(@ClientIDs, ',')
			LEFT JOIN ScoreCardCategory SCC ON data=39
			Where Scc.ClientID IS NULL

			--SELECT * from #AvailableIds
			--SELECT * from #NotAvailableIds

			CREATE TABLE #Cal (ClientID INT,SCCategory VARCHAR(100), SCCDescription VARCHAR(1000),SCCalculation VARCHAR(1000),SCGoals NUMERIC(5,2),SCPoints NUMERIC(5,2))    	
			
			--Insert Data for  available Ids
				

			DECLARE @CountNotavailabe INT,@CountAvailable INT
			SET @CountNotavailabe=(SELECT Count(*) FROM #NotAvailableIds)
			SET @CountAvailable=(SELECT Count(*) FROM #AvailableIds)

			IF(@CountNotavailabe > 0)
			BEGIN
				--Insert Data for Non available Ids
				INSERT INTO #Cal (ClientID,SCCategory,SCCDescription,SCCalculation,SCGoals,SCPoints)
			 
				SELECT  NAID.CID ,
						SCCategory,
						SCCDescription,
						SCCalculation,
						SCGoals,SCPoints						
				FROM ScoreCardCategory SCC WITH(NOLOCK) 
				INNER JOIN ScoreCardCalculation SCal WITH(NOLOCK) ON SCC.ScoreCardCategoryID = Scal.ScoreCardCategoryID
				LEFT JOIN #NotAvailableIds NAID  WITH(NOLOCK) ON SCC.ClientID=39	--DEFAULT VALUES TAKEN OF J&J								
				WHERE  SCC.CompanyID=@CompanyID
			END

			IF(@CountAvailable > 0)
			BEGIN
				INSERT INTO #Cal (ClientID,SCCategory,SCCDescription,SCCalculation,SCGoals,SCPoints)
				 SELECT  AID.CID ,
						SCCategory,
						SCCDescription,
						SCCalculation,
						SCGoals,
						SCPoints						
				FROM ScoreCardCategory SCC WITH(NOLOCK) 
				INNER JOIN ScoreCardCalculation SCal WITH(NOLOCK)
				ON SCC.ScoreCardCategoryID = Scal.ScoreCardCategoryID
				LEFT JOIN #AvailableIds AID WITH(NOLOCK)  ON SCC.ClientID=AID.CID								
				WHERE SCC.CompanyID=@CompanyID
				AND AID.CID IS NOT NULL		
			END
		--SELECT * from #Cal

		Create Table #TRequirementIDs(RequirementID INT )
			Create Clustered Index IX_TRequirementIDs_RequirementID on #TRequirementIDs(RequirementId desc)

			INSERT INTO #TRequirementIDs(RequirementID)
		
			Select RM.RequirementID from RequirementMaster RM WITH(NOLOCK) INNER JOIN RequirementDates RD WITH(NOLOCK) ON RM.RequirementID  = RD.RequirementID
				Where CAST( RD.CreatedDate AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate, RD.CreatedDate) AS DATE)
									AND CAST(ISNULL(@EndDate, RD.CreatedDate) AS DATE)	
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
												--AND CAST(MS.ActionTakenDate AS   DATE) BETWEEN CAST(ISNULL(TM.StartDate, MS.ActionTakenDate) AS DATE) AND CAST(ISNULL(TM.EndDate, MS.ActionTakenDate) AS DATE)			 
												AND  S.RequirementID = TM.RequirementID
												AND MS.CompanyID=@CompanyID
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
												--AND CAST(MS.ActionTakenDate AS      DATE) BETWEEN CAST(ISNULL(TM.StartDate, MS.ActionTakenDate) AS DATE) AND CAST(ISNULL(TM.EndDate, MS.ActionTakenDate) AS DATE)
												AND  S.RequirementID = TM.RequirementID
												AND MS.CompanyID=@CompanyID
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
												
											AND S.RequirementID = TM.RequirementID
											AND MS.CompanyID=@CompanyID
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
										AND MS.CompanyID=@CompanyID
									)
					
					 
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
									
									AND  S.RequirementID = RM.RequirementID
									AND MS.CompanyID=@CompanyID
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
										
										AND S.RequirementID = RM.RequirementID
										AND MS.CompanyID=@CompanyID) as xx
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
									
									AND  S.RequirementID = RM.RequirementID
									AND MS.CompanyID=@CompanyID)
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
							OAM.HiringStatusID = 3
							AND SS.ActionID =  7 								
							AND Ms.ActionTaken = 7
							and cm.ClientID<>110
							AND RM1.RequirementID = RM.RequirementID
							AND MS.CompanyID=@CompanyID)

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
												
						AND CLI.ClientID <> 110
						AND RM1.RequirementID =   RM.RequirementID
						AND MS.CompanyID=@CompanyID)

				

					,RM.RequirementCode
					,CM.ClientID
					,CM.ClientName
					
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
							
							(@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ',')))
						
						)
					AND SM.StatusID not in (7,10,5)
					
				ORDER BY RM.RequirementID desc;
				
		;WITH Competitiveness AS (
				SELECT ClientID, AVG(SubmissionBillRate) as Competitiveness
				FROM #T Where 
				 Submission <> 0 and CreatedDate >= @StartDate and CreatedDate <= @EndDate
				 GROUP BY ClientID

				),
		PositionOpened AS (
				SELECT ClientID,( Sum(PositionsOpened) - (Select Count(1) from #T Where Submission = 0 and CreatedDate >= @StartDate and CreatedDate <= @EndDate)  )  as PositionOpen
				FROM #T Where 
				 CreatedDate >= @StartDate and CreatedDate <= @EndDate
				 GROUP BY ClientID
				),
		ResponseRate AS(
		SELECT t.ClientID,
		((PO.PositionOpen * 100) /  CASE WHEN Sum(PositionsOpened) > 0 THEN Sum(PositionsOpened) ELSE 1 END ) as ResponseRate
		 from #T t
		 INNER JOIN PositionOpened PO ON  t.ClientID=PO.ClientID
		 Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
		 GROUP BY t.ClientID,PO.PositionOpen
		),
		

		ShortlistRate AS (
				SELECT ClientID,
				((Sum(Shortlisted) * 100) /  CASE WHEN Sum(PositionsOpened) > 0 THEN Sum(PositionsOpened) ELSE 1 END ) As ShortlistRate
				FROM #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
				GROUP BY ClientID),
		InterviewRate AS (
				SELECT ClientID,
				((Sum(Interview) * 100) /  CASE WHEN Sum(PositionsOpened) > 0 THEN Sum(PositionsOpened) ELSE 1 END) As InterviewRate 
				from #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
				GROUP BY ClientID),

		HiteRate AS (
				SELECT ClientID,
				((Sum(OfferAccepted) * 100) / CASE WHEN Sum(PositionsOpened) > 0 THEN Sum(PositionsOpened) ELSE 1 END ) as HitRate 
				FROM #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
				GROUP BY ClientID),
		FalseStart AS (
		SELECT ClientID,
		((Sum(NotHired) * 100) / CASE WHEN Sum(OfferAccepted) > 0 THEN Sum(OfferAccepted) ELSE 1 END ) As FalseStart
		FROM #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
		GROUP BY ClientID),

		Assignment AS (	
		SELECT ClientID,
		100 - ((Sum(Concluded) * 100) / CASE WHEN Sum(Hired) > 0 THEN Sum(Hired) ELSE 1 END) as Assignment
		FROM #T Where CreatedDate >= @StartDate and CreatedDate <= @EndDate
		GROUP BY ClientID)

				SELECT CM.ClientID,				
				ResponseRate,
				ShortlistRate,
				InterviewRate,
				HitRate,
				FalseStart,
				Assignment,
				Competitiveness,
				PositionOpen	
				INTO #SCPointsCal		
				FROM ClientMaster CM 
				LEFT JOIN Competitiveness CT ON CM.ClientID=CT.ClientID
				LEFT JOIN PositionOpened PO ON CT.ClientID=PO.ClientID
				LEFT JOIN ResponseRate RR ON PO.ClientID=RR.ClientID
				LEFT JOIN ShortlistRate SR ON RR.ClientID=SR.ClientID
				LEFT JOIN InterviewRate IR ON SR.ClientID=IR.ClientID
				LEFT JOIN HiteRate HR ON IR.ClientID=HR.ClientID
				LEFT JOIN FalseStart FS ON HR.ClientID=FS.ClientID
				LEFT JOIN Assignment A ON FS.ClientID=A.ClientID
				WHERE 
						(
							
							(@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND CM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ',')))
						
						)

		;WITH Scores AS (Select 
						SPC.ClientID,
						CompanyName=(SELECT ClientName FROM ClientMaster WHERE ClientID = SPC.ClientID ),
						ResponseRate=ISNULL(Convert(decimal(8,2),SPC.ResponseRate),0.00) , 
						ResponseScore=(SELECT CASE WHEN SPC.ResponseRate IS NULL OR SPC.ResponseRate=0.00 THEN 0.00
						ELSE
							Case When SPC.ResponseRate < SCPoints then
									ISNULL(Convert(decimal(8,2),((SCGoals * SPC.ResponseRate) /	SCPoints))	,0.00)			
								else
									ISNULL((Convert(decimal(8,2),SCGoals)),0.00)
								end 
								END
								FROM #Cal C
								Where PATINDEX('%Response%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID
								),						
						
						ShortlistRate=ISNULL(Convert(decimal(8,2),SPC.ShortlistRate),0.00) , 
						ShortlistScore=(SELECT 
						CASE WHEN SPC.ShortlistRate IS NULL OR SPC.ShortlistRate=0.00 THEN 0.00
						ELSE						
						Case When SPC.ShortlistRate < SCPoints then
									ISNULL(Convert(decimal(8,2),((SCGoals * SPC.ShortlistRate) /	SCPoints)),0.00)				
								else
									ISNULL((Convert(decimal(8,2),SCGoals)),0.00)
								end 
							END
								FROM #Cal C
								Where PATINDEX('%Shortlist%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID
								),
						InterviewRate=ISNULL(Convert(decimal(8,2),SPC.InterviewRate),0.00) , 
						InterviewScore=(SELECT CASE WHEN SPC.InterviewRate IS NULL OR SPC.InterviewRate=0.00 THEN 0.00
						ELSE						
						Case When SPC.InterviewRate < SCPoints then
									ISNULL(Convert(decimal(8,2),((SCGoals * SPC.InterviewRate) /	SCPoints)),0.00)				
								else
									ISNULL((Convert(decimal(8,2),SCGoals)),0.00)
								end 
							END
								FROM #Cal C
								Where PATINDEX('%Interview%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID
								),
						HitRate=ISNULL(Convert(decimal(8,2),SPC.HitRate),0.00) , 
						HitScore=(SELECT CASE WHEN SPC.HitRate IS NULL OR SPC.HitRate=0.00 THEN 0.00
						ELSE					
							
						 CASE WHEN SPC.HitRate IS NULL OR SPC.HitRate=0.00 THEN 0.00 ELSE
								Case When SPC.HitRate < SCPoints then
									ISNULL(Convert(decimal(8,2),((SCGoals * SPC.HitRate) /	SCPoints)),0.00)				
								else
									ISNULL((Convert(decimal(8,2),SCGoals)),0.00)
								end 
								END
							END
								FROM #Cal C
								Where PATINDEX('%Hit%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID
								),
						FalseStartRate=ISNULL(Convert(decimal(8,2),SPC.FalseStart),0.00) , 
						FalseStartScore=(SELECT Top 1 CASE WHEN SPC.FalseStart IS NULL OR SPC.FalseStart=0.00 THEN 0.00
						ELSE					
							
						 CASE WHEN SPC.FalseStart IS NULL OR SPC.FalseStart=0.00 THEN 0.00
						  ELSE
								Case When SPC.FalseStart < SCPoints then
									ISNULL(Convert(decimal(8,2),((SCGoals * SPC.FalseStart) /	SCPoints)),0.00)				
								else
									ISNULL((Convert(decimal(8,2),SCGoals)),0.00)
								end 
								END
							END
								FROM #Cal C
								Where PATINDEX('%False%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID
								),
						AssignmentCompletionRate=ISNULL(Convert(decimal(8,2),SPC.Assignment),0.00) , 
						AssignmentCompletionScore=(SELECT CASE WHEN SPC.Assignment IS NULL OR SPC.Assignment=0.00 THEN 0.00
						ELSE							
						Case When SPC.Assignment < SCPoints then
									ISNULL(Convert(decimal(8,2),((SCGoals * SPC.Assignment) /	SCPoints)),0.00)				
								else
									ISNULL((Convert(decimal(8,2),SCGoals)),0.00)
								end 
							END
								FROM #Cal C
								Where PATINDEX('%Assignment%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID
								),
						CompetitivenessRate=ISNULL(Convert(decimal(8,2),SPC.Competitiveness),0.00) , 
						CompetitivenessScore=(SELECT CASE WHEN SPC.Competitiveness IS NULL OR SPC.Competitiveness=0.00 THEN 0.00
						ELSE							
						
						Case When SPC.Competitiveness < SCPoints then
									ISNULL(Convert(decimal(8,2),((SCGoals * SPC.Competitiveness) /	SCPoints)),0.00)				
								else
									ISNULL((Convert(decimal(8,2),SCGoals)),0.00)
								end
							END 
								FROM #Cal C
								Where PATINDEX('%Competitiveness%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID
								),
						IsResponseScoreAchieved=(SELECT CASE WHEN  SPC.ResponseRate > SCPoints THEN 1 ELSE 0 END FROM #Cal C
								Where PATINDEX('%Response%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID ),
						IsShortlistScoreAchieved=(SELECT CASE WHEN  SPC.ShortlistRate > SCPoints THEN 1 ELSE 0 END FROM #Cal C
								Where PATINDEX('%Shortlist%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID ),
						IsInterviewScoreAchieved=(SELECT CASE WHEN  SPC.InterviewRate > SCPoints THEN 1 ELSE 0 END FROM #Cal C
								Where PATINDEX('%Interview%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID ),
						IsHitRScoreAchieved=(SELECT CASE WHEN  SPC.HitRate > SCPoints THEN 1 ELSE 0 END FROM #Cal C
								Where PATINDEX('%Hit%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID ),
							
						IsFalseStartScoreAchieved=(SELECT Top 1 CASE WHEN  SPC.FalseStart > SCPoints THEN 1 ELSE 0 END FROM #Cal C
								Where PATINDEX('%False%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID ),
						IsAssignmentCompletionScoreAchieved=(SELECT CASE WHEN  SPC.Assignment > SCPoints THEN 1 ELSE 0 END FROM #Cal C
								Where PATINDEX('%Assignment%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID ),
						IsCompetitivenessScoreAchieved=(SELECT CASE WHEN  SPC.Competitiveness > SCPoints THEN 1 ELSE 0 END FROM #Cal C
								Where PATINDEX('%Competitiveness%', LTRIM(RTRIM(SCCategory))) >= 1
								AND C.ClientID=SPC.ClientID )
							
				FROM #SCPointsCal SPC WITH(NOLOCK)
				)
				SELECT * ,@MSPID as MSPID,
				TotalScore=(ResponseScore+ShortlistScore+InterviewRate+HitScore+
				FalseStartScore+AssignmentCompletionScore+CompetitivenessScore),
				MSPName=(SELECT MSPName From MSPMaster WITH(NOLOCK) where MSPMasterID=@MSPID),
				Count(0) Over() as TotalCount 
				from Scores S
							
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

