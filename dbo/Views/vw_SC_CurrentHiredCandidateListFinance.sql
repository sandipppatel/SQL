CREATE VIEW [dbo].[vw_SC_CurrentHiredCandidateListFinance]
		AS		 	
			
			SELECT DISTINCT CandidateID,S.CompanyID,RequirementID
			FROM Selection S WITH (NOLOCK)
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
			LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
			LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
			LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
			LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID
			LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 	
					) a ON a.EmploymentOATXNID = EOAT.EmploymentOATXNID	AND destrank=1
			WHERE ((EPS.EmploymentProjectStatusMasterID IN (1,12)
			AND (a.EmploymentExpectedEndDate > GETDATE() OR a.EmploymentExpectedEndDate is null))
			OR (EPS.EmploymentProjectStatusMasterID NOT IN (1,11,12,13) AND (CAST(a.EmploymentExpectedEndDate as DateTime) + 10) > GETDATE()))
			AND HSM.HiringStatusID = 2 
			--WHERE ((EPS.EmploymentProjectStatusMasterID IN (1,10,11,12)
			--AND (a.EmploymentExpectedEndDate > GETDATE() OR a.EmploymentExpectedEndDate is null))
			--OR (EPS.EmploymentProjectStatusMasterID IN (2,3,4,6) AND a.EmploymentExpectedEndDate > GETDATE()-10 ))
			--AND HSM.HiringStatusID = 2

GO

