


CREATE VIEW [dbo].[vw_SC_ClientJobCount]
AS
	
SELECT RM.ClientID
	,OpenJob=SUM(CASE WHEN RST.StatusID=1 Then 1 ELSE 0 END)
	,ClosedJob=SUM(CASE WHEN RST.StatusID=3 Then 1 ELSE 0 END)
	,TotalJob=COUNT(RM.RequirementID)
	,SAClientID=MIN(CAT.MappingClientID)
FROM RequirementMaster RM WITH(NOLOCK)
INNER JOIN RequirementStatusTxn RST WITH(NOLOCK)
	ON RM.RequirementID=RST.RequirementID
INNER JOIN ClientAtsTxn CAT WITH(NOLOCK) 
	ON CAT.ClientID=RM.ClientID
GROUP BY RM.ClientID

GO

