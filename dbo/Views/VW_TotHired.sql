CREATE VIEW [dbo].[VW_TotHired]
--/*===============================================
----	Author	   : Sunil Jadhav
----	Created On : 02-Aug-2022
----	Decription : It is generic view for getting the Tot Hired records from sourcepros 
----	Parameters : SELECT Top 10 * from [dbo].[VW_TotHired]
-- */===============================================
AS

            SELECT S.SelectionID ,
			       RM.RequirementID,
				   RM.ClientID ,
				   ReqLocation.StateID,
				   EPSD.EmploymentProjectStatusMasterID,
				   RM.CostCenterNumber,
				   CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) as ActionTakenDate,
				   RST.StatusID,RM.CompanyID,ReqLocation.StateName,RM.DepartmentID,ReqLocation.City, ReqLocation.CityID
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
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
      --            INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
				  --INNER JOIN @TblRequirement T ON T.RequirementID=RM.RequirementID
             WHERE SS.ActionID = 7
                AND Ms.actionTaken = 7
                AND OAM.HiringStatusID = 2
                AND RST.StatusID <> 10  
				AND	EPSD.EmploymentProjectStatusMasterID IS NOT NULL 
				AND (EPSD.EmploymentProjectStatusMasterID NOT IN(13))

GO

