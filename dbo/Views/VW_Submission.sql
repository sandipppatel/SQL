
CREATE VIEW [dbo].[VW_Submission]  
--/*  
---- Author  : Sandip Patel.  
---- Created On : 25-Mar-2022  
---- Decription : It is generic view for getting the Submission records from sourcepros   
---- Parameters : SELECT Top 10 * from [dbo].[VW_Submission]  
  
  
----Updated By Sandip Patel.  
----Date : 26-07-2021  
---- Add Requirement Statusname and StatusID Fields as output value  
----Date : 05-Jun-2023 Add intensity for considering the Pending for Review status.  
  
----Updated By Haresh Kyada.  
----Date : 07-02-2025  
---- Comment ::The CompanyID should be static in the view, as per the SA migration requirements. The view should return records for both companies
-- */  
AS  
SELECT CM.ClientID,   
  S.RequirementID,   
  S.CandidateId,   
  S.SelectionID,   
  MS.MultipleSelectionID,  
  CAST(MS.ActionTakenDate as datetime) as ActionTakenDate,   
  3 ActionTaken,   
  Assesment.UserID as AssesmentByUserID,   
  MS.UserID as ActionTakenByUserID,   
  SubmissionStatus,  
  RM.JobTitleID,  
  SS.ActionID,  
  MS.ActionTaken as ActionTakenFor,  
  RM.RequirementCode,  
  CM.ClientName,  
  RM.CreatedDate,  
  SM.SubmissionID,  
  sm1.StatusName,  
  SM1.StatusID,  
  IntensityStatusID  = Isnull((Select top 1 ResumeStatus from IntensityDetailSelection I with(NOLOCK) where I.SelectionID = S.SelectionID and ResumeStatus = 6),0),  
  RM.CompanyID
  FROM MultipleSelection MS WITH (NOLOCK)  
     INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
     INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID   
     INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
     INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
     INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID  
     INNER JOIN ClientMaster CM WITH(NOLOCK) ON cm.ClientID = RM.ClientID  
     LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1  
     LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
     LEFT JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID  
    WHERE --Ms.CompanyID = 1 AND 
	 MS.ActionTaken = 3     
     AND SS.ActionID >= 3   
     AND ((Ms.CompanyID <> 1 and 1 = 1) OR ( Ms.CompanyID = 1 and  cm.ClientAccountTypeID = 1 ))
     AND RM.ClientID <> 110

GO

