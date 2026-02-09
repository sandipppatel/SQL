

CREATE PROCEDURE [Beta_usp_Get_IncentiveActionTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: IncentiveActionTxn for individual IncentiveActionTxnID
	--Parameters	: Exec [Usp_Get_IncentiveActionTxn] @IncentiveActionTxnID=1
	-- =============================================
	@CompanyID tinyint=1
	,@IncentiveActionTxnID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT IncentiveActionTxnID
			,IncentiveID
			,ActionID
			,IncentiveAmount
		FROM IncentiveActionTxn WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 IncentiveActionTxnID = @IncentiveActionTxnID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

