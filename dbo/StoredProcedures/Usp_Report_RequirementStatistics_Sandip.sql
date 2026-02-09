
CREATE PROCEDURE [Usp_Report_RequirementStatistics_Sandip] 
 /*
--	Author: Sandip Patel
--	Created On : 30-09-2015
--	Decription : Report summsry of Requirement Statistics...
--	Parameters : Exec Usp_Report_RequirementStatistics 1, 100, 147, '2010-07-01 00:00:00', '2015-09-01 00:00:00'
		Exec Usp_Report_RequirementStatistics 1, 2000, 0, '2016-05-01 00:00:00', '2016-05-31 00:00:00'
 */
--Declare	
	@PageNo INT = 1
	,@PageSize INT = 2000
	,@ClientID INT = null
	,@ClientAccountID INT = NULL -- Added by Nehal 
	,@StartDate DATETIME =   NULL --'2017-05-25 00:00:00.000'
	,@EndDate DATETIME =  NULL --'2017-05-26 00:00:00.000'
AS
BEGIN
	BEGIN TRY
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
			SET NOCOUNT ON;
			
		if @ClientID=0
		BEGIN 
		  set @ClientID=null
		END

		if @ClientAccountID=0
		BEGIN 
		  set @ClientAccountID=null
		END
		
		IF @PageSize IS NULL
			SET @PageSize = 20

		DECLARE @firstRecord INT = (@pageNo - 1) * @pageSize , @TCount INT = 0
	 	
		 

		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = dateadd(month, - 6, GETDATE())

			IF @EndDate IS NULL
			   BEGIN
				   SET @EndDate = GETDATE()
			   END;
		END

		--DECLARE @TRequirementIDs table (RequirementID INT) 
			
			--IF OBJECT_ID('tempdb..#TRequirementIDs') IS NOT NULL
			--BEGIN
			--	DROP TABLE #TRequirementIDs
			--END


			
			--Create Table #TRequirementIDs(
			--	RequirementID INT )
			--Create Clustered Index IX_TRequirementIDs_RequirementID on #TRequirementIDs(RequirementId desc)
			
			
			--INSERT INTO #TRequirementIDs(RequirementID)
