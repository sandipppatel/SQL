CREATE VIEW [dbo].[vw_CandidateEmployementDetail]
as
SELECT S.SelectionID, S.RequirementID, S.CandidateID, CM.CandidateName, S.SelectionDate, EM.EmploymentMasterID, EM.QB_Employee_Id,
		QBE.QB_Employee_Name,
		TotalHours =  (SELECT CAST(sum(QB_Total_Minutes) / 60 as int) +  CAST(( sum(QB_Total_Minutes) % 60)as decimal(5,2))/100     FROM QuickBookTimesheetMaster
				 GROUP BY QB_Employee_Id HAVING QB_Employee_Id = EM.QB_Employee_Id )
		FROM Selection S WITH(NOLOCK) 
			INNER JOIN MultipleSelection MS WITH(NOLOCK) 
				ON S.SelectionID = MS.SelectionID
			INNER JOIN OfferAcceptedTXN OATXN WITH(NOLOCK)
				ON OATXN.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH(NOLOCK)
				ON EOATXN.OfferAcceptedTXNID = OATXN.OfferAcceptedTXNID
			INNER JOIN EmploymentMaster EM WITH(NOLOCK)
				ON EM.EmploymentMasterID = EOATXN.EmploymentMasterID
			INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)
				ON CM.CandidateID = EM.CandidateID
			LEFT OUTER JOIN QuickBookEmployeeMaster QBE WITH(NOLOCK)
				ON QBE.QB_Employee_Id = EM.QB_Employee_Id
WHERE ActionTaken = 7

GO

