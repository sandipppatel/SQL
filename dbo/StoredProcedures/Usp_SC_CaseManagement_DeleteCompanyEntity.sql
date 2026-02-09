

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [Usp_SC_CaseManagement_DeleteCompanyEntity]
	@ID INT = 0
AS
BEGIN

	BEGIN TRAN
	BEGIN TRY

		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		Delete From CaseManagementClientEntity Where ClientID = @ID
		
		COMMIT TRAN
		
	END TRY
    BEGIN CATCH
		ROLLBACK TRAN

		EXEC uspErrorHandling

	END CATCH

END

GO

