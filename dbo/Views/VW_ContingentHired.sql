CREATE VIEW [dbo].[VW_ContingentHired]
/*
		Contingent Hired = 21 Action Taken ID
*/
as
SELECT RM.ClientID, S.RequirementID, S.CandidateId, s.SelectionID, Ms.MultipleSelectionID,
	   CAST(isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) as DATE) as ActionTakenDate, 21 ActionTaken, 21 HiringStatusID,
	 Assesment.UserID as AssesmentByUserID, MS.UserID as ActionTakenByUserID, Sub.UserId as SubmissionByUserID,
	 E.EmploymentStartDate as EmploymentStartDate, EmploymentProjectStatusMasterID
FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN ClientMaster CL WITH(NOLOCK)	ON RM.ClientID=CL.ClientID
 				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1
				INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3
				
				WHERE SS.ActionID=7	
					AND MS.ActionTaken=7  
					AND  OAM.HiringStatusID = 2  
					AND EmploymentProjectStatusMasterID in (1)
					AND RST.StatusID <> 7;

GO

