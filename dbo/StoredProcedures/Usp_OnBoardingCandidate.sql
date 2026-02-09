


CREATE PROCEDURE [Usp_OnBoardingCandidate] 
--===============================================
--	Author		:	Nehal and Haresh and Nikita
--	Created date:	28-Aug-2014
--	Description	:	List of On Boarding Candidate ...
--	Parameters	:	Exec [Usp_OnBoardingCandidate]  1,1,150,1 
--  Modify by Sandip Patel. for Records are order by Createddate and ModifyDate as per talk Hareshbhai
--===============================================
	 @OnBoardingFlag INT
	,@PageNo INT = 1
	,@PageSize INT = 10
	,@AccountType INT = 0
	,@OnBoardingExecutive INT = 0
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 10

		DECLARE @firstRecord INT
		--DECLARE @lastRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize 
		--SET @lastRecord = @firstRecord + @pageSize - 1

		DECLARE @HiringStatusID INT

		IF (@OnBoardingFlag = 1)
		BEGIN
			SET @HiringStatusID = 1
		END
		ELSE IF (@OnBoardingFlag = 4)
		BEGIN
			SET @HiringStatusID =3
		END

		IF (@OnBoardingFlag = 1 or @OnBoardingFlag=4)
		BEGIN
			--	;
			--WITH ctePage
			--AS (
				SELECT ROW_NUMBER() OVER (
						ORDER BY S.SelectionID
						) AS RecordNo
					,S.SelectionID
					,SS.ActionID
					,CM.CandidateID
					,CM.FirstName
					,CM.LastName
					,RM.RequirementID
					,RM.RequirementCode
					--Changes added by Nehal T
					,JTM.JobTitleText
					,AM.DisplayUserName as 'AccountManager'
					--,CONVERT(varchar(9),RR.PayRateToCandidate) as 'PayRate'
					--,CONVERT(varchar(9),RR.BillRateFromClient) as 'BillRate'
					,CONVERT(varchar(9),OAM.PayRateToCandidate) as 'PayRate'
					,CONVERT(varchar(9),OAM.BillRateFromClient) as 'BillRate'
					,CL.ClientName
					,CCT.ClientContactName
					,OAM.Comment
					,OAM.OfferAcceptedStartDate
					,OAM.OfferAcceptedEndDate
					,OAM.OfferAcceptedID
					,OAT.OfferAcceptedTXNID
					,Cl.ClientAccountTypeID
					,count(1) over() AS TotalCount
					,OfferReceivedStartDate  = OAM.CreatedDate
					,OBST.OnBoardingStatusID --added by nikita --24/6/2016
					,OnBoardingStatusDate=OBST.ModifiedDate --added by nikita --24/6/2016										
					,CL.BackGroundCheckUrl --Nehal T --04/18/2017
					,CL.DrugTestCheckUrl --Nehal T --04/25/2017
					,OBET.UserID
					,OBETUM.DisplayUserName as OnBoardingExecutive
					,OBETST.OnBoardingStatusText 
					--, OfferReceivedStartDate  = ( 
					--	Select top 1 ORI.OfferReceivedStartDate from MultipleSelection MS1 WITH(NOLOCK) 
					--	INNER JOIN SingleSelection SS1 WITH(NOLOCK) ON  SS1.SelectionID = MS1.SelectionID
					--	LEFT JOIN OfferReceivedTXN ORT WITH(NOLOCK) ON  ORT.MultipleSelectionID = MS1.MultipleSelectionID
					--	LEFT JOIN OfferReceivedInformation ORI  WITH(NOLOCK) ON  ORI.OfferReceivedID = ORT.OfferReceivedID
					--	Where  ActionTaken = 6  AND SS1.SelectionID = SS.SelectionID
					-- )
				FROM Selection S WITH(NOLOCK)
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID
				--Changes added by Nehal T
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID
				LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RM.RequirementID = RR.RequirementID
				INNER JOIN PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID
				--
				INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID
				LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
				LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
				LEFT JOIN  OnBoardingStatusTxn OBST WITH(NOLOCK) ON  OBST.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT JOIN  OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON  OBET.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT JOIN  UserMaster OBETUM WITH(NOLOCK) ON  OBET.UserID = OBETUM.UserID
				LEFT JOIN  OnBoardingStatusMaster OBETST WITH(NOLOCK) ON  OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID

		--		LEFT JOIN OfferReceivedTXN ORT WITH(NOLOCK) ON  ORT.MultipleSelectionID = MS.MultipleSelectionID
		--		LEFT JOIN OfferReceivedInformation ORI  WITH(NOLOCK) ON  ORI.OfferReceivedID = ORT.OfferReceivedID
				WHERE SS.ActionID = 7
					AND MS.ActionTaken = 7
					AND HSM.HiringStatusID =@HiringStatusID
					AND Cl.ClientAccountTypeID=CASE WHEN @AccountType<>0 THEN @AccountType ELSE  Cl.ClientAccountTypeID END 
					AND (((@OnBoardingExecutive <> 0 AND OBET.UserID = @OnBoardingExecutive)
                       OR (@OnBoardingExecutive = 0 AND 1 = 1)))
					AND (OBST.OnBoardingStatusID<>4 OR OBST.OnBoardingStatusID IS NULL)
			ORDER BY  OAM.CreatedDate desc, OAM.ModifiedDate desc
			--OFFSET @firstRecord  Rows
			--	FETCH NEXT @pageSize ROWS ONLY OPTION (RECOMPILE);
			
			
		END
		ELSE IF (@OnBoardingFlag = 2)
		BEGIN
			--	;
			--WITH ctePage
			--AS (
				SELECT ROW_NUMBER() OVER (
						ORDER BY S.SelectionID
						) AS RecordNo
					,S.SelectionID
					,SS.ActionID
					,CM.CandidateID
					,CM.FirstName
					,CM.LastName
					,RM.RequirementID
					,RM.RequirementCode
					--Changes added by Nehal T
					,JTM.JobTitleText
					,AM.DisplayUserName as 'AccountManager'
					,CONVERT(varchar(9),RR.PayRateToCandidate) as 'PayRate'
					,CONVERT(varchar(9),RR.BillRateFromClient) as 'BillRate'
					--
					,CL.ClientName
					,CCT.ClientContactName
					,OAM.Comment
					,OAM.OfferAcceptedStartDate
					,OAM.OfferAcceptedEndDate
					,OAM.OfferAcceptedID
					,OAT.OfferAcceptedTXNID
					,Cl.ClientAccountTypeID
					,count(1) over() AS TotalCount
					,OfferReceivedStartDate  = OAM.CreatedDate
					,OBST.OnBoardingStatusID
					,OnBoardingStatusDate=OBST.ModifiedDate --Nikita					
					,CL.BackGroundCheckUrl --Nehal T --04/18/2017
					,OBET.UserID
					,OBETUM.DisplayUserName as OnBoardingExecutive
					,OBETST.OnBoardingStatusText 
					--, OfferReceivedStartDate  = ( 
					--	Select top 1 ORI.OfferReceivedStartDate from MultipleSelection MS1 WITH(NOLOCK) 
					--	INNER JOIN SingleSelection SS1 WITH(NOLOCK) ON  SS1.SelectionID = MS1.SelectionID
					--	LEFT JOIN OfferReceivedTXN ORT WITH(NOLOCK) ON  ORT.MultipleSelectionID = MS1.MultipleSelectionID
					--	LEFT JOIN OfferReceivedInformation ORI  WITH(NOLOCK) ON  ORI.OfferReceivedID = ORT.OfferReceivedID
					--	Where  ActionTaken = 6  AND SS1.SelectionID = SS.SelectionID
					-- )
				FROM Selection S WITH(NOLOCK)
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID
				--Changes added by Nehal T
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID
				LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RM.RequirementID = RR.RequirementID
				INNER JOIN PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID
				--
				INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID
				LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
				LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
				LEFT JOIN  OnBoardingStatusTxn OBST WITH(NOLOCK) ON  OBST.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT JOIN  OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON  OBET.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT JOIN  UserMaster OBETUM WITH(NOLOCK) ON  OBET.UserID = OBETUM.UserID
				LEFT JOIN  OnBoardingStatusMaster OBETST WITH(NOLOCK) ON  OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID
				WHERE SS.ActionID = 7
					AND MS.ActionTaken = 7
					AND HSM.HiringStatusID = 1
					AND CONVERT(VARCHAR(15), OAM.OfferAcceptedStartDate, 101) > CONVERT(VARCHAR(15), GETDATE(), 101)
					AND Cl.ClientAccountTypeID=CASE WHEN @AccountType<>0 THEN @AccountType ELSE  Cl.ClientAccountTypeID END 
					AND (((@OnBoardingExecutive <> 0 AND OBET.UserID = @OnBoardingExecutive)
                       OR (@OnBoardingExecutive = 0 AND 1 = 1)))
				   AND (OBST.OnBoardingStatusID<>4 OR OBST.OnBoardingStatusID IS NULL)
				
			--	)
			--SELECT *
			--	,(
			--		SELECT COUNT(0)
			--		FROM ctePage
			--		) AS TotalCount
			--FROM ctePage
			--WHERE [ctePage].[recordno] BETWEEN @firstRecord
			--		AND @lastRecord
			ORDER BY  OAM.CreatedDate desc, OAM.ModifiedDate desc
			--OFFSET @firstRecord  Rows
			--	FETCH NEXT @pageSize ROWS ONLY OPTION (RECOMPILE);
				
		END
		ELSE IF (@OnBoardingFlag = 3)
		BEGIN
			--	;
			--WITH ctePage
			--AS (
				SELECT ROW_NUMBER() OVER (
						ORDER BY S.SelectionID
						) AS RecordNo
					,S.SelectionID
					,SS.ActionID
					,CM.CandidateID
					,CM.FirstName
					,CM.LastName
					,RM.RequirementID
					,RM.RequirementCode
					--Changes added by Nehal T
					,JTM.JobTitleText
					,AM.DisplayUserName as 'AccountManager'
					,CONVERT(varchar(9),RR.PayRateToCandidate) as 'PayRate'
					,CONVERT(varchar(9),RR.BillRateFromClient) as 'BillRate'
					--
					,CL.ClientName
					,CCT.ClientContactName
					,OAM.Comment
					,OAM.OfferAcceptedStartDate
					,OAM.OfferAcceptedEndDate
					,OAM.OfferAcceptedID
					,OAT.OfferAcceptedTXNID
					,Cl.ClientAccountTypeID
					,count(1) over() AS TotalCount
					,OfferReceivedStartDate  = OAM.CreatedDate
					,OBST.OnBoardingStatusID --Nikita
					,OnBoardingStatusDate=OBST.ModifiedDate --Nikita					
					,CL.BackGroundCheckUrl --Nehal T --04/18/2017
					,OBET.UserID
					,OBETUM.DisplayUserName as OnBoardingExecutive
					,OBETST.OnBoardingStatusText 
					--, OfferReceivedStartDate  = ( 
					--	Select top 1 ORI.OfferReceivedStartDate from MultipleSelection MS1 WITH(NOLOCK) 
					--	INNER JOIN SingleSelection SS1 WITH(NOLOCK) ON  SS1.SelectionID = MS1.SelectionID
					--	LEFT JOIN OfferReceivedTXN ORT WITH(NOLOCK) ON  ORT.MultipleSelectionID = MS1.MultipleSelectionID
					--	LEFT JOIN OfferReceivedInformation ORI  WITH(NOLOCK) ON  ORI.OfferReceivedID = ORT.OfferReceivedID
					--	Where  ActionTaken = 6  AND SS1.SelectionID = SS.SelectionID
					-- )
				FROM Selection S WITH(NOLOCK)
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID
				--Changes added by Nehal T
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID
				LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RM.RequirementID = RR.RequirementID
				INNER JOIN PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID
				--
				INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID
				LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
				LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
				LEFT JOIN  OnBoardingStatusTxn OBST WITH(NOLOCK) ON  OBST.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT JOIN  OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON  OBET.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT JOIN  UserMaster OBETUM WITH(NOLOCK) ON  OBET.UserID = OBETUM.UserID
				LEFT JOIN  OnBoardingStatusMaster OBETST WITH(NOLOCK) ON  OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID
				WHERE SS.ActionID = 7
					AND MS.ActionTaken = 7
					AND HSM.HiringStatusID = 1
					AND CONVERT(VARCHAR(15), OAM.OfferAcceptedStartDate, 101) <= CONVERT(VARCHAR(15), GETDATE(), 101)
				    AND Cl.ClientAccountTypeID=CASE WHEN @AccountType<>0 THEN @AccountType ELSE  Cl.ClientAccountTypeID END 
					AND (((@OnBoardingExecutive <> 0 AND OBET.UserID = @OnBoardingExecutive)
                       OR (@OnBoardingExecutive = 0 AND 1 = 1)))	
				   AND (OBST.OnBoardingStatusID<>4 OR OBST.OnBoardingStatusID IS NULL)

			--	)
			--SELECT *
			--	,(
			--		SELECT COUNT(0)
			--		FROM ctePage
			--		) AS TotalCount
			--FROM ctePage
			--WHERE [ctePage].[recordno] BETWEEN @firstRecord
			--		AND @lastRecord
			ORDER BY OAM.CreatedDate desc, OAM.ModifiedDate desc
			--OFFSET @firstRecord  Rows
			--	FETCH NEXT @pageSize ROWS ONLY OPTION (RECOMPILE);

		END
	
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

