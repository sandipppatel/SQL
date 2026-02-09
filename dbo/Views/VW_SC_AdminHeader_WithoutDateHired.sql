CREATE VIEW [dbo].[VW_SC_AdminHeader_WithoutDateHired]      
AS      
SELECT MS.MultipleSelectionID,S.CompanyID,RM.ClientID,RM.DepartmentID,RM.CostCenterNumber,RM.RequirementID
,ReqLocation.CityID  ,ReqLocation.StateID      
FROM dbo.Selection AS S WITH (NOLOCK)      
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID      
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID      
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID      
                                                                       AND RST.StatusID = 1  AND RST.StatusID <> 7      
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID      
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
                  --INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID      
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID      
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                  --LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
                 -- LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID      
             WHERE SS.ActionID = 7      
                   AND Ms.actionTaken = 7      
                   AND OAM.HiringStatusID = 2

GO

