

CREATE VIEW [dbo].[VW_OfferAccepted]  
--/*  
---- Author  : Sandip Patel.  
---- Created On : 25-Mar-2022  
---- Decription : It is generic view for getting the Shortlisted records from sourcepros   
---- Parameters : SELECT Top 10 * from [dbo].[VW_Shortlist]  
  
  
----Updated By Sandip Patel.  
----Date : 12-07-2021  
---- Add Requirement Status Field as output value  

----Updated By Haresh Kyada.  
----Date : 07-02-2025  
---- Comment ::The CompanyID should be static in the view, as per the SA migration requirements. The view should return records for both companies

----Update By Sandip Patel.
----Date: 09-aug-2025 
----Desc: Change code in Inner join to Left Join when Assessment did.  


-- */  
AS  
 SELECT   
  RM.ClientID,   
  S.RequirementID,   
  S.CandidateId,   
  S.SelectionID,   
  MS.MultipleSelectionID,  
  CAST(MS.ActionTakenDate as DATE) as ActionTakenDate,   
  7 ActionTaken,   
  OAM.HiringStatusID,--0 HiringStatusID, --Change by Nehal  
  Assesment.UserID as AssesmentByUserID,   
  MS.UserID as ActionTakenByUserID,   
  Sub.UserId as SubmissionByUserID,  
  SS.ActionID, --Added by Nehal  
  OAT.OfferAcceptedTXNID,--Added by Nehal  
  OAM.OfferAcceptedID,--Added by Nehal  
  OAM.ReasonForNotHiredID,--Added by Nehal  
  OAM.CreatedDate,--Added by Nehal  
  OAM.ModifiedDate,--Added by Nehal  
  CAST(OAM.OfferAcceptedStartDate as DATE) as OfferAcceptedStartDate,--Added by Nehal  
  CAST(OAM.OfferAcceptedEndDate as DATE) as OfferAcceptedEndDate,--Added by Nehal  
  OAM.Comment,--Added by Nehal  
  RM.JobTypeID,--Added by Nehal  
  CONVERT(varchar(13),OAM.PayRateToCandidate) as 'PayRateToCandidate',--Added by Nehal  
  CONVERT(varchar(13),OAM.BillRateFromClient) as 'BillRateFromClient',--Added by Nehal  
  sm1.StatusName,  
  sm1.StatusID,
  RM.CompanyID
 FROM dbo.Selection AS S WITH (NOLOCK)  
  INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
   INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
  LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1  
  INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3  
  LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
  LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID  
 WHERE --MS.CompanyID = 1  AND 
 MS.ActionTaken = 7  
  AND SS.ActionID >= 7  
  AND RM.ClientID <> 110

GO