;WITH TRequirementIDs
as(
		 
		    SELECT     S.RequirementID FROM  MultipleSelection MS WITH  (NOLOCK)
				    CROSS APPLY (Select  RequirementID from Selection WITH(NOLOCK) where SelectionID = ms.SelectionID) s
				    WHERE CAST(MS.ActionTakenDate AS DATE) between  CAST(@StartDate as DATE)
					    and   CAST(@EndDate AS DATE)
		   UNION 		
		   --SELECT   S.RequirementID FROM MultipleSelection MS WITH (NOLOCK)
					--   INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					--   INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID and S.SelectionID = ms.SelectionID
					--   INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					--   INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					--   INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
					--   LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					--   WHERE SS.ActionID = 7
					--	   AND Ms.actionTaken = 7
					--	   AND OAM.HiringStatusID = 2
					--	   AND CAST( ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE) 
					--						   BETWEEN  CAST(@StartDate AS DATE)
					--							   AND CAST(@EndDate AS DATE)
		  SELECT  S.RequirementID FROM  MultipleSelection MS WITH  (NOLOCK)
				    INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
						  CROSS APPLY (Select RequirementID from Selection WITH  (NOLOCK) where  Selection.SelectionID = ms.SelectionID) S
						  CROSS APPLY (SELECT OfferAcceptedTXNID,OfferAcceptedID FROM  dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) WHERE OAT.MultipleSelectionID = MS.MultipleSelectionID) OATXN
						  CROSS APPLY (SELECT OfferAcceptedStartDate, HiringStatusID FROM  dbo.OfferAcceptedMaster AS OAT WITH (NOLOCK) WHERE OAT.OfferAcceptedID = OATXN.OfferAcceptedID ) OAM
						  CROSS APPLY (SELECT EmploymentOATXNID FROM  dbo.EmploymentOfferAcceptedTXN AS EOATXN WITH (NOLOCK) WHERE EOATXN.OfferAcceptedTXNID = OATXN.OfferAcceptedTXNID ) EOATXN1
						  OUTER APPLY (SELECT EmploymentStartDate FROM  dbo.Employment AS E WITH (NOLOCK) WHERE E.EmploymentOATXNID = EOATXN1.EmploymentOATXNID
						  ) E1 
					WHERE  SS.ActionID = 7
					   AND  Ms.actionTaken = 7 
					   AND OAM.HiringStatusID = 2 
					   AND CAST( ISNULL(E1.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE) 
	 						 BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)


		  UNION 		
		  --SELECT   S.RequirementID FROM InterviewMaster IM WITH (NOLOCK)
				--	   INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
				--	   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
				--	   INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				--	   INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID and SS.SelectionID = ms.SelectionID
				--	   WHERE 
				--	    SS.ActionID >=  5 and MS.ActionTaken = 5
				--				   and SS.ActionID not IN (8,9,10)
				--	   and CAST( IM.InterviewDateTime AS DATE) 
				--					   BETWEEN  CAST(@StartDate AS DATE)
				--						   AND CAST(@EndDate AS DATE)	
		  SELECT RequirementID FROM  InterviewMaster IM WITH (NOLOCK)
		  CROSS APPLY (Select MultipleSelectionID from InterviewTXN  WITH (NOLOCK) where  InterviewTXN.InterviewID  = IM.InterviewID) iTxn
		  CROSS APPLY (SELECT ActionTaken, SelectionID FROM  dbo.MultipleSelection M WITH (NOLOCK) WHERE iTxn.MultipleSelectionID = M.MultipleSelectionID) MS
		  CROSS APPLY (SELECT ActionID  FROM  dbo.SingleSelection AS S WITH (NOLOCK) WHERE S.SelectionID = MS.SelectionID) SS
		  CROSS APPLY (SELECT RequirementID FROM  dbo.Selection AS SL WITH (NOLOCK) WHERE SL.SelectionID = MS.SelectionID) SLC
				WHERE   SS.ActionID IN (5,6,7) 
					   AND  Ms.actionTaken = 5 
				and CAST( IM.InterviewDateTime AS DATE) 
					   BETWEEN  CAST(@StartDate AS DATE)
							 AND CAST(@EndDate AS DATE)				


		--), 
		--;WITH  TRequirementIDs as (	 
			--Select @TCount =  Count(T.RequirementID) FROM #TRequirementIDs  T inner join  RequirementMaster RM WITH(NOLOCK) on T.RequirementID = RM.RequirementID 
			--	LEFT OUTER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
			--	LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CM.ClientAccountTypeID = CAT.ClientAccountTypeID
			--		Where (
			--				((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)
			--					OR
			--				((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)
			--			)
		 --				and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CM.ClientAccountTypeID = @ClientAccountID)
			--				OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))

		)

		--Select * from TRequirementIDs
				SELECT TM.RequirementID,
					Assessment = (SELECT COUNT(MS.MultipleSelectionID)
									FROM MultipleSelection MS WITH (NOLOCK)				
									CROSS APPLY (Select RequirementID from Selection WITH(NOLOCK) WHERE SelectionID = MS.SelectionID and RequirementID = TM.RequirementID) S
									WHERE MS.ActionTaken = 1
											AND CAST( MS.ActionTakenDate AS DATE) BETWEEN  CAST( @StartDate AS DATE)
											AND CAST( @EndDate AS DATE)			 
										)
					,Prospective = (SELECT COUNT(MS.MultipleSelectionID)
									FROM MultipleSelection MS WITH (NOLOCK)				
									CROSS APPLY (Select RequirementID from Selection WITH(NOLOCK) WHERE SelectionID = MS.SelectionID and RequirementID = TM.RequirementID) S
									WHERE MS.ActionTaken = 2
											AND CAST( MS.ActionTakenDate AS DATE) BETWEEN  CAST( @StartDate AS DATE)
											AND CAST( @EndDate AS DATE)			 
										) 				
					    ,ReadyToSubmit = (SELECT COUNT(S.SelectionID)
									    FROM Selection S WITH (NOLOCK)				
									    CROSS APPLY (Select MultipleSelectionID from MultipleSelection WITH(NOLOCK) WHERE SelectionID = S.SelectionID 
											 AND CAST( ActionTakenDate AS DATE)  BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
											 AND ActionTaken = 3
											 ) MS
									    CROSS APPLY (Select SM.SubmissionStatus from dbo.SubmissionTXN ST WITH (NOLOCK) 
														  INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
													WHERE MultipleSelectionID = MS.MultipleSelectionID) STT
											 WHERE S.RequirementID = TM.RequirementID AND STT.SubmissionStatus = 1
					 						 )
					,Submission = (SELECT  COUNT(S.RequirementID) FROM  MultipleSelection MS WITH  (NOLOCK)
								    CROSS APPLY (SELECT SubmissionID FROM  dbo.SubmissionTXN AS OAT WITH (NOLOCK) WHERE OAT.MultipleSelectionID = MS.MultipleSelectionID) OATXN
								    CROSS APPLY (SELECT SubmissionStatus FROM  dbo.SubmissionMaster AS SM WITH (NOLOCK) WHERE SM.SubmissionID = OATXN.SubmissionID) SBM
								    CROSS APPLY (SELECT SelectionID, SLS.ActionID FROM  dbo.SingleSelection AS SLS WITH (NOLOCK) WHERE SLS.SelectionID = MS.SelectionID) SS
								    CROSS APPLY (SELECT RequirementID FROM  dbo.Selection AS SE WITH (NOLOCK) WHERE SE.SelectionID = MS.SelectionID AND SS.SelectionID = SE.SelectionID) S
							  WHERE  SS.ActionID >= 3
								AND  Ms.actionTaken = 3
								AND SBM.SubmissionStatus = 2
								AND CAST( MS.ActionTakenDate AS DATE) 
															  BETWEEN  CAST( @StartDate  AS DATE)
																  AND CAST( @EndDate  AS DATE)
								AND S.RequirementID = TM.RequirementID
							 )
					 ,Shortlisted = (SELECT  COUNT(S.RequirementID) FROM  MultipleSelection MS WITH  (NOLOCK)
								    CROSS APPLY (SELECT MultipleSelectionID FROM  dbo.ShortlistedMaster AS S WITH (NOLOCK) WHERE S.MultipleSelectionID = MS.MultipleSelectionID) SM
								    CROSS APPLY (SELECT SelectionID, SLS.ActionID FROM  dbo.SingleSelection AS SLS WITH (NOLOCK) WHERE SLS.SelectionID = MS.SelectionID) SS
								    CROSS APPLY (SELECT RequirementID FROM  dbo.Selection AS SE WITH (NOLOCK) WHERE SE.SelectionID = MS.SelectionID AND SS.SelectionID = SE.SelectionID) S
							  WHERE  SS.ActionID IN (4,5,6,7)
								AND  Ms.actionTaken = 4
								AND CAST( MS.ActionTakenDate AS DATE) 
															  BETWEEN  CAST( @StartDate  AS DATE)
																  AND CAST( @EndDate  AS DATE)
								AND S.RequirementID = TM.RequirementID
							 )
					 ,Interview =  (SELECT COUNT(0)
									FROM InterviewMaster IM WITH (NOLOCK)
											INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
											INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
											INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
											WHERE 
											  SS.ActionID >=  5 and MS.ActionTaken = 5
																and SS.ActionID not IN (8,9,10)
													and CAST( IM.InterviewDateTime AS DATE) 
																	BETWEEN  CAST(@StartDate AS DATE)
																		AND CAST(@EndDate AS DATE)			 
										AND S.RequirementID = TM.RequirementID
									)
					 ,[OfferReceived] = ( SELECT count(0)
										FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN DBO.OfferReceivedTXN AS ORT WITH(NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN dbo.OfferReceivedMaster AS SM WITH (NOLOCK) ON SM.OfferReceivedID  =  ORT.OfferReceivedID
										WHERE MS.ActionTaken >= 6
											AND (Ss.ActionID NOT IN (8,9,10))
											AND (MS.ActionTaken NOT IN (8,9,10))
											AND CAST( MS.ActionTakenDate AS DATE) 
												BETWEEN  CAST(@StartDate AS DATE)
													AND CAST(@EndDate AS DATE)	
											AND S.RequirementID = TM.RequirementID)
					 
					,[OfferAccepted] = (SELECT COUNT(S.SelectionID) FROM dbo.Selection AS S WITH (NOLOCK)
									INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
									INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
									INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
									INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
									WHERE SS.ActionID = 7
										AND Ms.actionTaken = 7
										AND OAM.HiringStatusID = 1
										AND CAST( OAM.CreatedDate AS DATE) 
											BETWEEN  CAST(@StartDate AS DATE)
												AND CAST(@EndDate AS DATE)		
										AND S.RequirementID = TM.RequirementID)  

					 ,[Hired] = (SELECT COUNT(S.SelectionID) 
								FROM dbo.Selection AS S WITH (NOLOCK)
								INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
								INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
								INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
								INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
								INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
								LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								WHERE SS.ActionID = 7
									AND Ms.actionTaken = 7
									AND OAM.HiringStatusID = 2
									AND CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
											BETWEEN  CAST(@StartDate AS DATE)
												AND CAST(@EndDate AS DATE)
									AND  S.RequirementID = TM.RequirementID)
							

				 

				    ,[NotSubmitted] = (SELECT  COUNT(S.RequirementID) FROM  MultipleSelection MS WITH  (NOLOCK)
											 CROSS APPLY (SELECT MultipleSelectionID FROM  dbo.NotSubmittedMaster AS R WITH (NOLOCK) WHERE R.MultipleSelectionID = MS.MultipleSelectionID) RM
											 CROSS APPLY (SELECT SelectionID, SLS.ActionID FROM  dbo.SingleSelection AS SLS WITH (NOLOCK) WHERE SLS.SelectionID = MS.SelectionID) SS
											 CROSS APPLY (SELECT RequirementID FROM  dbo.Selection AS SE WITH (NOLOCK) WHERE SE.SelectionID = MS.SelectionID AND SS.SelectionID = SE.SelectionID) S
									    WHERE  SS.ActionID >= 8
										  AND  Ms.actionTaken = 8
										  AND CAST( MS.ActionTakenDate AS DATE) 
																	    BETWEEN  CAST( @StartDate  AS DATE)
																		    AND CAST( @EndDate  AS DATE)
										  AND S.RequirementID = TM.RequirementID
									   )

					  
					  ,[Rejected] = (SELECT  COUNT(S.RequirementID) FROM  MultipleSelection MS WITH  (NOLOCK)
								    CROSS APPLY (SELECT MultipleSelectionID FROM  dbo.RejectedMaster AS R WITH (NOLOCK) WHERE R.MultipleSelectionID = MS.MultipleSelectionID) RM
								    CROSS APPLY (SELECT SelectionID, SLS.ActionID FROM  dbo.SingleSelection AS SLS WITH (NOLOCK) WHERE SLS.SelectionID = MS.SelectionID) SS
								    CROSS APPLY (SELECT RequirementID FROM  dbo.Selection AS SE WITH (NOLOCK) WHERE SE.SelectionID = MS.SelectionID AND SS.SelectionID = SE.SelectionID) S
							  WHERE  SS.ActionID >= 9
								AND  Ms.actionTaken = 9
								AND CAST( MS.ActionTakenDate AS DATE) 
															  BETWEEN  CAST( @StartDate  AS DATE)
																  AND CAST( @EndDate  AS DATE)
								AND S.RequirementID = TM.RequirementID
							 )


				    ,[Withdraw] = (SELECT  COUNT(S.RequirementID) FROM  MultipleSelection MS WITH  (NOLOCK)
								    CROSS APPLY (SELECT MultipleSelectionID FROM  dbo.WithdrawMaster AS S WITH (NOLOCK) WHERE S.MultipleSelectionID = MS.MultipleSelectionID) SM
								    CROSS APPLY (SELECT SelectionID, SLS.ActionID FROM  dbo.SingleSelection AS SLS WITH (NOLOCK) WHERE SLS.SelectionID = MS.SelectionID) SS
								    CROSS APPLY (SELECT RequirementID FROM  dbo.Selection AS SE WITH (NOLOCK) WHERE SE.SelectionID = MS.SelectionID AND SS.SelectionID = SE.SelectionID) S
							  WHERE  SS.ActionID >= 10
								AND  Ms.actionTaken = 10
								AND CAST( MS.ActionTakenDate AS DATE) 
															  BETWEEN  CAST( @StartDate  AS DATE)
																  AND CAST( @EndDate  AS DATE)
								AND S.RequirementID = TM.RequirementID
							 )
					,RM.RequirementCode
					,rcm.CityName  as CityName
					,stateMst.StateName as StateName
					,CM.ClientName
					,JTM.JobTitleText
					,CCM.CategoryName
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
					,ISNULL(RD.CreatedDate, RM.CreatedDate) AS CreatedDate
					,AccountManager=UAM.DisplayUserName
					,TeamLead=UTL.DisplayUserName
					,(
						SELECT count(0)
						FROM EmailReceiveFromSvcRequirement WITH(NOLOCK)
						WHERE RequirementID = TM.RequirementID
						) AS InBox
					,(
						SELECT count(0)
						FROM EmailToCandidate WITH(NOLOCK)
						WHERE RequirementID = TM.RequirementID
						) AS OutBox
					,(
						SELECT Count(0)
						FROM CandidateCallConversationTxn WITH(NOLOCK)
						WHERE RequirementID = TM.RequirementID
						) AS CallCount
					 
					,Count(1)Over() as TotalCount
					--,@TCount as TotalCount
					 
					,RR.BillRateFromClient
					,RR.PayRateToCandidate
					,PRM.PayRateTypeText AS PayRateType
					FROM TRequirementIDs TM
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON tm.RequirementID = RM.RequirementID
					LEFT JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = TM.RequirementID
					LEFT JOIN RequirementUserTxn rmTxn WITH(NOLOCK) ON rmTxn.RequirementID = TM.RequirementID
					INNER JOIN RequirementRate RR WITH(NOLOCK) ON RR.RequirementID = TM.RequirementID 
					INNER JOIN PayRateTypeMaster PRM WITH(NOLOCK) ON RR.PayRateTypeID = PRM.PayRateTypeID 
					LEFT JOIN UserMaster UAM WITH(NOLOCK) ON UAM.UserID = rmTxn.AccountManager
					LEFT JOIN UserMaster UTL WITH(NOLOCK) ON UTL.UserID= rmTxn.TeamLead
					LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
					LEFT JOIN CategoryMaster CCM WITH(NOLOCK) ON CCM.CategoryID = RM.CategoryID
					LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
					INNER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID = RST.StatusID
					
					INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
					LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CM.ClientAccountTypeID = CAT.ClientAccountTypeID
					LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID=RM.RequirementID
					LEFT JOIN AddressMaster ram  WITH (NOLOCK) ON ram.AddressID=rl.AddressID
					LEFT JOIN ZIPCodeMaster rzm  WITH (NOLOCK) ON rzm.ZIPCodeID=ram.ZIPCodeID
					LEFT JOIN CityMaster rcm  WITH (NOLOCK) ON rcm.CityID=rzm.CityID
					LEFT JOIN StateMaster stateMst  WITH (NOLOCK) ON rcm.StateID=stateMst.StateID					 
					WHERE 
						(
							((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)
								OR
							((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)
						)
						and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CM.ClientAccountTypeID = @ClientAccountID)
							OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))
				
				ORDER BY  TM.RequirementID DESC
				OFFSET @firstRecord ROWS
				FETCH NEXT @pageSize ROWS Only Option(Recompile);
		 
			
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

