

CREATE PROCEDURE [Usp_SC_CaseManagement_DeleteRequestTypeControlScreenMapping]
	@ID INT = 0
AS
BEGIN

	BEGIN TRAN
	BEGIN TRY
	
		SET NOCOUNT ON;

		Delete From [CaseManagementRequestTypeControlScreen] Where [CaseManagementRequestTypeControlScreen].RequestTypeControlScreenID= @ID
	
		COMMIT TRAN
		
	END TRY
    BEGIN CATCH
		
		ROLLBACK TRAN

		EXEC uspErrorHandling

	END CATCH
END

GO

