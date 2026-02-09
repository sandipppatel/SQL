CREATE VIEW [dbo].[VW_DirectHire]    
/*    
  Created By: Sunil jadhav    
  Created Date: 04 Nov 2022    
  Description: Get Current hireing Count in SourceAbled system    
   /*----------------------------------------------------------------------------------------------------      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.   UpdatedDate      UpdatedBy                   Description      
1.    27 Oct 2025    Vaibhavi Raval EmploymentProjectStatusMasterID = 11 written, But for TA it is 15. - Fixed  
----------------------------------------------------------------------------------------------------*/   
*/    
AS     
    
    
     SELECT    
            S.SelectionID,MS.MultipleSelectionID,S.CandidateID    
                 ,RM.RequirementID,SS.ActionID ,    
                    MS.ActionTaken ,    
                    OAM.HiringStatusID,EPSD.EmploymentProjectStatusMasterID,S.CompanyID,RM.ClientID    
     ,RST.StatusID ,    
     EOATXN.EmploymentOATXNID    
     ,CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) AS  ACtionTakenDate    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                   INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    
             WHERE SS.ActionID = 7    
                   AND Ms.actionTaken = 7    
                   AND OAM.HiringStatusID IN (1, 2)    
        AND EPSD.EmploymentProjectStatusMasterID IN(15,9)

GO

