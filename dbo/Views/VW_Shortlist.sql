  
CREATE VIEW [dbo].[VW_Shortlist]  
  
--/*  
---- Author  : Sandip Patel.  
---- Created On : 25-Mar-2022  
---- Decription : It is generic view for getting the Shortlisted records from sourcepros   
---- Parameters : SELECT Top 10 * from [dbo].[VW_Shortlist]  
  
  
----Updated By Sandip Patel.  
----Date : 12-07-2021  
---- Commented as per RequirementStatistics report  
  --AND Ss.ActionID NOT IN (8,9,10)   
  --AND MS.ActionTaken NOT IN (8,9,10)  
---- Add Requirement Statusname and StatusID Fields as output value  
  
----Updated By Haresh Kyada.  
----Date : 07-02-2025  
---- Comment ::The CompanyID should be static in the view, as per the SA migration requirements. The view should return records for both companies

-- */ 
AS  
 SELECT   
  RM.ClientID,   
  S.RequirementID,   
  RM.RequirementCode,   
  S.CandidateId,   
  S.SelectionID,   
  MS.MultipleSelectionID,  
  CAST(MS.ActionTakenDate as date) as ActionTakenDate, 4 ActionTaken,   
  Assesment.UserID as AssesmentByUserID, MS.UserID as ActionTakenByUserID, Sub.UserId as SubmissionByUserID,  
  RM.JobTitleID,  
  SS.ActionID,  
  sm1.StatusName,  
  sm1.StatusID, 
  RM.CompanyID
 FROM MultipleSelection MS WITH(NOLOCK)   
  INNER JOIN SingleSelection SS WITH(NOLOCK) on MS.SelectionID=SS.SelectionID   
  INNER JOIN Selection S  WITH(NOLOCK) on S.SelectionID = SS.SelectionID  
  INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID  
  LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID AND Assesment.ActionTaken = 1  
  INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID AND Sub.ActionTaken = 3  
  LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
  LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID  
 WHERE MS.Actiontaken = 4 
 ----AND Ms.CompanyID  = 1   
  AND SS.ActionID >= 4  
  --AND Ss.ActionID NOT IN (8,9,10)   
  --AND MS.ActionTaken NOT IN (8,9,10)  
  AND RM.ClientID <> 110

GO

