
CREATE PROCEDURE [Beta_usp_Report_GPMHired_V2]
-- =============================================
-- Author		: Kruti Tur
-- Create date	: 17-09-2022
-- Description	: Get All Record of GPM Report
-- Parameters	: Exec [Beta_usp_Report_GPMHired_Test] '01/01/2021','12/31/2021',0,2,1
-- =============================================
----DECLARE 
	 @StartDate DATETIME =  NULL --'07/01/2019' --'2017-01-01'
	,@EndDate DATETIME = NULL --'09/30/2019' -- '2017-12-31'
	,@UserID INT = 0
	,@RoleID INT = 11 --SDM role by default
	,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @InhouserClientID INT=110

		--declare @RoleID int
		--select @RoleID=RoleID from usermaster where userID=@UserID

			--if start date or end date is not given get current quarter data 
		--if start date or end date is not given get current quarter data 
		
		IF @StartDate IS NULL
			SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0) --startdate of current quarter

		IF @EndDate IS NULL
			SET @EndDate = DATEADD(dd, - 1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0)) --enddate of current quarter
		
		IF @UserID =0
                 BEGIN
                     SET @UserID = NULL;
                 END;

		DECLARE @tblUser TABLE
			(UserID int, 
			ppuserid int
			)
			
			;WITH Selects AS (
					 SELECT d.userID,isnull(@UserID,ParentUserID) as ppuserid
					FROM    UserReportAuthority d
					WHERE   d.UserID = isnull(@UserID,d.userID) 
					
					UNION ALL
					SELECT  t.UserID, CASE when t.ParentUserID <> @userID THEN @userID ELSE  isnull(@UserID,t.ParentUserID) END
					FROM    UserReportAuthority t INNER JOIN
							Selects s ON t.ParentUserID = s.userID and 
							((@UserID IS  NULL AND t.CompanyID=0) OR (@UserID IS NOT NULL AND t.CompanyID=1))
			)
			INSERT INTO @tblUser(UserID,ppuserid)
			SELECT  Selects.UserID,ISNULL(ppuserid,Selects.UserID)
			FROM    Selects
			inner join usermaster um with(nolock) 
				ON um.UserID=Selects.userID
			--where um.isactive=CASE WHEN Um.RoleID IN(14,28,11) then 1 else 0 end
			
			IF @UserID is null
                 BEGIN
                     SET @UserID = 0;
                 END;
		;WITH tmpuser as (
			SELECT um.UserID,um.DisplayUserName, um.UserID as ParentUserID,CASE WHEN um.roleid = 28 THEN um.UserID ELSE ReportTo.ParentUserID end as PPUserID, um.DisplayUserName as ParentUser FROM UserMaster UM WITH(NOLOCK)
			INNER JOIN UserRoles UR WITH(NOLOCK)
				ON ur.UserID=UM.UserID 
			   INNER JOIN UserReportAuthority ReportTo WITH(NOLOCK)
				ON ReportTo.UserID=UM.UserID
			inner join UserMaster parentUser WITH(NOLOCK)
				on parentUser.UserID=ReportTo.ParentUserID
			WHERE UR.RoleID IN(8,14,28,35,36,13)
				--AND UM.IsActive=1
			UNION ALL 
			SELECT TR.UserID,TR.DisplayUserName,ReportTo.ParentUserID,ReportTo.ParentUserID PPUserID, parentUser.DisplayUserName as ParentUser  FROM UserMaster TR WITH(NOLOCK)
			--INNER JOIN UserRoles TRUR WITH(NOLOCK)
			--	ON TRUR.UserID=TR.UserID 
			INNER JOIN UserReportAuthority ReportTo WITH(NOLOCK)
				ON ReportTo.UserID=TR.UserID
			inner join UserMaster parentUser WITH(NOLOCK)
				on parentUser.UserID=ReportTo.ParentUserID
			WHERE TR.RoleID IN(8,14,28,35,36,13)--ATL Role is under Team Lead 	select * from rolemaster where RoleID IN(8,35,36,13,14)
				--AND TR.IsActive=1
				AND ReportTo.ParentUserID IN( SELECT um.UserID FROM UserMaster UM WITH(NOLOCK)
					INNER JOIN UserRoles UR WITH(NOLOCK)
						ON ur.UserID=UM.UserID
				AND TR.UserID NOT IN(
					SELECT um.UserID FROM UserMaster UM WITH(NOLOCK)
					INNER JOIN UserRoles UR WITH(NOLOCK)
						ON ur.UserID=UM.UserID 
					WHERE UR.RoleID IN(8,14,28,35,36,13)
				) 
				--WHERE UM.IsActive=1
				)
			)
		
				select * 
		into #GPMTable 
		From (
			SELECT 
			0 as CurrentStatus,

			submissionUser.UserID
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
			,ppuserid
			,rm.JobTypeID as JobTypeID
			,DATEDIFF(DD, om.OfferAcceptedStartDate, CASE WHEN om.OfferAcceptedEndDate < GETDATE() THEN om.OfferAcceptedEndDate ELSE  GETDATE() END) as WorkingDays
			--, DATEDIFF(DD, CASE WHEN om.OfferAcceptedEndDate > @StartDate THEN om.OfferAcceptedEndDate ELSE  @StartDate END, CASE WHEN om.OfferAcceptedEndDate < @EndDate THEN om.OfferAcceptedEndDate ELSE  @EndDate END) as WorkingDays
			--,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR.PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1) END)) * 100  AS MarkUp
			,MarkupAmount
		 FROM SingleSelection ss WITH (NOLOCK)
		INNER JOIN MultipleSelection ms WITH (NOLOCK)  
			ON ms.SelectionID = ss.SelectionID
		INNER JOIN OfferAcceptedTXN oat WITH (NOLOCK)  
			ON oat.MultipleSelectionID = ms.MultipleSelectionID
		INNER JOIN OfferAcceptedMaster om WITH (NOLOCK)  
			ON om.OfferAcceptedID = oat.OfferAcceptedID
		INNER JOIN ContractTypeMaster CTM WITH (NOLOCK)  
			ON CTM.ContractTypeID= om.ContractTypeID
		LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) 
			ON EOAT.OfferAcceptedTXNID = oat.OfferAcceptedTXNID
		LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) 
			ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
		LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) 
			ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID			
		LEFT JOIN Employment E WITH(NOLOCK) 
			ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
		INNER JOIN Selection s WITH (NOLOCK)  
			ON ss.SelectionID = s.SelectionID
		INNER JOIN RequirementMaster rm WITH (NOLOCK)  
			ON rm.RequirementID = s.RequirementID
		INNER JOIN Candidatemaster cm WITH (NOLOCK)  
			ON cm.CandidateID = s.CandidateID
		LEFT JOIN (
			SELECT isnull(subus.UserID,ms.userID) as userID
				,um.DisplayUserName
				,SelectionID
			FROM MultipleSelection ms WITH (NOLOCK)						
			left join submissionTxn subtxn with(nolock)
				on subtxn.MultipleSelectionID = ms.MultipleSelectionID 
			left join submissionmaster submas  with(nolock)
				on subtxn.SubmissionID = submas.SubmissionID
			left join SubmissionByUser subus  with(nolock)
				on subus.submissionId = submas.SubmissionID
			INNER JOIN UserMaster UM WITH (NOLOCK) ON ms.UserID = um.UserID --and RoleID in (8,14,28,35,36,13)
			
			WHERE ms.ActionTaken = 3 
			) submissionUser  ON submissionUser.SelectionID = s.SelectionID
		left JOIN @tbluser users on users.UserID=submissionUser.UserID
		
		INNER JOIN RequirementUserTxn rut  WITH (NOLOCK) 
			ON rut.RequirementID = rm.RequirementID
		left JOIN UserMaster umSDM  WITH (NOLOCK) 
			ON umSDM.UserID = CASE WHEN @RoleID=2 THEN 
					CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END
				 ELSE  ISNULL(rut.SDMID,1479) END


		INNER JOIN ClientMaster clm WITH (NOLOCK)  
			ON clm.ClientID = rm.ClientID
		INNER JOIN JobTitleMaster jtm WITH (NOLOCK)  
			ON jtm.JobTitleID = rm.JobTitleID
		INNER JOIN ClientMarkupMaster cmm WITH (NOLOCK)  
			ON cmm.ClientID = clm.ClientID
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
		LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) 
			ON RR.RequirementID = RM.RequirementID
		LEFT OUTER JOIN (
				SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
				FROM EmploymentEnd ED WITH(NOLOCK) 
				WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
						WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
						GROUP BY ED1.EmploymentOATXNID)
				) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID
		WHERE ss.CompanyID=@CompanyID 
			AND ss.ActionID = 7 --Offer Accepted Stage
			AND om.HiringStatusID=2--Hired
			AND ISNULL(e.EmploymentStartDate,OM.OfferAcceptedStartDate) >= @StartDate
			AND ISNULL(e.EmploymentStartDate,OM.OfferAcceptedStartDate) < dateadd(day, 1, @EndDate)
			
		union all

		SELECT  1 as CurrentStatus,
			submissionUser.UserID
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
			,ppuserid
			,rm.JobTypeID as JobTypeID
			,DATEDIFF(DD, om.OfferAcceptedStartDate, CASE WHEN om.OfferAcceptedEndDate < GETDATE() THEN om.OfferAcceptedEndDate ELSE  GETDATE() END) as WorkingDays
			--, DATEDIFF(DD, CASE WHEN om.OfferAcceptedEndDate > @StartDate THEN om.OfferAcceptedEndDate ELSE  @StartDate END, CASE WHEN om.OfferAcceptedEndDate < @EndDate THEN om.OfferAcceptedEndDate ELSE  @EndDate END) as WorkingDays
			,MarkupAmount
			FROM 
			SingleSelection ss WITH (NOLOCK)
		INNER JOIN MultipleSelection ms WITH (NOLOCK)  
			ON ms.SelectionID = ss.SelectionID
		INNER JOIN OfferAcceptedTXN oat WITH (NOLOCK)  
			ON oat.MultipleSelectionID = ms.MultipleSelectionID
		INNER JOIN OfferAcceptedMaster om WITH (NOLOCK)  
			ON om.OfferAcceptedID = oat.OfferAcceptedID
		INNER JOIN ContractTypeMaster CTM WITH (NOLOCK)  
			ON CTM.ContractTypeID= om.ContractTypeID
		LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) 
			ON EOAT.OfferAcceptedTXNID = oat.OfferAcceptedTXNID
		LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) 
			ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
		LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) 
			ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID			
		LEFT JOIN Employment E WITH(NOLOCK) 
			ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
		INNER JOIN Selection s WITH (NOLOCK)  
			ON ss.SelectionID = s.SelectionID
		INNER JOIN RequirementMaster rm WITH (NOLOCK)  
			ON rm.RequirementID = s.RequirementID
		INNER JOIN Candidatemaster cm WITH (NOLOCK)  
			ON cm.CandidateID = s.CandidateID
		LEFT JOIN (
			SELECT isnull(subus.UserID,ms.userID) as userID
				,um.DisplayUserName
				,SelectionID
			FROM MultipleSelection ms WITH (NOLOCK)						
			left join submissionTxn subtxn with(nolock)
				on subtxn.MultipleSelectionID = ms.MultipleSelectionID 
			left join submissionmaster submas  with(nolock)
				on subtxn.SubmissionID = submas.SubmissionID
			left join SubmissionByUser subus  with(nolock)
				on subus.submissionId = submas.SubmissionID
			INNER JOIN UserMaster UM WITH (NOLOCK) ON ms.UserID = um.UserID --and RoleID in (8,14,28,35,36,13)
			
			WHERE ms.ActionTaken = 3 
			) submissionUser  ON submissionUser.SelectionID = s.SelectionID
		left JOIN @tbluser users on users.UserID=submissionUser.UserID
		
		INNER JOIN RequirementUserTxn rut  WITH (NOLOCK) 
			ON rut.RequirementID = rm.RequirementID
		left JOIN UserMaster umSDM  WITH (NOLOCK) 
			ON umSDM.UserID = CASE WHEN @RoleID=2 THEN 
					CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END
				 ELSE  ISNULL(rut.SDMID,1479) END


		INNER JOIN ClientMaster clm WITH (NOLOCK)  
			ON clm.ClientID = rm.ClientID
		INNER JOIN JobTitleMaster jtm WITH (NOLOCK)  
			ON jtm.JobTitleID = rm.JobTitleID
				INNER JOIN ClientMarkupMaster cmm WITH (NOLOCK)  
			ON cmm.ClientID = clm.ClientID
		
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
		LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) 
			ON RR.RequirementID = RM.RequirementID
		LEFT OUTER JOIN (
				SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
				FROM EmploymentEnd ED WITH(NOLOCK) 
				WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
						WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
						GROUP BY ED1.EmploymentOATXNID)
				) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID
			
		WHERE	 ss.CompanyID=@CompanyID 
					AND  EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
					AND CAST( ISNULL(enddate.EEDate, E.ModifiedDate)  AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, ISNULL(enddate.EEDate, E.ModifiedDate) ) AS DATE)
					AND CAST(ISNULL(@EndDate, ISNULL(enddate.EEDate, E.ModifiedDate) ) AS DATE)			
				
				
			
				
			
			)final

		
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
			
			,BillRate=CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE BillRate END
			,PayRate =CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE PayRate  END
			,ActualBillRate = CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE  
					CASE WHEN NewBillRate>0 THEN 
						(CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate)))) 	
					ELSE
						0
					END
				END,ActualPayRate = CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE  CONVERT(DECIMAL(8,2),(newPayRate * PayRateFees)) END
			
			--,GrossProfit = CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE  
			--		CASE WHEN ContractTypeID=7 THEN --permenent
			--			(CONVERT(DECIMAL(10,2),((round(((Billrate*20)/100),2)-cast(((((Billrate*20)/100)*3.75)/100) as numeric(8,2)))/1040)))		
			--		ELSE 
			--			(CONVERT(DECIMAL(10,2),  dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate))-(NewPayRate * PayRateFees)))
			--		END	
			--	END	
				,GrossProfit = CONVERT(DECIMAL(10,2), ( ((WorkingDays*8) *(  CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE  
					CASE WHEN ContractTypeID=7 THEN --permenent
						(CONVERT(DECIMAL(10,2),((round(((Billrate*20)/100),2)-cast(((((Billrate*20)/100)*3.75)/100) as numeric(8,2)))/1040)))		
					ELSE 
						(CONVERT(DECIMAL(10,2),  dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate))-(NewPayRate * PayRateFees)))
					END	
				END		)	)/1040))
						
			,GrossProfitMargin= CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE  
				CASE WHEN ContractTypeID=7 THEN --permenent
						(CONVERT(DECIMAL(10,2), (((round(((Billrate*20)/100),2)-cast(((((Billrate*20)/100)*3.75)/100) as numeric(8,2)))/CASE WHEN Billrate=0 THEN 1 ELSE BillRate END)*100)))
					ELSE
						Convert(decimal(8,2),((dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate))-(Convert(DECIMAL(8,2), NewPayRate )* PayRateFees))/ CASE WHEN Convert(decimal(8,2),NewBillRate) = 0 THEN 1 ELSE  Convert(decimal(8,2),NewBillRate) END)*100)			
					END
				END
			,JobTypeID
			,WorkingDays
		--	,(((BillRate*20) /100)/1040) as SalariedGP
			,((WorkingDays*8) * (CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE  
					CASE WHEN NewBillRate>0 THEN 
						(CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate)))) 	
					ELSE
						0
					END
				END) ) as NetRevenue
			, ((WorkingDays*8) *(  CASE WHEN ClientID=@InhouserClientID THEN 0 ELSE  
					CASE WHEN ContractTypeID=7 THEN --permenent
						(CONVERT(DECIMAL(10,2),((round(((Billrate*20)/100),2)-cast(((((Billrate*20)/100)*3.75)/100) as numeric(8,2)))/1040)))		
					ELSE 
						(CONVERT(DECIMAL(10,2),  dbo.ApplyMarkupOnRate(RequirementID,Convert(DECIMAL(8,2), NewBillRate))-(NewPayRate * PayRateFees)))
					END	
				END		)	) as Profit
				,MarkupAmount

			

		FROM #GPMTable 
		WHERE (@USERID>0 AND SDMID=@UserID OR (@USERID =0 AND 1=1))
		ORDER BY CurrentStatus aSC,EmploymentStartDate desc
				
		DROP Table #GPMTable
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

