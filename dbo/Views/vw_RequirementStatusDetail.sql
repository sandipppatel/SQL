



CREATE VIEW [dbo].[vw_RequirementStatusDetail]
AS
Select DISTINCT SM.StatusID, SM.StatusName, RM.RequirementID, ISNULL(ReOpenDate, RD.CreatedDate) CreatedDate From RequirementMaster RM WITH(NOLOCK)
		  INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID = RST.RequirementID
		  INNER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID = RST.StatusID
		  INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
		  WHERE SM.StatusID <> 11 
		  ---Order by ISNULL(ReOpenDate, RD.CreatedDate) desc

GO

