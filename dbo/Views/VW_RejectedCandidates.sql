CREATE VIEW [dbo].[VW_RejectedCandidates]
/*
				Created By : Kunal Adhikari
				Created Date: 02 Nov 2022
				Description : Generic view for report uses
			
*/
AS
select RM.ClientID,RM.RequirementID,RST.StatusID,RM.DepartmentID,RM.CostCenterNumber,ReqLocation.CityID,rm.CompanyID
FROM dbo.Selection AS S WITH (NOLOCK)
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
                  --LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID
             WHERE SS.ActionID = 7
                   AND Ms.actionTaken = 7
                   AND OAM.HiringStatusID = 3
				   AND RM.ClientID<>110

GO

