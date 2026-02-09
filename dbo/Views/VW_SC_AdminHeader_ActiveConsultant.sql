
--/****** Object:  View [dbo].[VW_ActiveConsultant]    Script Date: 07-11-2022 10:42:21 ******/    
--SET ANSI_NULLS ON    
--GO    
    
--SET QUOTED_IDENTIFIER ON    
--GO    
CREATE VIEW [dbo].[VW_SC_AdminHeader_ActiveConsultant]    
/*    
  Created By: ravisha joshi  
  Created Date: 29 Apr 2024    
  Description: Get Current Active Head Count in SourceAbled system    
*/    
AS    
    
    
SELECT RM.ClientID, S.RequirementID, S.CandidateId, s.SelectionID, Ms.MultipleSelectionID,    
    CAST(isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) as DATE) as ActionTakenDate,    
    (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) as EmploymentEndDate,    
    EPSD.SelectedForConversionDate ,    
    7 ActionTaken, OAM.HiringStatusID,    
  Assesment.UserID as AssesmentByUserID, MS.UserID as ActionTakenByUserID, SubUM.UserId as SubmissionByUserID,  ReqLocation.CityID ,    
  E.EmploymentStartDate as EmploymentStartDate, EEDate, EPSD.EmploymentProjectStatusMasterID, S.CompanyID,    
   RST.StatusID,ReqLocation.AddressID,ReqLocation.stateID,SS.ActionID,DepartmentID,CostCenterNumber    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID                     
      LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3    
      LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1    
      LEFT JOIN UserMaster SubUM WITH (NOLOCK) ON SubUM.UserID = subMS.UserID       
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
      INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID    
      LEFT JOIN CompanyMaster SP WITH(NOLOCK) On SP.CompanyID = CM.CompanyID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
      LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  LEFT JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = RM.ClientID    
      INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID    
                  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID      
                  LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = RUt.AccountManager    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID                      
                  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID                      
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID    
      LEFT OUTER JOIN    
       (    
        SELECT EmploymentOATXNID,    
         EmploymentExpectedEndDate AS EEDate,    
         ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
        FROM EmploymentEnd    
       ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                          AND enddate.destrank = 1    
      LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
    
             WHERE  EPSD.EmploymentProjectStatusMasterID IN (1,9,16,11) 
			 AND OAM.HiringStatusID = 2 AND SS.ActionID = 7    
              AND Ms.ActionTaken = 7    
				AND RST.StatusID <> 7    
				AND RM.ClientID <> 110

GO

