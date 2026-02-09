
--/****** Object:  View [dbo].[VW_AvgTimeOfHiredOnJobtitle]    Script Date: 18-01-2023 18:23:47 ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON
--GO



CREATE VIEW [dbo].[VW_AvgTimeOfHiredOnJobtitle]
AS
SELECT S.RequirementID, JTM.JobTitleText,  RD.CreatedDate , RD.ReOpenDate, Ms.ActionTakenDate,  
	   CASE WHEN RD.ReOpenDate > Ms.ActionTakenDate 
		  THEN DATEDIFF(DAY,  RD.CreatedDate , Ms.ActionTakenDate)
		  ELSE 
	   DATEDIFF(DAY, ISNULL(RD.ReOpenDate, RD.CreatedDate), Ms.ActionTakenDate) END Days,
	   CTM.CategoryName,
	   CM.ClientName
	FROM Selection S WITH (NOLOCK)
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
			LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
			LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
			LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
			LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID
			INNER JOIN RequirementMaster RM  WITH (NOLOCK) ON RM.RequirementID =S.RequirementID
			INNER JOIN JobTitleMaster JTM  WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
			INNER JOIN CategoryMaster CTM  WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID
			INNER JOIN RequirementDates RD  WITH (NOLOCK) ON RM.RequirementID =RD.RequirementID
			INNER JOIN ClientMaster CM  WITH (NOLOCK) ON RM.ClientID = CM.ClientID 
	WHERE  Ms.ActionTaken = 7 and OAM.HiringStatusID = 2
	AND RM.ClientID <> 110

GO

