CREATE VIEW [dbo].[VW_SC_AdminHeader_DirectHired]    
 /*      
    Created By : Kunal Adhikari      
    Created Date: 26 Apr 2024      
    Description : Generic view for report uses      
         
*/      
      
 AS      
 SELECT S.CompanyID,RM.ClientID,RM.RequirementID,RST.StatusID, RM.DepartmentID,RM.CostCenterNumber,ReqLocation.CityID,ReqLocation.StateID,OAM.ContractTypeID,s.CandidateID,      
  OfferAcceptedStartDate,e.EmploymentStartDate,EPSD.EmploymentOATXNID,JTM.JobTitleText,e.ModifiedDate,e.ModifiedBy,RM.CreatedDate,S.SelectionID      
             ,MS.ActionTakenDate,OAT.OfferAcceptedID,OAM.OfferAcceptedID as 'oamOfferAcceptedID',RM.JobTitleID,RM.RequirementCode,RM.ClientJobCode,ReqLocation.City,SS.ActionID,      
                    EPSD.EmploymentProjectStatusMasterID,actionTaken,HiringStatusID,MS.MultipleSelectionID       
       
    FROM dbo.Selection AS S WITH (NOLOCK)      
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID      
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID      
      INNER JOIN JobTitleMaster AS JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID      
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID      
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID      
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID      
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID

GO

