

CREATE PROCEDURE [Beta_usp_Report_GPMHired_V3_V2_NOT_IN_USE]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 17-11-2022
-- Description	: Get All Record of GPM Report
-- Parameters	: Exec [Beta_usp_Report_GPMHired_V3] '01/01/2021','03/31/2023',0,11,1
-- Select * from UserMaster Where UserEmail Like '%mittal%'	  ----1314
-- Select * from UserMaster Where UserEmail Like '%bhavin%'	  ----1479
-- =============================================
--DECLARE 
	 @StartDate DATETIME = '2022-01-01' --'07/01/2019' --'2017-01-01'
	,@EndDate DATETIME = '2023-12-31' --'09/30/2019' -- '2017-12-31'
	,@UserID INT = 0	
	,@RoleID INT = 2 --SDM role by default
	,@CompanyID TINYINT = 1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @InhouserClientID INT=110

		--declare @RoleID int
		--select @RoleID=RoleID from usermaster where userID=@UserID   There is already an object named '#GPMTable' in the database.

			--if start date or end date is not given get current quarter data 
		--if start date or end date is not given get current quarter data 
		IF @RoleID is null OR @RoleID = 0 
		BEGIN
			SET @RoleID = 0
		END
		IF @UserID is null  
		BEGIN
			SET @UserID = 0
		END

		
		IF Object_ID('tempdb..#GPMTable')IS NOT NULL
		BEGIN
			DROP TABLE #GPMTable
		END

		IF @StartDate IS NULL
			SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0) --startdate of current quarter

		IF @EndDate IS NULL
			SET @EndDate = DATEADD(dd, - 1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0)) --enddate of current quarter

		--Select 	@StartDate, @EndDate

		IF OBJECT_ID('tempdb..#tblSDM') IS NOT NULL
			BEGIN
				DROP TABLE #tblSDM
			END

		CREATE TABLE #tblSDM(UserID int primary key)

		IF @RoleID  = 11
			BEGIN
				INSERT INTO   #tblSDM(UserID)
				SELECT DISTINCT UserID FROM [dbo].UserMaster  With(Nolock) Where RoleID in (43, 28, 11, 12) 
								AND ((@UserID = 0 and 1=1) OR (@UserID > 0 and UserID = @UserID))	
			END;
		
		IF @RoleID  = 2
			BEGIN
				INSERT INTO   #tblSDM(UserID)
				SELECT DISTINCT UserID FROM [dbo].UserMaster  With(Nolock) Where RoleID in (2,33,34) 
								AND ((@UserID = 0 and 1=1) OR (@UserID > 0 and UserID = @UserID))	
			END;
		
		IF (@UserID = 0 OR @UserID IS NULL)	and (@RoleID = 0 OR @RoleID IS NULL)	
			BEGIN
				INSERT INTO   #tblSDM(UserID)
				SELECT 0 UserID   
			END;

	 
	 	SELECT * 
		INTO #GPMTable 
		From (

			SELECT 
			0 as CurrentStatus,
			h.SubmissionByUserID as UserID
			,submissionUser.DisplayUserName as RecruiterName
			,umSDM.UserID as ParentUserID
			,umSDM.DisplayUserName as ParentUserName
			,SDMID=CASE WHEN @RoleID=2 THEN 
					CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END
				 ELSE  ISNULL(rut.SDMID,1479)
				 END			
			,clm.ClientName
			,rm.RequirementCode
			,rm.RequirementID 
			,jtm.JobTitleText 
			,jtm.JobTitleID
			,rm.CategoryID
			,rm.ClientID
			,h.CandidateID
			
			,ISNULL(nullif(CONCAT (
						CM.FirstName
						,' '
						,NULLIF(CONCAT (
								CM.LastName
								,' '
								), ' ')
						), ''), CM.Email) AS CandidateName
			,CTM.ContractTypeText
			,CTM.ContractTypeID
			,h.EmploymentStartDate
			,EmploymentEndDate = ISNULL(enddate.EEDate,om.OfferAcceptedEndDate) 
			,e.BillRate
			,e.PayRate

			,CASE WHEN e.PayRateTypeID=5 THEN 
				 CASE WHEN CTM.ContractTypeID=7 THEN --permenant 
					e.BillRate
				 ELSE
					e.BillRate/1896 
				END
			WHEN e.PayRateTypeID=4 THEN  e.BillRate/158
			WHEN  e.PayRateTypeID=3 THEN  e.BillRate/79
			WHEN  e.PayRateTypeID=2 THEN  e.BillRate/39.50
			ELSE E.BillRate
			END as NewBillRate
			,CASE WHEN e.PayRateTypeID=5 THEN CASE WHEN CTM.ContractTypeID=7 THEN --permenant 
						 E.payrate
					ELSE  
						e.PayRate/1896  
					END
			WHEN e.PayRateTypeID=4 THEN  e.PayRate/158
			WHEN e.PayRateTypeID=3 THEN  e.PayRate/79
			WHEN e.PayRateTypeID=2 THEN  e.PayRate/39.50
			ELSE e.PayRate
			END as NewPayRate
			,TotalClientDisc=ISNULL(cd.TotalClientDisc,0.0239)
			,PayRateFees=CASE WHEN CTM.ContractTypeID=2 THEN 1
					WHEN CTM.ContractTypeID=7 OR RM.ClientID=@InhouserClientID THEN 
						1
					ELSE 
						1.17 					
					END 
			 
			,rm.JobTypeID as JobTypeID
			,(select  [dbo].UDF_GetWorkDaysRemoveWeekend(om.OfferAcceptedStartDate,(CASE WHEN ISNULL(enddate.EEDate,om.OfferAcceptedEndDate) < GETDATE() THEN ISNULL(enddate.EEDate,om.OfferAcceptedEndDate) ELSE  GETDATE() END))) as WorkingDays
			--,(select  [dbo].UDF_GetWorkDaysRemoveWeekend(om.OfferAcceptedStartDate,(CASE WHEN om.OfferAcceptedEndDate < GETDATE() THEN om.OfferAcceptedEndDate ELSE  GETDATE() END))) as WorkingDays
			--,(DATEDIFF(month, om.OfferAcceptedStartDate, dateadd(day,1,EOMONTH(CASE WHEN om.OfferAcceptedEndDate < GETDATE() THEN om.OfferAcceptedEndDate ELSE  GETDATE() END))) * 22) as WorkingDays
			--, DATEDIFF(DD, CASE WHEN om.OfferAcceptedEndDate > @StartDate THEN om.OfferAcceptedEndDate ELSE  @StartDate END, CASE WHEN om.OfferAcceptedEndDate < @EndDate THEN om.OfferAcceptedEndDate ELSE  @EndDate END) as WorkingDays
			--,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR.PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1) END)) * 100  AS MarkUp
			,0 MarkupAmount
			--,RR.Commission
			,RR.PayRateToCandidate -- added by kruti
			,clp.RepliedWithOthertext as DirectHireFee
			FROM  VW_Hired h WITH(NOLOCK)
				INNER JOIN CandidateMaster CM  WITH (NOLOCK) ON CM.CandidateID = h.CandidateID
				INNER JOIN RequirementMaster RM  WITH (NOLOCK) ON RM.RequirementID = h.RequirementID 
				LEFT JOIN JobTitleMaster jtm WITH(NOLOCK) ON jtm.JobtitleID = RM.JobtitleID
				INNER JOIN UserMaster submissionUser  WITH (NOLOCK) ON submissionUser.UserID = h.SubmissionByUserID 
				INNER JOIN RequirementUserTxn rut  WITH (NOLOCK) ON rut.RequirementID = h.RequirementID 
				left JOIN UserMaster umSDM  WITH (NOLOCK) 
				ON umSDM.UserID = CASE WHEN @RoleID=2 THEN 
						CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END
					 ELSE  ISNULL(rut.SDMID,1479) END
				LEFT JOIN (
						SELECT ClientID
							,Sum(CASE 
									WHEN DiscountPercentage >= 1
										THEN DiscountPercentage / 100
									ELSE DiscountPercentage
									END) AS TotalClientDisc
						FROM ClientDiscount  CD WITH (NOLOCK) 
						WHERE CD.DiscountTypeID=4
						GROUP BY ClientID
						) cd ON cd.ClientID = rm.ClientID	
				LEFT  JOIN -- added by kruti
				
				 (
						SELECT ClientID,RepliedWithOthertext
							
						from [CheckListProcessTXN] clptxn WITH (NOLOCK)  
						inner join CheckListSubProcessMaster clspm on clspm.SubProcessID = clptxn.CheckListSubProcessID
						WHERE clspm.SubProcessName = 'Direct Hire Fee %' and clptxn.CompanyID = @CompanyID
						
						) clp ON clp.ClientID = rm.ClientID	
				
				
						
				LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) 
					ON RR.RequirementID = RM.RequirementID
				INNER JOIN OfferAcceptedTXN oat WITH (NOLOCK)  
					ON oat.MultipleSelectionID = h.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster om WITH (NOLOCK)  
					ON om.OfferAcceptedID = oat.OfferAcceptedID
				INNER JOIN ContractTypeMaster CTM WITH (NOLOCK)  
					ON CTM.ContractTypeID= om.ContractTypeID
				LEFT JOIN Employment E WITH(NOLOCK) 
					ON E.EmploymentOATXNID = h.EmploymentOATXNID
				LEFT OUTER JOIN (
						SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
						FROM EmploymentEnd ED WITH(NOLOCK) 
						WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
								WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
								GROUP BY ED1.EmploymentOATXNID)
						) enddate ON enddate.EmploymentOATXNID = h.EmploymentOATXNID
				INNER JOIN ClientMaster clm WITH (NOLOCK)  
					ON clm.ClientID = rm.ClientID

			Where 
				((@RoleID in (28,11) and  EXISTS(Select 1  from RequirementUserTxn RUT WITH(NOLOCK) 
											Where RUT.RequirementID  = h.RequirementID and SDMID in (Select t.UserID From #tblSDM AS t) 
											)) --and RUT.SDMID = 122	)
				OR
				(@RoleID in (2) and  EXISTS(Select 1  from RequirementUserTxn RUT WITH(NOLOCK) 
											Where RUT.RequirementID  = h.RequirementID and AccountManager in (Select Userid From #tblSDM) )) --and RUT.AccountManager = 235	))
		 
				 OR
				 ((@UserID = 0 and @RoleID = 0) and 1=1)
				 )
	
				and h.ActionTakenDate between @startDate and @Enddate
					    
	    
		UNION ALL

		SELECT  1 as CurrentStatus,
			c.SubmissionByUserID UserID
			,submissionUser.DisplayUserName as RecruiterName
			,umSDM.UserID as ParentUserID
			,umSDM.DisplayUserName as ParentUserName
			,SDMID=CASE WHEN @RoleID=2 THEN 
					CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END
				 ELSE  ISNULL(rut.SDMID,1479)
				 END		
			,CLM.ClientName
			,rm.RequirementCode
			,rm.RequirementID 
			,jtm.JobTitleText 
			,jtm.JobTitleID
			,rm.CategoryID
			,rm.ClientID
			,cm.CandidateID
			,ISNULL(nullif(CONCAT (
						CM.FirstName
						,' '
						,NULLIF(CONCAT (
								CM.LastName
								,' '
								), ' ')
						), ''), CM.Email) AS CandidateName
			,CTM.ContractTypeText
			,CTM.ContractTypeID
			,e.EmploymentStartDate
			,EmploymentEndDate = ISNULL(enddate.EEDate,om.OfferAcceptedEndDate) 
			,e.BillRate
			,e.PayRate

			,CASE WHEN e.PayRateTypeID=5 THEN 
				 CASE WHEN CTM.ContractTypeID=7 THEN --permenant 
					e.BillRate
				 ELSE
					e.BillRate/1896 
				END
			WHEN e.PayRateTypeID=4 THEN  e.BillRate/158
			WHEN  e.PayRateTypeID=3 THEN  e.BillRate/79
			WHEN  e.PayRateTypeID=2 THEN  e.BillRate/39.50
			ELSE E.BillRate
			END as NewBillRate
			,CASE WHEN e.PayRateTypeID=5 THEN CASE WHEN CTM.ContractTypeID=7 THEN --permenant 
						 E.payrate
					ELSE  
						e.PayRate/1896  
					END
			WHEN e.PayRateTypeID=4 THEN  e.PayRate/158
			WHEN  e.PayRateTypeID=3 THEN  e.PayRate/79
			WHEN  e.PayRateTypeID=2 THEN  e.PayRate/39.50
			ELSE E.PayRate
			END as NewPayRate
			,TotalClientDisc=ISNULL(cd.TotalClientDisc,0.0239)
			,PayRateFees=CASE WHEN CTM.ContractTypeID=2 THEN 1
					WHEN CTM.ContractTypeID=7 OR RM.ClientID=@InhouserClientID THEN 
						1
					ELSE 
						1.17 					
					END 
			,rm.JobTypeID as JobTypeID
			,(select  [dbo].UDF_GetWorkDaysRemoveWeekend(c.OfferAcceptedStartDate,(CASE WHEN c.ActionTakenDate < GETDATE() THEN c.ActionTakenDate ELSE  GETDATE() END))) as WorkingDays
			, 0 MarkupAmount
			--,RR.Commission
			
			,RR.PayRateToCandidate -- added by kruti
			,clp.RepliedWithOthertext as DirectHireFee
		FROM [dbo].[VW_Concluded] C
		INNER JOIN OfferAcceptedTXN oat WITH (NOLOCK)  
			ON oat.MultipleSelectionID = c.MultipleSelectionID
		INNER JOIN OfferAcceptedMaster om WITH (NOLOCK)  
			ON om.OfferAcceptedID = oat.OfferAcceptedID
		INNER JOIN ContractTypeMaster CTM WITH (NOLOCK)  
			ON CTM.ContractTypeID= om.ContractTypeID
		LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) 
			ON EOAT.OfferAcceptedTXNID = oat.OfferAcceptedTXNID
 			
		LEFT JOIN Employment E WITH(NOLOCK) 
			ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
		INNER JOIN RequirementMaster rm WITH (NOLOCK)  
			ON rm.RequirementID = c.RequirementID
		INNER JOIN Candidatemaster cm WITH (NOLOCK)  
			ON cm.CandidateID = c.CandidateID
		 
		INNER JOIN RequirementUserTxn rut  WITH (NOLOCK) 
			ON rut.RequirementID = rm.RequirementID
		LEFT JOIN UserMaster umSDM  WITH (NOLOCK) 
			ON umSDM.UserID = CASE WHEN @RoleID=2 THEN 
					CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END
				 ELSE  ISNULL(rut.SDMID,1479) END

		INNER JOIN UserMaster submissionUser  WITH (NOLOCK) ON submissionUser.UserID = c.SubmissionByUserID 

		INNER JOIN ClientMaster clm WITH (NOLOCK)  
			ON clm.ClientID = rm.ClientID
		INNER JOIN JobTitleMaster jtm WITH (NOLOCK)  
			ON jtm.JobTitleID = rm.JobTitleID
		
		LEFT JOIN (
			SELECT ClientID
				,Sum(CASE 
						WHEN DiscountPercentage >= 1
							THEN DiscountPercentage / 100
						ELSE DiscountPercentage
						END) AS TotalClientDisc
			FROM ClientDiscount  CD WITH (NOLOCK) 
			WHERE CD.DiscountTypeID=4
			GROUP BY ClientID
			) cd ON cd.ClientID = rm.ClientID	
			
			LEFT  JOIN -- added by kruti
				
				 (
						SELECT ClientID,RepliedWithOthertext
							
						from [CheckListProcessTXN] clptxn WITH (NOLOCK)  
						inner join CheckListSubProcessMaster clspm on clspm.SubProcessID = clptxn.CheckListSubProcessID
						WHERE clspm.SubProcessName = 'Direct Hire Fee %' and clptxn.CompanyID = @CompanyID
						
						) clp ON clp.ClientID = rm.ClientID	
				
					
		LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) 
			ON RR.RequirementID = RM.RequirementID
		LEFT OUTER JOIN (
				SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
				FROM EmploymentEnd ED WITH(NOLOCK) 
				WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
						WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
						GROUP BY ED1.EmploymentOATXNID)
				) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID
			
		WHERE c.EmploymentProjectStatusMasterID NOT IN (1,10,11)
				AND CAST( c.ActionTakenDate  AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, c.ActionTakenDate ) AS DATE)
						AND CAST(ISNULL(@EndDate, c.ActionTakenDate ) AS DATE)
				AND ((@RoleID in (28,11) and  EXISTS(Select 1  from RequirementUserTxn RUT WITH(NOLOCK) 
											Where RUT.RequirementID  = c.RequirementID and SDMID in (Select t.UserID From #tblSDM AS t) 
											)) --and RUT.SDMID = 122	)
				OR
				(@RoleID in (2) and  EXISTS(Select 1  from RequirementUserTxn RUT WITH(NOLOCK) 
											Where RUT.RequirementID  = c.RequirementID and AccountManager in (Select Userid From #tblSDM) )) --and RUT.AccountManager = 235	))
		 
				 OR
				 ((@UserID = 0 and @RoleID = 0) and 1=1)
				 )			
				
				
			
				
			
			)final

		--Select Count(1) from #GPMTable
		
		SELECT 
			CurrentStatus
			,UserID
			,RecruiterName
			,ParentUserID
			,ParentUserName
			,ClientName
			,RequirementCode
			,RequirementID 
			,JobTitleText 
			,CandidateID
			,CandidateName
			,ContractTypeText
			,EmploymentStartDate
			,EmploymentEndDate
			
			,BillRate=CASE WHEN ClientID = @InhouserClientID THEN 0 ELSE BillRate END
			,PayRate =CASE WHEN ClientID = @InhouserClientID THEN 0 ELSE PayRate  END

			,ActualBillRate = CASE WHEN ClientID = @InhouserClientID THEN 0 ELSE  
					CASE WHEN NewBillRate > 0 THEN 
						(CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate)))) 	
					ELSE
						0
					END
				END
			,ActualPayRate = CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE  
					CONVERT(DECIMAL(8,2),(newPayRate * PayRateFees)) END
						  
			
				------ GP = If Jobtype are Direct / Contingent, than ((Salary * Commission)/(100*1080))
				,GrossProfit=  
						CAST(CASE WHEN ClientID = @InhouserClientID THEN 0 ELSE
							CASE WHEN JobTypeID in (5) then
								((( (CONVERT(DECIMAL(8,2),ISNULL(PayRateToCandidate,0) * ISNULL(DirectHireFee,0))) )
								/(100))/1080)	
							ELSE
							((
								CASE WHEN NewBillRate > 0 THEN 
									(CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate)))) 	
								ELSE
									0
								END
								) -	(CONVERT(DECIMAL(8,2),(isnull(newPayRate,0) * isnull(PayRateFees,0))) ) 
								)
							 END
						END	 as decimal(10,2))

			,GrossProfitMargin = 
			CONVERT(DECIMAL(10,2), 
			(CASE WHEN JobTypeID in (5) then
								(CONVERT(DECIMAL(8,2),(isnull(DirectHireFee,0))))
							ELSE
							(
			( 
				  (((
								CASE WHEN NewBillRate > 0 THEN 
									(CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate)))) 	
								ELSE
									0
								END
								) -	(CONVERT(DECIMAL(8,2),(isnull(newPayRate,0) * isnull(PayRateFees,0) )) ) 
								))
						/ 
						(BillRate)
					
					 ) * 100
					  )
					  end))

			,JobTypeID
			,WorkingDays
			--	,(((BillRate * 20) /100)/1040) as SalariedGP
			,((WorkingDays * 8) * CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE BillRate END ) as NetRevenue

			,CAST(((WorkingDays * 8) *
				 (CASE WHEN ClientID = @InhouserClientID THEN 0 ELSE
							CASE WHEN JobTypeID in (5) then
								((CONVERT(DECIMAL(8,2),(newPayRate * PayRateFees)) * DirectHireFee)
								/(100*1080))	
							ELSE
							((
								CASE WHEN NewBillRate > 0 THEN 
									(CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate)))) 	
								ELSE
									0
								END
								) -	(CONVERT(DECIMAL(8,2),(newPayRate * PayRateFees)) ) 
								)
							 END
						END)
						)  as decimal(10,2))
			  as Profit
				,
				CONVERT(DECIMAL(10,2),(case when PayRate  > 0 then 
				((BillRate  /  PayRate )  -1 ) * 100		  ---- Added 100 Here
				else 0 end ))		  
				as 
				MarkupAmount 

			

		FROM #GPMTable 
		ORDER BY CurrentStatus aSC,EmploymentStartDate desc
				
		DROP Table #GPMTable
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

