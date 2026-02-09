

CREATE PROCEDURE [Beta_usp_Delete_IncentiveActionTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete IncentiveActionTxn for individual 
	--Parameters	: Exec [Usp_Delete_IncentiveActionTxn] 0
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@IncentiveActionTxnID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IncentiveActionTxn WITH (NOLOCK)
				WHERE IncentiveActionTxnID = @IncentiveActionTxnID  AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM IncentiveActionTxn
			WHERE IncentiveActionTxnID = @IncentiveActionTxnID  AND CompanyID=@CompanyID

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

