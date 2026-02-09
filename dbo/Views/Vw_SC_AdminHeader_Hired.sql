CREATE VIEW [dbo].[Vw_SC_AdminHeader_Hired]      
/*      
    Created By : Ravisha    
    Created Date: 25 Apr 2024      
    Description : Generic view for Dashboard      
         
*/      
      
AS      
SELECT MS.MultipleSelectionID,S.CompanyID,RM.ClientID,RM.RequirementID,RST.StatusID,RM.DepartmentID,RM.CostCenterNumber,ReqLocation.CityID,ReqLocation.StateID,OAM.HiringStatusID,SS.ActionID,Ms.ActionTaken,      
EPSD.EmploymentProjectStatusMasterID, E.EmploymentStartDate, OAM.OfferAcceptedStartDate , MS.ActionTakenDate , S.CandidateID , EPSM.EmploymentProjectStatusText, CMs.ClientName                  
                                 
                   FROM MultipleSelection MS WITH (NOLOCK)      
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID      
                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID      
       LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3      
      LEFT JOIN UserMaster SubUM WITH (NOLOCK) ON SubUM.UserID = subMS.UserID                                          
                  INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
                  INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
                  INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID      
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID      
         --INNER JOIN CompanyMaster SP WITH(NOLOCK) On SP.CompanyID = CM.CompanyID      
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID      
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID      
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID      
                  INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = RM.ClientID      
                  LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON Rvm.RequirementID = RM.RequirementID      
                  LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID      
                  INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID      
                  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID --LEFT JOIN  UserMaster RC WITH (NOLOCK) on RC.UserID=RUt.ResourceCoordinator      
                  LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = RUt.AccountManager      
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID      
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID      
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID      
      LEFT OUTER JOIN      
      (      
     SELECT EmploymentOATXNID,      
                        EmploymentExpectedEndDate AS EEDate,      
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank      
      FROM EmploymentEnd      
      ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                    AND enddate.destrank = 1         
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID      
                  --LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID      
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID= RM.RequirementID        
    -- LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID          
     LEFT OUTER JOIN      
             (      
                 SELECT DISTINCT S.CandidateID,      
           TCT.CreatedDate      
                 FROM TransferredCandidateTxn TCT WITH (NOLOCK)      
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.OldMultipleSelectionID = MS1.MultipleSelectionID      
                      INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID      
       GROUP BY S.CandidateID,TCT.CreatedDate      
             ) TransferredReqDtl ON TransferredReqDtl.CandidateID = CM.CandidateID

GO

