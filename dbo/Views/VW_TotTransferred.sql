CREATE VIEW [dbo].[VW_TotTransferred]
 /*
				Created By : Kunal Adhikari
				Created Date: 02 Nov 2022
				Description : Generic view for report uses
			
*/
 AS
 SELECT EPSD.EmploymentProjectStatusMasterID,RST.StatusID,RM.ClientID,RM.DepartmentID,RM.CostCenterNumber,ReqLocation.CityID,SS.CompanyID,RM.RequirementID
 FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID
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
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID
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
                   LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
                  --LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID
                  LEFT OUTER JOIN
             (
                 SELECT RM1.RequirementID,
                        RM1.RequirementCode,
                        S.CandidateID,
                        TCT.CreatedDate
                 FROM TransferredCandidateTxn TCT WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.OldMultipleSelectionID = MS1.MultipleSelectionID
                      INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID
                      INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON S.RequirementID = RM1.RequirementID
             ) TransferredReqDtl ON TransferredReqDtl.RequirementID = SS.RequirementID
                                    AND TransferredReqDtl.CandidateID = CM.CandidateID
             WHERE EPSD.EmploymentProjectStatusMasterID IN(13)
                  AND RST.StatusID <> 7
				  AND RM.ClientID <> 110

GO

