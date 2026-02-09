
CREATE PROCEDURE [usp_Incentive_Calc_Report]
	/*
	Author		:	Nikita
	Update date	:	24-Aug-2014
	Description	:	Get Incentive Calc Report details...................
 	Parameters	:	Exec [usp_Incentive_Calc_Report]  '2017-01-01','2017-03-01',0, 0,0,347
*/
--DECLARE	
     @StartDate DATETIME = NULL ----'2018-01-01'
	,@EndDate DATETIME = NULL ----'2018-03-01'
	,@UserID INT = 0
	,@PaymentOption INT = 0
	,@ClientID INT = 0
	,@LoggedInUserID INT= 0 ----347
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		--if start date or end date is not given get current quarter data 
		IF @StartDate IS NULL
			SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0) --startdate of current quarter

		IF @EndDate IS NULL
			SET @EndDate = DATEADD(dd, - 1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0)) --enddate of current quarter
		
		DECLARE @LoggedInRole int =0
		
		--DECLARE @tblUserID TABLE (
		--		UserID INT
		--		)
		IF OBJECT_ID('tempdb..#tblUserID')IS NOT NULL
		  BEGIN
			 DROP TABLE #tblUserID
		  END

		CREATE TABLE #tblUserID(UserID INT)

		--IF(@UserID=0 or @UserID is null)
			select @LoggedInRole=RoleID from UserMaster WITH (NOLOCK) where UserID=@LoggedInUserID
		

		if(@LoggedInRole not in(1,2,5,6,7,9,17))
		begin
			;WITH q
			AS (
				SELECT ReportAuthorityID, UserID, ParentUserID
				FROM UserReportAuthority WITH (NOLOCK) 
				WHERE ParentUserID = @LoggedInUserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate
				
				UNION ALL
				SELECT m.ReportAuthorityID, m.UserID, m.ParentUserID
				FROM UserReportAuthority m WITH (NOLOCK) 
				JOIN q ON m.ParentUserID = q.UserID
				)
			INSERT INTO #tblUserID
			Select UserID from
			(SELECT q.UserID
					FROM q WITH (NOLOCK) 
			Union 
			select @LoggedInUserID)m

			
		end
		
		;WITH RET
		AS (
			SELECT MS.CreationDate AS TransactionDate
				,S.CandidateID
				,ISNULL(nullif(CONCAT (CM.FirstName,' ',NULLIF(CONCAT (CM.LastName,' '), ' ')), ''), CM.EMAIL) AS Candidate
				,CLM.ClientName AS Client
				,S.RequirementID
				,RM.RequirementCode
				,JTM.JobTitleText AS JobTitle
				,Stages=AM.ActionName + 
					CASE 
						WHEN MS.ActionTaken = 5
							THEN ':' + IRM.InterviewResultText
						WHEN MS.ActionTaken = 7
							THEN CASE 
									WHEN oam.HiringStatusID IN (2)
										THEN ':' + isnull(EPSM.EmploymentProjectStatusText, hsm.HiringStatusText)
									ELSE ':' + hsm.HiringStatusText
									END
						ELSE ''
					END 
				,IncentiveAmount=CASE 
									WHEN (MS.ActionTaken = 7) --OFFER ACCEPTED
										THEN (CASE 
												  WHEN oam.HiringStatusID IN (2) 
															AND OAM.OfferAcceptedStartDate <= GETDATE() 
															AND ((EPSM.EmploymentProjectStatusMasterID IN (6,8) AND datediff(DD, OAM.OfferAcceptedStartDate, OAM.OfferAcceptedEndDate) >= 30) --For Terminate/resignation should complete 30 days 
																OR (EPSM.EmploymentProjectStatusMasterID NOT IN (6,8) OR EPSM.EmploymentProjectStatusMasterID IS NULL )
															)
															THEN (CASE	WHEN (OAM.BillRateFromClient - OAM.PayRateToCandidate) <= 8
																	THEN 2500.00
																WHEN (OAM.BillRateFromClient - OAM.PayRateToCandidate) > 8 AND (OAM.BillRateFromClient - OAM.PayRateToCandidate) <=15
																	THEN 4500.00
																WHEN (OAM.BillRateFromClient - OAM.PayRateToCandidate) > 15 AND (OAM.BillRateFromClient - OAM.PayRateToCandidate) <=30
																	THEN 6000.00
																WHEN (OAM.BillRateFromClient - OAM.PayRateToCandidate) > 30 AND (OAM.BillRateFromClient - OAM.PayRateToCandidate) <50
																	THEN 8000.00
																WHEN (OAM.BillRateFromClient - OAM.PayRateToCandidate) >=50 
																	THEN 10000.00
															 ELSE 2500.00
															  END
															)
												   ELSE 500.00
														--THEN (CASE 
														--			WHEN (OAM.BillRateFromClient - OAM.PayRateToCandidate) >= 8
														--				THEN 4500.00
														--			ELSE 2000.00
														--	  END
														--	)
												  -- ELSE 500.00
												END)
									WHEN (MS.ActionTaken = 6) --OFFER Recieved
										THEN 500.00
									WHEN (MS.ActionTaken = 5 
											AND ITM.InterviewAppeal = 2
											AND ITM.InterviewDateTime <= GETDATE()
											AND ITM.InterviewResultID IN (3,4)
											) --INTERVIEW
										THEN 500.00
									ELSE 0.00
								  END 
				,PClauses=CASE 
							WHEN (MS.ActionTaken = 5) --Interview
								THEN CASE 
										WHEN ITM.InterviewDateTime > GETDATE() OR ITM.InterviewAppeal NOT IN (2)
											THEN 'NA(PC#4)'
										WHEN ITM.InterviewResultID NOT IN (3,4) --for interview result not either completed,not passed out
											THEN 'NA(PC#6)'
										END
							WHEN (MS.ActionTaken = 7 
									AND (oam.HiringStatusID IN (2) 
														AND OAM.OfferAcceptedStartDate > GETDATE()))
								THEN 'NA(PC#2)'
							END 
				,UM.UserID
				,UM.DisplayUserName AS UserName
				,S.SelectionID
				,ICT.IsPaid
				,ICT.IsApproved
				,UnpaidIncentive=case when (dateadd(MONTH,8, TUAF.UserActiveFromDate)>Getdate()
											AND dateadd(MONTH, 6, TUAF.UserActiveFromDate)<=GETDATE())
								then 1 
								else 0 end
			FROM SingleSelection SS WITH (NOLOCK)
			INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID
				AND (MS.ActionTaken = case when SS.ActionID IN (5,6,7) then ss.ActionID else 5 end)
			INNER JOIN (
				SELECT um.UserID
					,SelectionID
				FROM MultipleSelection ms WITH (NOLOCK)
				INNER JOIN UserMaster UM WITH (NOLOCK) ON ms.UserID = um.UserID and um.UserID<>55 
				WHERE ms.ActionTaken = 3
				) submissionMS ON submissionMS.SelectionID = S.SelectionID
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = submissionMS.UserID
			INNER JOIN (Select UserID,MAX(UserActiveFromDate) as UserActiveFromDate 
								from UserActiveFrom WITH (NOLOCK) GROUP BY UserID
						)as TUAF ON TUAF.UserID=UM.UserID 

			--FOR OFFER ACCEPTED
			LEFT JOIN OfferAcceptedTXN OATXN WITH (NOLOCK) ON OATXN.MultipleSelectionID = MS.MultipleSelectionID
			LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OATXN.OfferAcceptedID
			LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OATXN.OfferAcceptedTXNID
			--LEFT  JOIN Employment EMP WITH (NOLOCK)  ON EMP.EmploymentOATXNID=EOAT.EmploymentOATXNID
			LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
			LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
			LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
			--FOR INTERVIEW 
			LEFT JOIN InterviewTXN ITXN WITH (NOLOCK) ON ITXN.MultipleSelectionID = MS.MultipleSelectionID
			LEFT JOIN InterviewMaster ITM WITH (NOLOCK) ON ITM.InterviewID = ITXN.InterviewID
			LEFT JOIN InterviewResultMaster IRM WITH (NOLOCK) ON IRM.InterviewResultID = ITM.InterviewResultID
			--RELATIVE DATA
			LEFT JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = MS.ActionTaken
			LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
			LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
			LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
			LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
			LEFT JOIN IncentiveConfirmationTxn ICT WITH (NOLOCK) ON ICT.SelectionID = S.SelectionID
			
			WHERE UM.UserID = CASE 
					WHEN @UserID <> 0
						THEN @UserID
					ELSE UM.UserID
					END --IF USERID NOT GIVEN GET INCENTIVE FOR ALL USERS
				AND ((@LoggedInRole in(2) and RM.RequirementID in(select RequirementID from RequirementUserTxn WITH (NOLOCK) where AccountManager=@LoggedInUserID ))
				      or(@LoggedInRole not in(2) and 1=1 ))				
				AND MS.CreationDate >= @StartDate
				AND MS.CreationDate < dateadd(day, 1, @EndDate)
				AND RM.ClientID = CASE 
					WHEN @ClientID <> 0
						THEN @ClientID
					ELSE RM.ClientID
					END --FOR GIVEN CLIENT
				AND UM.RoleID <> 15 --Not for Traniee role
				AND UM.IsActive = 1 --USER STATUS=ACTIVE
				--AND dateadd(MONTH, 6, TUAF.UserActiveFromDate)<=GETDATE()--TO REMOVE CONCEPT OF PAID/UNPAID
				AND SS.ActionID>4
				AND ((@LoggedInRole not in(1,2,5,6,7,9,17) and UM.UserID in( select Userid from #tblUserID))
					  or(@LoggedInRole  in(1,2,5,6,7,9,17) and 1=1))

			)
		SELECT rt.TransactionDate
			,rt.CandidateID
			,rt.Candidate
			,rt.Client
			,rt.RequirementID
			,rt.RequirementCode
			,rt.JobTitle
			,rt.Stages
			,rt.IncentiveAmount
			,rt.PClauses
			,rt.UserID
			,rt.UserName
			,t.Total
			,rt.IsPaid
			,rt.IsApproved
			,rt.SelectionID
			,rt.UnpaidIncentive
			,Count(1)Over() TotalCount
		FROM RET rt  WITH (NOLOCK) 
		INNER JOIN (
			SELECT UserID
				,sum(IncentiveAmount) AS Total
			FROM RET  WITH (NOLOCK) 
			GROUP BY UserID
			) t ON t.UserID = rt.UserID
		ORDER BY rt.UserName ASC
		  Option(recompile)
			 
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

