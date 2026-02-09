CREATE VIEW [dbo].[VW_SC_AdminHeader_AssignmentCompletedCount]     
/*    
  Created By: ravisha joshi    
  Created Date: 14 May 2024    
  Description: Get Current AssignmentCompletedCount in SourceAbled system    
*/    
AS    
    
    
SELECT Ss.SelectionID,MS.MultipleSelectionID,Ss.CandidateID    
       ,RM.RequirementID,SLS.ActionID ,    
                    MS.ActionTaken ,    
                    OAM.HiringStatusID,EPSD.EmploymentProjectStatusMasterID,Ss.CompanyID,RM.ClientID    
     ,RST.StatusID     
     ,E.ModifiedDate    
     , E.CreatedDate    
     ,CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) AS  ACtionTakenDate,    
     CAST (ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE) AS EEDate,    
     CAST (ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) as date) as EMCDate    
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)    
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                                                                   AND MS.ActionTaken = 7    
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID    
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID    
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID    
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager    
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN    
             (    
                 SELECT EmploymentOATXNID,    
                        EmploymentExpectedEndDate AS EEDate,    
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
                 FROM EmploymentEnd WITH (NOLOCK)    
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                          AND enddate.destrank = 1    
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID    
 WHERE RST.StatusID <> 7    
   AND EPSD.EmploymentProjectStatusMasterID IN(3,6,10,13)

GO

