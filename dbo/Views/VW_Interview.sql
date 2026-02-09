CREATE VIEW [dbo].[VW_Interview]    
--/*    
---- Author  : Sandip Patel.    
---- Created On : 25-Mar-2022    
---- Decription : It is generic view for getting the Interview records from sourcepros     
---- Parameters : SELECT Top 10 * from [dbo].[VW_Interview]    
    
    
----Updated By Sandip Patel.    
----Date : 12-07-2021    
---- Commented as per RequirementStatistics report    
  --AND (MS.ActionTaken NOT IN (8,9,10))    
  --AND MS.ActionTaken >= 5 --Changed by Nehal - it was MS.ActionTaken = 5    
    
---- Added Code below    
  -- AND SS.ActionID >= 5    
  -- AND MS.ActionTaken = 5    
  -- AND SS.ActionID NOT IN(8, 9, 10)    
---- Add Requirement StatusName and StatusID Fields as output value    
  
----Updated By Haresh Kyada.    
----Date : 07-02-2025    
---- Comment ::The CompanyID should be static in the view, as per the SA migration requirements. The view should return records for both companies  
  
----Update By Sandip Patel.  
----Date: 09-aug-2025   
----Desc: Change code in Inner join to Left Join when Assessment did. 

----Update By Sandip Patel.  
----Date: 25-Sep-2025   
----Desc: Update code for Optimizing the  InterviewDetail Code. Commented old and add new. Implimented Cross Apply Block  
  
-- */   
AS    
 SELECT     
  RM.ClientID,     
  S.RequirementID,    
  RM.RequirementCode,    
  S.CandidateId,     
  S.SelectionID,     
  MS.MultipleSelectionID,    
  CAST(MS.ActionTakenDate as date) as ActionTakenDate,     
  CAST(IDtl.InterviewDateTime as DATE) as InterviewTakenDate,    
  CAST(IM.InterviewDateTime as DATE) as InterviewDateTime,    
  5 ActionTaken,     
  InterviewResultID,    
  Assesment.UserID as AssesmentByUserID,     
  MS.UserID as ActionTakenByUserID,     
  Sub.UserId as SubmissionByUserID,    
  IM.InterviewID,    
  RM.JobTitleID,    
  SS.ActionID,    
  sm1.StatusName,    
  sm1.StatusID,  
  RM.CompanyID  
  FROM MultipleSelection MS WITH (NOLOCK)    
  INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID    
  INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID    
  INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = MS.SelectionID    
  INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID = MS.SelectionID    
  --INNER JOIN (SELECT     
  --    ID.InterviewDetailID,    
  --    ID.InterviewID,    
  --    ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID DESC) srno,    
  --    InterviewDateTime    
  --   FROM InterviewDetail ID WITH (NOLOCK)    
  --   ) IDtl ON IDtl.InterviewID = IM.InterviewID AND IDtl.srno = 1   
  CROSS APPLY (SELECT TOP 1     
      InterviewDateTime    
     FROM InterviewDetail ID WITH (NOLOCK) 
        WHERE ID.InterviewID = IM.InterviewID ORDER by ID.InterviewID, ID.InterviewDetailID DESC 
     ) IDtl
  INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID    
  LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1    
  INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3    
  LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
  LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID    
 WHERE ---Ms.CompanyID = 1    AND   
 SS.ActionID >= 5    
  AND MS.ActionTaken = 5    
  AND SS.ActionID NOT IN(8, 9, 10)    
  --AND (MS.ActionTaken NOT IN (8,9,10))    
  --AND MS.ActionTaken >= 5 --Changed by Nehal - it was MS.ActionTaken = 5    
  AND RM.ClientID <> 110

GO

