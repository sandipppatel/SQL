
CREATE PROCEDURE [usp_GetAll_FinanceClient]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 24-May-2019
	-- Description	: FFinanceClient 
	--Parameters	: Exec [usp_GetAll_FinanceClient] 
	-- =============================================
	@PageNo   INT = 1,
	@PageSize INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;				
		
	SELECT FCM.FinanceClientID
			,FCM.ClientName
			,FCM.Weekend
			,FCM.ShortName
			,FCM.IsActive
			,CPM.ClientPortalName
			,ITM.InvoiceTypeText
			,FCM.OTMultiplier
			,FCM.PayrateOTMultiplier
			,COUNT(0) OVER() TotalCount
	FROM FinanceClientMaster FCM WITH(NOLOCK)
	Inner Join ClientPortalMaster CPM WITH(NOLOCK) ON CPM.ClientPortalID = FCM.ClientPortalID
	INNER JOIN InvoiceTypeMater ITM WITH(NOLOCK) ON ITM.InvoiceTypeID = FCM.InvoiceTypeID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

