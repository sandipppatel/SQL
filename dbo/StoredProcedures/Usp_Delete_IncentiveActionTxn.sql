CREATE PROCEDURE [Usp_Delete_IncentiveActionTxn]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: Delete IncentiveActionTxn for individual 
	--Parameters	: Exec [Usp_Delete_IncentiveActionTxn] 0
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@IncentiveActionTxnID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IncentiveActionTxn WITH (NOLOCK)
				WHERE IncentiveActionTxnID = @IncentiveActionTxnID
				)
		BEGIN
			DELETE
			FROM IncentiveActionTxn
			WHERE IncentiveActionTxnID = @IncentiveActionTxnID

			SET @ID = @IncentiveActionTxnID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

