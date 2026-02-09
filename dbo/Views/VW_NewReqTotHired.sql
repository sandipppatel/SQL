


CREATE VIEW [dbo].[VW_NewReqTotHired]
--/*===============================================
----	Author	   : Sunil Jadhav
----	Created On : 01-Aug-2022
----	Decription : It is generic view for getting the New Req To Hired records from sourcepros 
----	Parameters : SELECT Top 10 * from [dbo].[VW_NewReqTotHired]
-- */===============================================
AS 
 
 SELECT RM.RequirementID ,
        RM.DepartmentID ,
		RM.ClientID,
		ReqLocation.StateID,
		RM.CostCenterNumber,
		RD.CreatedDate ,
		Ms.actionTaken,
		SS.ActionID ,
		OAM.HiringStatusID,
		ReqLocation.CityID,
		MS.MultipleSelectionID,
		RM.CompanyID,
		ReqLocation.City,
		ReqLocation.StateName
	FROM dbo.Selection AS S WITH (NOLOCK)
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID                                                                       
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
      --            INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
				  --INNER JOIN @TblRequirement T ON T.RequirementID=RM.RequirementID
    WHERE RST.StatusID = 1 
				AND SS.ActionID = 7
                AND Ms.actionTaken = 7
                AND OAM.HiringStatusID = 2

GO

