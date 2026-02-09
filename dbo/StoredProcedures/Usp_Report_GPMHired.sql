

CREATE PROCEDURE [Usp_Report_GPMHired]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 02-06-2016
	-- Description	: Get All Record of GPM Report
	-- Parameters	: Exec [Usp_Report_GPMHired] '09/01/2015','12/31/2015'
     -- DECLARE 
	-- =============================================
----DECLARE 
	 @StartDate DATETIME =  NULL --'07/01/2019' --'2017-01-01'
	,@EndDate DATETIME = NULL --'09/30/2019' -- '2017-12-31'
	,@UserID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		--if start date or end date is not given get current quarter data 
		IF @StartDate IS NULL
			SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0) --startdate of current quarter

		IF @EndDate IS NULL
			SET @EndDate = DATEADD(dd, - 1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0)) --enddate of current quarter
		
		IF @UserID IS NULL
		  BEGIN
			 SET @UserID = 0;
		  END;

		  ;WITH SS AS(
		  SELECT submissionUser.UserID as TRUserID
			,submissionUser.DisplayUserName as TRName
			,clm.ClientName as Client
			,rm.RequirementCode
			,rm.RequirementID 
			,jtm.JobTitleText as JobTitle
			,cm.CandidateID
			,ISNULL(nullif(CONCAT (
						CM.FirstName
						,' '
						,NULLIF(CONCAT (
								CM.LastName
								,' '
								), ' ')
						), ''), CM.EMAIL) AS Candidate
			--,om.BillRateFromClient AS 'BillRate'
			--,om.PayRateToCandidate AS 'PayRate'
			,e.BillRate
			,e.PayRate
			---------,(e.BillRate - (e.BillRate * 0.04)) AS ActualBillRate 
			------,(e.BillRate - (e.BillRate * (
			------Select  CASE WHEN ISNULL((Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID),0) = 0.000 
			------	THEN 0.0239
			------	ELSE
			------	(Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID)
			------	 END
			------))) AS ActualBillRate 
			------,(e.PayRate * 1.17) AS ActualPayRate
			--------,((e.BillRate - (e.BillRate * 0.04)) - (e.PayRate * 1.17)) AS GP
			------,((e.BillRate - (e.BillRate * (
			------Select  CASE WHEN ISNULL((Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID),0) = 0.000 
			------	THEN 0.0239
			------	ELSE
			------	(Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID)
			------	 END
			------))) - (e.PayRate * 1.17)) AS GP
			--------,Convert(decimal(8,2),(((e.BillRate - (e.BillRate * 0.04)) - (e.PayRate * 1.17)) / CASE WHEN Convert(decimal(8,2),e.BillRate) = 0 THEN 1 ELSE  Convert(decimal(8,2),e.BillRate) END) * 100) AS GPM
			------,Convert(decimal(8,2),(((e.BillRate - (e.BillRate * (
			------Select  CASE WHEN ISNULL((Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID),0) = 0.000 
			------	THEN 0.0239
			------	ELSE
			------	(Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID)
			------	 END
			------))) - (e.PayRate * 1.17)) / CASE WHEN Convert(decimal(8,2),e.BillRate) = 0 THEN 1 ELSE  Convert(decimal(8,2),e.BillRate) END) * 100) AS GPM
			--------,ActualBillRate = om.BillRateFromClient - (om.BillRateFromClient * isNull(cd.TotalClientDisc, 0))
			--------,ActualBillRate = e.BillRate - ( isNull(cd.TotalClientDisc, 0))
			--------,ActualPayRate = CASE 
			--------	WHEN om.ContractTypeID IN (
			--------			1
			--------			,3
			--------			,4
			--------			) --Employment-Agreement,W2/Corp-To-Corp,W2-ExhibitA
			--------		THEN e.PayRate * 1.17
			--------	ELSE e.PayRate
			--------	END
			,CASE WHEN e.PayRateTypeID=5 THEN e.BillRate/1896 
			WHEN e.PayRateTypeID=4 THEN  e.BillRate/158
			WHEN  e.PayRateTypeID=3 THEN  e.BillRate/79
			WHEN  e.PayRateTypeID=2 THEN  e.BillRate/39.50
			ELSE E.BillRate
			END as NewBillRate
			,CASE WHEN e.PayRateTypeID=5 THEN e.PayRate/1896 
			WHEN e.PayRateTypeID=4 THEN  e.PayRate/158
			WHEN  e.PayRateTypeID=3 THEN  e.PayRate/79
			WHEN  e.PayRateTypeID=2 THEN  e.PayRate/39.50
			ELSE E.PayRate
			END as NewPayRate
			,TotalClientDisc=ISNULL(cd.TotalClientDisc,0.0239)
			,PayRateFees=CASE WHEN CTM.ContractTypeID=2 THEN 1 ELSE 1.17 END 



			,e.EmploymentStartDate
			,EmploymentEndDate = ISNULL(enddate.EEDate,om.OfferAcceptedEndDate) 
			--,case when uparent.parentUSerID=tl.UserID then tl.UserID else   UMM.UserID end as TLUserID
			--,case when uparent.parentUSerID=tl.UserID then tl.DisplayUserName else UMM.DisplayUserName end as TLName --whoever TR has worked on the candidate placement, that TL should get commission - 27 July 2017
			,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1) END)) * 100  AS MarkUp
			,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(RR.BillRateFromClient, 1) END)) * 100 AS GrossMargin_old
			,CTM.ContractTypeText
			,CASE WHEN UMM.RoleID in (2,6) THEN 
					TL.UserID					
				ELSE	
					CASE WHEN uparent.ParentUserID=tl.UserID THEN 
						tl.UserID 
					ELSE 
						UMM.UserID 
					END
				END AS TLUserID
			,CASE WHEN UMM.RoleID in (2,6) THEN 
					TL.DisplayUserName	
				ELSE
					CASE WHEN uparent.ParentUserID=tl.UserID THEN 
						tl.DisplayUserName 
					ELSE 
						UMM.DisplayUserName 
					END 
				END AS TLName
		FROM SingleSelection ss WITH (NOLOCK)
		INNER JOIN MultipleSelection ms WITH (NOLOCK)  ON ms.SelectionID = ss.SelectionID
		INNER JOIN OfferAcceptedTXN oat WITH (NOLOCK)  ON oat.MultipleSelectionID = ms.MultipleSelectionID
		INNER JOIN OfferAcceptedMaster om WITH (NOLOCK)  ON om.OfferAcceptedID = oat.OfferAcceptedID
		inner join ContractTypeMaster CTM WITH (NOLOCK)  ON CTM.ContractTypeID= om.ContractTypeID
		LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = oat.OfferAcceptedTXNID
		LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
		LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID			
		INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
		INNER JOIN Selection s WITH (NOLOCK)  ON ss.SelectionID = s.SelectionID
		INNER JOIN RequirementMaster rm WITH (NOLOCK)  ON rm.RequirementID = s.RequirementID
		INNER JOIN Candidatemaster cm WITH (NOLOCK)  ON cm.CandidateID = s.CandidateID
		INNER JOIN (
			SELECT um.UserID
				,um.DisplayUserName
				,SelectionID
			FROM MultipleSelection ms WITH (NOLOCK)
			INNER JOIN UserMaster UM WITH (NOLOCK) ON ms.UserID = um.UserID and RoleID in (8,14)
			--AND  UM.IsActive=1 --remove deactive flag due to required need to show in GPM count 04/10/2019
			WHERE ms.ActionTaken = 3 
			) submissionUser  ON submissionUser.SelectionID = s.SelectionID
		INNER JOIN RequirementUserTxn rut  WITH (NOLOCK) ON rut.RequirementID = rm.RequirementID
		INNER JOIN ClientMaster clm WITH (NOLOCK)  ON clm.ClientID = rm.ClientID
		INNER JOIN JobTitleMaster jtm WITH (NOLOCK)  ON jtm.JobTitleID = rm.JobTitleID

		INNER JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = submissionUser.UserID
		INNER JOIN UserMaster UMM WITH (NOLOCK) ON UMM.UserID = URA.ParentUserID
		INNER JOIN UserReportAuthority uparent WITH (NOLOCK) ON uparent.UserID = UMM.UserID
		INNER JOIN UserMaster umparent WITH (NOLOCK) ON uparent.UserID = umparent.UserID

		LEFT JOIN (
			SELECT ClientID
				,Sum(CASE 
						WHEN DiscountPercentage >= 1
							THEN DiscountPercentage / 100
						ELSE DiscountPercentage
						END) AS TotalClientDisc
			FROM ClientDiscount  WITH (NOLOCK) 
			GROUP BY ClientID
			) cd ON cd.ClientID = rm.ClientID
		INNER JOIN UserMaster tl  WITH (NOLOCK) ON tl.UserID = rut.TeamLead 
		LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
		LEFT OUTER JOIN (
				SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
				FROM EmploymentEnd ED WITH(NOLOCK) 
				WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
						WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
						GROUP BY ED1.EmploymentOATXNID)
				) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID
		WHERE ss.ActionID = 7 --Offer Accepted Stage
			AND om.HiringStatusID=2--Hired
			--AND MS.CreationDate >= @StartDate
			--AND MS.CreationDate < dateadd(day, 1, @EndDate)
			AND ISNULL(e.EmploymentStartDate,OM.OfferAcceptedStartDate) >= @StartDate
			AND ISNULL(e.EmploymentStartDate,OM.OfferAcceptedStartDate) < dateadd(day, 1, @EndDate)

			--AND TL.IsActive=1--Active User
			--AND ((@UserID > 0 and TL.UserID = @UserID)
			--	OR (@UserID =0 and 1=1))
			--AND TL.userID = @userID
			AND OM.OfferAcceptedStartDate <= GETDATE()
			AND ((EPSM.EmploymentProjectStatusMasterID IN (6,8) AND datediff(DD, OM.OfferAcceptedStartDate, OM.OfferAcceptedEndDate) >= 30) --For Terminate/resignation should complete 30 days 
					OR (EPSM.EmploymentProjectStatusMasterID NOT IN (6,8) OR EPSM.EmploymentProjectStatusMasterID IS NULL ))
			-- AND umparent.RoleID in (14,13,28)
			 
	   )Select TRUserID
				,TRName	
				,Client	
				,RequirementCode	
				,RequirementID	
				,JobTitle	
				,CandidateID	
				,Candidate	
				,BillRate	
				,PayRate	
				,ActualBillRate=CONVERT(DECIMAL(8,2), (NewBillRate - (NewBillRate * (TotalClientDisc)))) 
			     ,ActualPayRate=CONVERT(DECIMAL(8,2),(newPayRate * PayRateFees)) 
			     ,GP=CONVERT(DECIMAL(8,2), ((NewBillRate - (NewBillRate * (TotalClientDisc))) - (NewPayRate * PayRateFees))) 
			     ,GPM=Convert(decimal(8,2),(((NewBillRate - (NewBillRate * (TotalClientDisc))) - (NewPayRate * PayRateFees)) / NewBillRate) * 100) 
				,EmploymentStartDate	
				,EmploymentEndDate	
				,MarkUp	
				,GrossMargin_old	
				,ContractTypeText	
				,TLUserID	
				,TLName 
				from SS where ((@UserID > 0 and TLUserID = @UserID)
					   OR (@UserID =0 and 1=1))

				 	ORDER BY EmploymentStartDate desc
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

