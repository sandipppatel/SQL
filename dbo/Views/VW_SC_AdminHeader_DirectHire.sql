CREATE VIEW [dbo].[VW_SC_AdminHeader_DirectHire]    
/*    
  Created By: ravisha joshi    
  Created Date: 15 May 2024    
  Description: Get Current hireing Count in SourceAbled system    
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
        AND EPSD.EmploymentProjectStatusMasterID IN(11,9)

GO

