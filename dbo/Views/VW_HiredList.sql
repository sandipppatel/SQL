CREATE VIEW [dbo].[VW_HiredList]
--/*
----	Author	   : Sandip Patel.
----	Created On : 12-Dec-2024
----	Decription : It is generic view for getting the Hired records without EmploymentExpectedEndDate 
--                    from sourcepros 
----	Parameters : SELECT Top 10 * from [dbo].[VW_HiredList]
-- */
as
SELECT 
	RM.ClientID, 
	S.RequirementID, 
	S.CandidateId, 
	S.SelectionID, 
	MS.MultipleSelectionID,
	CAST(ISNULL(E.EmploymentStartDate,oam.OfferAcceptedStartDate) as DATE) as ActionTakenDate, 
	7 ActionTaken, 
	2 HiringStatusID,
	Assesment.UserID as AssesmentByUserID, 
	MS.UserID as ActionTakenByUserID, 
	Sub.UserId as SubmissionByUserID,
	EOATXN.EmploymentOATXNID AS EmploymentOATXNID, -- Added by Nehal for Graph
	CAST(E.EmploymentStartDate AS DATE) AS EmploymentStartDate, -- Added by Nehal for Graph
	sm1.StatusName,	SM1.StatusID,
	EPSD.EmploymentProjectStatusMasterID,
	RL.StateName,
	RL.City
	--enddate.EEDate as EmploymentExpectedEndDate
FROM dbo.Selection AS S WITH (NOLOCK)
	INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
	INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
	INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
 	INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
	INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
	INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
	INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
	LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
	LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
	INNER JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1
	INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3
	LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
	LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID
	LEFT OUTER JOIN VW_RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
	--LEFT OUTER JOIN (
	--						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
	--							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
	--							FROM EmploymentEnd  
                    
	--				) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
WHERE Ms.CompanyID = 1
	AND Ms.ActionTaken = 7	
	AND ss.ActionID = 7
	AND OAM.HiringStatusID = 2
	AND RM.ClientID <> 110

GO

