CREATE VIEW [dbo].[VW_Rejection]  
--/*  
---- Author  : Sandip Patel.  
---- Created On : 20-Jul-2022  
---- Decription : It is generic view for getting the Rejection records from sourcepros   
---- Parameters : SELECT Top 10 * from [dbo].[VW_Rejection]  
----  SrNo   Updated Date  Updated By    Desc  
---- 1   03-July-2023  Sandip Patel     As per discussion with Bhavin. Rejection count should be calculated when candidate reject during the Submission, Shortlisted and Interview Stages.  
---- 3   09-aug-2025   Sandip Patel     Change code in Inner join to Left Join when Assessment did.

----Updated By Haresh Kyada.  
----Date : 07-02-2025  
---- Comment ::The CompanyID should be static in the view, as per the SA migration requirements. The view should return records for both companies
----Update By Sandip Patel.
----Date: 09-aug-2025 
----Desc: Change code in Inner join to Left Join when Assessment did. 
-- */  

as    
WITH Rej as(  
 SELECT RM.ClientID,   
  S.RequirementID,   
  S.CandidateId,   
  s.SelectionID,   
  Ms.MultipleSelectionID,  
  CAST(MS.ActionTakenDate as date) as ActionTakenDate,   
  9 ActionTaken,   
  Assesment.UserID as AssesmentByUserID,   
  MS.UserID as ActionTakenByUserID,  
  RM.JobTitleID,  
  SS.ActionID,  
  RM.RequirementCode,  
  CM.ClientName,  
  sm1.StatusName,  
  (select top 1 MSs.ActionTaken FROM MultipleSelection MSS WITH(NOLOCK)   
    left JOIN [dbo].[VW_Submission] SBT WITH(NOLOCK) ON SBT.MultipleSelectionID = MSS.MultipleSelectionID and SBT.SubmissionStatus = 2  
    WHERE --MSS.ActionTaken not in (3,4,5)   
    ((MSS.ActionTaken = 3 and SBT.SubmissionStatus = 2)  
     OR (MSS.ActionTaken in (4,5) and 1=1))  
     and MSS.SelectionID = s.SelectionID Order by MSS.ActionTaken DESC )as MSActionTaken  
	 ,RM.CompanyID
  FROM dbo.Selection AS S WITH (NOLOCK)   
       INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
       INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID   
       INNER JOIN dbo.RejectedMaster AS RJT WITH (NOLOCK) ON RJT.MultipleSelectionID = MS.MultipleSelectionID          
       INNER JOIN dbo.RequirementMaster AS RM WITH (NOLOCK) ON RM.requirementID  = S.requirementID       
       LEFT JOIN MultipleSelection Assesment WITH (NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1  
       INNER JOIN ClientMaster CM WITH (NOLOCK) ON cm.ClientID = RM.ClientID  
       LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
       LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID  
      WHERE --Ms.CompanyID=1  AND 
	  MS.ActionTaken = 9  
        AND ss.ActionID = 9  
        AND cm.ClientAccountTypeID = 1  
        AND CM.ClientId  <> 110  
        --AND CAST(MS.ActionTakenDate as date) between CAST('2023-06-11 00:00:00.000' as date)   
        --    AND CAST('2023-06-17 00:00:00.000' as date)  
          
        --AND S.RequirementID = 106781  
   
    )  
    Select * from Rej Where MSActionTaken in (3,4,5)

GO

