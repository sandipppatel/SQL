




 CREATE VIEW [dbo].[VW_Prospective]
/*
----	Author	 : Sandip Patel.
----	Created On : 25-Mar-2022
----	Decription : It is generic view for getting the Prospective records from sourcepros 
----	Parameters : SELECT Top 10 * from [dbo].[VW_Prospective]

----  Chnaged History ----------------
----	SrNo			Date				Changed  By				Desc
----	1				12-07-2022			Sandip Patel			Add Requirement Status Field as output value
----
-- */

 As
 SELECT CM.ClientID, 
		S.RequirementID, 
		S.CandidateId, 
		s.SelectionID, 
		Ms.MultipleSelectionID,
		CAST(MS.ActionTakenDate as date) as ActionTakenDate, 
		2 ActionTaken, 
		Assesment.UserID as AssesmentByUserID, 
		MS.UserID as ActionTakenByUserID,
		RM.JobTitleID,
		SS.ActionID,
		RM.RequirementCode,
		CM.ClientName, 
		SM.StatusID,
		RM.CompanyID
				FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK) ON cm.ClientID = RM.ClientID
				INNER JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1
				LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
				WHERE Ms.CompanyID=1
					AND MS.ActionTaken = 2
					AND cm.ClientAccountTypeID = 1
					AND RM.ClientID <> 110

GO

