CREATE PROCEDURE [Beta_usp_Delete_CarrerBuilderAccount]
	-- =============================================
	-- Author		: Srishti Gaur
	-- Create date	: 29-02-2024
	-- Description	: delete for carrer builder
	--Parameters	: Exec [Beta_usp_Delete_CarrerBuilderAccount] @ID=1
	-- =============================================
	@ID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			DELETE	from CareerBuilderAccountMaster 
			WHERE CareerBuilderAccountID = @ID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

