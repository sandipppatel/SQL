

CREATE PROCEDURE [Usp_SC_CaseManagement_GetEntityDatabaseSetup] (@EntityID INT)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT 
		 	*
		FROM [CaseManagementEntityDatabaseSetup]
		WHERE EntityID = @EntityID
	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

