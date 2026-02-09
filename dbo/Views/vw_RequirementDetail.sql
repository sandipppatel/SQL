CREATE VIEW [dbo].[vw_RequirementDetail]
AS

SELECT AccountManager = UAM.DisplayUserName, RequirementManager = USDM.DisplayUserName, ClientName,   RM.RequirementID, PositionsOpened,
  Slots, StatusName, ISNULL(RD.ReOpenDate,RM.CreatedDate) as CreatedDate, CTM.CategoryName
FROM dbo.RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                                                                       AND RST.StatusID <> 7
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
				  INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
				  INNER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
				  INNER JOIN CategoryMaster CTM WITH (NOLOCK) ON  CTM.CategoryID = RM.CategoryID
				  LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
				  LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
                  LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
				  LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.RequirementManager

GO

