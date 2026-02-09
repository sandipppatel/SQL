
   
CREATE VIEW [dbo].[VW_OfferReceived]    
    
--/*    
---- Author  : Sandip Patel.    
---- Created On : 14-Jul-2022    
---- Decription : It is generic view for getting the Offer received from Candidate records from sourcepros     
---- Parameters : SELECT Top 10 * from [dbo].[VW_OfferReceived]    
     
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
  6 ActionTaken,     
  --OAM.HiringStatusID,--0 HiringStatusID, --Change by Nehal    
  Assesment.UserID as AssesmentByUserID,     
  MS.UserID as ActionTakenByUserID,     
  Sub.UserId as SubmissionByUserID,    
  SS.ActionID, --Added by Nehal    
  RM.JobTypeID,--Added by Nehal    
  sm1.StatusName,    
  RM.CompanyID    
 FROM dbo.Selection AS S WITH (NOLOCK)    
  INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
   INNER JOIN dbo.OfferreceivedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
  INNER JOIN dbo.OfferreceivedMaster AS OAM WITH (NOLOCK) ON OAM.OfferReceivedID = OAT.OfferReceivedID    
  LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1    
  INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3    
  LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
  LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID    
 WHERE MS.ActionTaken = 6    
  AND RM.ClientID  <> 110

GO

