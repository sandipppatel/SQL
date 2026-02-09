
CREATE VIEW [dbo].[Vw_ClientCostPerHired]
AS
Select CM.ClientName, M.ID
,M.Year
,M.MONTH
,M.ClientID
,M.HiredCnt
,M.TotalMonthlyCost
,M.TotalMonthlyResources
,M.ClientResources
,M.ClientResourcesSalary_USD
,M.PerResourceCost
,M.ClientCost
,M.ClientCostPerHired
,M.DT
 from MonthlyCostPerHired M WITH(NOLOCK)
    INNER JOIN ClientMaster CM WITH(NOLOCK) ON M.clientId = CM.ClientID

GO

