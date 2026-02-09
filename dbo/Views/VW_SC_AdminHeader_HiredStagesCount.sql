CREATE VIEW [dbo].[VW_SC_AdminHeader_HiredStagesCount]     
/*    
  Created By: ravisha joshi    
  Created Date: 14 May 2024    
  Description: Get Current hiring Count in SourceAbled system    
*/    
AS    
SELECT S.SelectionID,MS.MultipleSelectionID,S.CandidateID    
       ,RM.RequirementID,SS.ActionID ,    
                    MS.ActionTaken ,    
                    OAM.HiringStatusID,EPSD.EmploymentProjectStatusMasterID,S.CompanyID,RM.ClientID    
     ,RST.StatusID     
     ,CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) AS  ACtionTakenDate,    
     CAST (ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE) AS EEDate,    
     OAM.ContractTypeID as OfferContractTypeID    
     ,CASE WHEN EPSD.EmploymentProjectStatusMasterID IN (1,11)     
       THEN CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)    
       WHEN EPSD.EmploymentProjectStatusMasterID = 12    
          THEN CAST(ISNULL(EPSD.SelectedForConversionDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)    
       ELSE     
       CAST (ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE) END AS OfferModifiedDate    
             FROM Selection S WITH (NOLOCK)    
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
      INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID    
                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  INNER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                  LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal    
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID    
                  LEFT OUTER JOIN    
             (    
                 SELECT EmploymentOATXNID,    
                        EmploymentExpectedEndDate AS EEDate,    
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
                 FROM EmploymentEnd    
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                          AND enddate.destrank = 1    
    
  WHERE SS.ActionID = 7    
                   AND MS.ActionTaken = 7    
                   --AND OAM.HiringStatusID = 2                     
                   AND EPSD.EmploymentProjectStatusMasterID IN(1,3,6,8,9,11,12,13)    
                 AND RM.ClientID <> 110            
    AND RST.StatusID <> 7

GO

