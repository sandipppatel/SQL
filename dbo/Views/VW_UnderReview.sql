CREATE VIEW [dbo].[VW_UnderReview]  
--/*  
---- Author  : Sandip Patel.  
---- Created On : 05-Jun-2023  
---- Decription : It is generic view for getting the Under Review records from sourcepros   
---- Parameters : SELECT Top 10 * from [dbo].[VW_UnderReview]  

----Updated By Haresh Kyada.  
----Date : 07-02-2025  
---- Comment ::The CompanyID should be static in the view, as per the SA migration requirements. The view should return records for both companies
-- */
AS  
with AA as(  
Select  SelectionID  from IntensityDetailSelection with(NOLOCK) where ResumeStatus = 5  
), UR as(  
Select * from AA   
Where not Exists(select 1 from IntensityDetailSelection i with(NOLOCK) where i. SelectionID = AA.SelectionID and ResumeStatus in (1,2,3,6,7) )  
  
--Select * from #tt  
)  
SELECT CAST(MS.ActionTakenDate as date) as ActionTakenDate,   
  3 ActionTaken,   
  Assesment.UserID as AssesmentByUserID,   
  MS.UserID as ActionTakenByUserID,   
  SubmissionStatus,  
  RM.JobTitleID,  
  SS.ActionID,  
  MS.ActionTaken as ActionTakenFor,  
  RM.RequirementID,  
  RM.RequirementCode,  
  CM.ClientName,  
  RM.CreatedDate,  
  SM.SubmissionID,  
  sm1.StatusName,  
  SM1.StatusID,  
  S.CandidateId,  
  s.SelectionID  
  FROM MultipleSelection MS WITH (NOLOCK)  
     INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
     INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID   
     INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
     INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
     INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID  
     INNER JOIN ClientMaster CM WITH(NOLOCK) ON cm.ClientID = RM.ClientID  
     INNER JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1  
     LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
     LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID  
    WHERE --Ms.CompanyID = 1 AND 
	MS.ActionTaken=3     
     AND SS.ActionID = 3  
     AND cm.ClientAccountTypeID = 1  
     AND SM.SubmissionStatus  = 1  
     AND RM.ClientID <> 110  
     AND EXISTS(Select 1 from UR Where UR.SelectionID = s.SelectionID)  
      --AND MS.ActionTakenDate between CAST('2023-06-04' as date) and CAST('2023-06-10' as date)   

GO

