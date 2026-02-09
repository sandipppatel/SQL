

CREATE VIEW [dbo].[VW_Hired]  
--/*  
---- Author  : Sandip Patel.  
---- Created On : 25-Mar-2022  
---- Decription : It is generic view for getting the Hired records from sourcepros   
---- Parameters : SELECT Top 10 * from [dbo].[VW_Hired]  
  
----  Chnaged History ----------------  
---- SrNo   Date    Changed  By    Desc  
---- 1    12-07-2022   Sandip Patel   Add Requirement Status Field as output value  
---- 2    09-08-2022   Sandip Patel   Add EmploymentProjectStatusMasterID field as Output value  
---- 3    11-05-2024   Sandip Patel   Add EmploymentExpectedEndDate field as Output value 

----Updated By Haresh Kyada.  
----Date : 07-02-2025  
---- Comment ::The CompanyID should be static in the view, as per the SA migration requirements. The view should return records for both companies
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
 sm1.StatusName, SM1.StatusID,  
 EPSD.EmploymentProjectStatusMasterID,  
 RL.StateName,  
 RL.City,  
 enddate.EEDate as EmploymentExpectedEndDate  
 ,OAT.OfferAcceptedID  
 ,ADPO.AssociateOID
 ,RM.CompanyID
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
 LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1  
 INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3  
 LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
 LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID  
 LEFT OUTER JOIN VW_RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID  
 LEFT OUTER JOIN (  
       SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,  
        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank  
        FROM EmploymentEnd    
                      
     ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1  
 LEFT OUTER JOIN OnboardProcessToAdpTxn ADPO WITH(NOLOCK) ON ADPO.OfferAcceptedID=OAT.OfferAcceptedID  
WHERE --Ms.CompanyID = 1  AND 
Ms.ActionTaken = 7   
 AND ss.ActionID = 7  
 AND OAM.HiringStatusID = 2  
 AND RM.ClientID <> 110

GO

