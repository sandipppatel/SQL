

CREATE PROCEDURE [NotUsed_Beta_usp_Report_GPMHired]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 31-10-2019
-- Description	: Get All Record of GPM Report
-- Parameters	: Exec [Beta_usp_Report_GPMHired] '09/01/2015','12/31/2015'
-- =============================================
----DECLARE 
	 @StartDate DATETIME =  NULL --'07/01/2019' --'2017-01-01'
	,@EndDate DATETIME = NULL --'09/30/2019' -- '2017-12-31'
	,@UserID INT = 0
	,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			--if start date or end date is not given get current quarter data 
		--if start date or end date is not given get current quarter data 
		IF @StartDate IS NULL
			SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0) --startdate of current quarter

		IF @EndDate IS NULL
			SET @EndDate = DATEADD(dd, - 1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0)) --enddate of current quarter
		
		IF @UserID IS NULL
			BEGIN
				SET @UserID = 0;
			END;
		;WITH tmpuser as (
			SELECT um.UserID,um.DisplayUserName, um.UserID as ParentUserID,um.DisplayUserName as ParentUser FROM UserMaster UM WITH(NOLOCK)
			INNER JOIN UserRoles UR WITH(NOLOCK)
				ON ur.UserID=UM.UserID 
			WHERE UR.RoleID IN(14)
				AND UM.IsActive=1
			UNION ALL 
			SELECT TR.UserID,TR.DisplayUserName,ReportTo.ParentUserID,parentUser.DisplayUserName as ParentUser  FROM UserMaster TR WITH(NOLOCK)
			--INNER JOIN UserRoles TRUR WITH(NOLOCK)
			--	ON TRUR.UserID=TR.UserID 
			INNER JOIN UserReportAuthority ReportTo WITH(NOLOCK)
				ON ReportTo.UserID=TR.UserID
			inner join UserMaster parentUser WITH(NOLOCK)
				on parentUser.UserID=ReportTo.ParentUserID
			WHERE TR.RoleID IN(8,34,35,13)--ATL Role is under Team Lead
				AND TR.IsActive=1
				AND ReportTo.ParentUserID IN( SELECT um.UserID FROM UserMaster UM WITH(NOLOCK)
					INNER JOIN UserRoles UR WITH(NOLOCK)
						ON ur.UserID=UM.UserID
				AND TR.UserID NOT IN(
					SELECT um.UserID FROM UserMaster UM WITH(NOLOCK)
					INNER JOIN UserRoles UR WITH(NOLOCK)
						ON ur.UserID=UM.UserID 
					WHERE UR.RoleID IN(14)
				) 
				WHERE UM.IsActive=1)
			)
		
			SELECT submissionUser.UserID
			,submissionUser.DisplayUserName as RecruiterName
			,users.ParentUserID
			,users.ParentUser as ParentUserName
			,clm.ClientName
			,rm.RequirementCode
			,rm.RequirementID 
			,jtm.JobTitleText 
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
			,e.EmploymentStartDate
			,EmploymentEndDate = ISNULL(enddate.EEDate,om.OfferAcceptedEndDate) 
			,e.BillRate
			,e.PayRate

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
			
			--,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR.PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1) END)) * 100  AS MarkUp
		INTO #GPMTable FROM SingleSelection ss WITH (NOLOCK)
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
		INNER JOIN Employment E WITH(NOLOCK) 
			ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
		INNER JOIN Selection s WITH (NOLOCK)  
			ON ss.SelectionID = s.SelectionID
		INNER JOIN RequirementMaster rm WITH (NOLOCK)  
			ON rm.RequirementID = s.RequirementID
		INNER JOIN Candidatemaster cm WITH (NOLOCK)  
			ON cm.CandidateID = s.CandidateID
		INNER JOIN (
			SELECT um.UserID
				,um.DisplayUserName
				,SelectionID
			FROM MultipleSelection ms WITH (NOLOCK)
			INNER JOIN UserMaster UM WITH (NOLOCK) ON ms.UserID = um.UserID and RoleID in (8,14)
			WHERE ms.ActionTaken = 3 
			) submissionUser  ON submissionUser.SelectionID = s.SelectionID
		INNER JOIN RequirementUserTxn rut  WITH (NOLOCK) 
			ON rut.RequirementID = rm.RequirementID
		INNER JOIN ClientMaster clm WITH (NOLOCK)  
			ON clm.ClientID = rm.ClientID
		INNER JOIN JobTitleMaster jtm WITH (NOLOCK)  
			ON jtm.JobTitleID = rm.JobTitleID
		INNER JOIN tmpuser users on users.UserID=submissionUser.UserID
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
		INNER JOIN UserMaster tl  WITH (NOLOCK) ON tl.UserID = rut.TeamLead 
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
			AND OM.OfferAcceptedStartDate <= GETDATE()
			AND ((EPSM.EmploymentProjectStatusMasterID IN (6,8) AND datediff(DD, OM.OfferAcceptedStartDate, OM.OfferAcceptedEndDate) >= 30) --For Terminate/resignation should complete 30 days 
				OR (EPSM.EmploymentProjectStatusMasterID NOT IN (6,8) OR EPSM.EmploymentProjectStatusMasterID IS NULL ))
		--)
		SELECT 
			UserID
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
			,BillRate
			,PayRate
			,ActualBillRate=CONVERT(DECIMAL(8,2), (NewBillRate - (NewBillRate * (TotalClientDisc)))) 
			,ActualPayRate=CONVERT(DECIMAL(8,2),(newPayRate * PayRateFees)) 
			,GrossProfit=CONVERT(DECIMAL(8,2), ((NewBillRate - (NewBillRate * (TotalClientDisc))) - (NewPayRate * PayRateFees))) 
			,GrossProfitMargin=Convert(decimal(8,2),(((NewBillRate - (NewBillRate * (TotalClientDisc))) - (NewPayRate * PayRateFees)) / NewBillRate) * 100) 
			
		 FROM #GPMTable 
		WHERE ((@UserID > 0 and ParentUserID = @UserID)
			OR (@UserID =0 and 1=1))
		ORDER BY EmploymentStartDate desc
		
		DROP Table #GPMTable
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

