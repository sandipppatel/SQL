
CREATE VIEW [dbo].[VW_NotHired]  
--/*  
---- Author  : Sandip Patel.  
---- Created On : 25-Mar-2022  
---- Decription : It is generic view for getting the Not Hired records from sourcepros   
---- Parameters : SELECT Top 10 * from [dbo].[VW_NotHired]  
  
---- Updated By Sandip Patel.  
---- Date : 09-08-2022  
---- Add Requirement Status Field as output value  
  
----Updated By Haresh Kyada.  
----Date : 07-02-2025  
---- Comment ::The CompanyID should be static in the view, as per the SA migration requirements. The view should return records for both companies
-- */   
as  
SELECT RM.ClientID, S.RequirementID, S.CandidateId, s.SelectionID, Ms.MultipleSelectionID,  
  CAST(isnull(oam.ModifiedDate,oam.CreatedDate) as date) as ActionTakenDate, 7 ActionTaken, 3 HiringStatusID,  
  Assesment.UserID as AssesmentByUserID, MS.UserID as ActionTakenByUserID, Sub.UserId as SubmissionByUserID,   
  OAM.ReasonForNotHiredID , SM1.StatusName, OAM.OfferAcceptedID, OAM.Comment --added by Nehal  
    ,RM.CompanyID
	FROM dbo.Selection AS S WITH (NOLOCK)  
     INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
     INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
     INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
      INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
     INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
     INNER JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1  
     INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3  
     LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
     LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID  
    WHERE --Ms.CompanyID = 1 AND 
	Ms.ActionTaken = 7   
     AND ss.ActionID = 7  
     AND OAM.HiringStatusID = 3  
     AND RM.ClientID <> 110

GO

