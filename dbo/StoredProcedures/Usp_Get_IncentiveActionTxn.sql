CREATE PROCEDURE [Usp_Get_IncentiveActionTxn]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: IncentiveActionTxn for individual IncentiveActionTxnID
	--Parameters	: Exec [Usp_Get_IncentiveActionTxn] @IncentiveActionTxnID=1
	-- =============================================
	@IncentiveActionTxnID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT IncentiveActionTxnID
			,IncentiveID
			,ActionID
			,IncentiveAmount
		FROM IncentiveActionTxn WITH (NOLOCK)
		WHERE IncentiveActionTxnID = @IncentiveActionTxnID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

