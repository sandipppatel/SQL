CREATE VIEW [dbo].[VW_SC_AdminHeader_ConcludedCandidates]      
/*      
Author  : Sandip Patel      
Created On : 29 Apr 2024      
Description : Concluded details...............      
*/   
/*----------------------------------------------------------------------------------------------------        
Update History :-        
----------------------------------------------------------------------------------------------------        
SrNo.      UpdatedDate              UpdatedBy                  Description             
1.        06-June-2025            Brijesh                    Pfizer dashboard issue resolved  
  
----------------------------------------------------------------------------------------------------        
*/   
AS      
SELECT        SS.CompanyID, MS.MultipleSelectionID, RM.ClientID, RM.DepartmentID, RM.CostCenterNumber, RM.RequirementID, ReqLocation.CityID, ReqLocation.StateID, RST.StatusID, E.EmploymentStartDate, oam.OfferAcceptedStartDate,       
                         EPSD.SelectedForConversionDate, enddate.EEDate, E.ModifiedDate, oam.OfferAcceptedEndDate, epsd.EmploymentProjectStatusMasterID, HSM.HiringStatusID, CLI.IsVisible, CLI.ClientName, CCT.ClientContactName,       
                         cct.ContactNumber, RM.RequirementCode, FirstName, LastName, CM.Email, CM.Home, CM.Mobile, JTM.JobTitleText, cm.candidateid, CM.Fax, CM.WORK, CM.WorkExt, TransferredTo.CreatedDate, AM.DisplayUserName,       
                         ATM.ActionName, HSM.HiringStatusText, ProjectStatusComment, ems.EmploymentProjectStatusText, CTM.CityName, STM.StateShortName, EPSD.AnticipatedDate, RM.ClientJobCode      
FROM            EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK) INNER JOIN      
                         OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID INNER JOIN      
                         MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID /*AND MS.ActionTaken = 7*/ INNER JOIN      
                         Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID INNER JOIN      
                         SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID INNER JOIN      
                         ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID INNER JOIN      
                         CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID INNER JOIN      
                         RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID INNER JOIN      
                         RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID INNER JOIN      
                         JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID INNER JOIN      
                         OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID INNER JOIN      
                         HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID INNER JOIN      
                         ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID LEFT JOIN      
                         RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID LEFT JOIN      
                         ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID LEFT JOIN      
                         RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID LEFT OUTER JOIN      
                         UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager INNER JOIN      
                         Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID LEFT OUTER JOIN      
                             (SELECT        EmploymentOATXNID, EmploymentExpectedEndDate AS EEDate, ROW_NUMBER() OVER (PARTITION BY EmploymentOATXNID      
                               ORDER BY ModifiedDate DESC) destrank      
FROM            EmploymentEnd WITH (NOLOCK)) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID AND enddate.destrank = 1 INNER JOIN      
EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID LEFT OUTER JOIN      
EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID LEFT JOIN      
vw_RequirementLocation ReqLoc WITH (NOLOCK) ON ReqLoc.RequirementID = RM.RequirementID LEFT JOIN      
AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = ReqLoc.AddressID LEFT JOIN      
ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID LEFT JOIN      
CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID LEFT JOIN      
StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID LEFT OUTER JOIN      
    (SELECT        RM1.RequirementID, RM1.RequirementCode, S.CandidateID, TCT.CreatedDate      
      FROM            TransferredCandidateTxn TCT WITH (NOLOCK) INNER JOIN      
                                MultipleSelection MS1 WITH (NOLOCK) ON TCT.NewMultipleSelectionID = MS1.MultipleSelectionID INNER JOIN      
                                Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID INNER JOIN      
                                RequirementMaster RM1 WITH (NOLOCK) ON S.RequirementID = RM1.RequirementID) TransferredTo ON TransferredTo.CandidateID = SS.CandidateID LEFT JOIN      
vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
/* LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID*/ WHERE       
 --EPSD.EmploymentProjectStatusMasterID IN(3,6,8) and      
 EPSD.EmploymentProjectStatusMasterID NOT IN(1, 9, 11, 14, 15, 16, 17) and -- added this condition to fix Dashbaord overall concluded counts as per tracey's email      
 /*EPSD.EmploymentProjectStatusMasterID NOT IN (1, 11, 12, 13) AND*/      
  RST.StatusID <> 10

GO

