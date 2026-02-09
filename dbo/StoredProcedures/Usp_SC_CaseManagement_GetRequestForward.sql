

CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestForward]
	@RequestID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT 
			* 
		FROM [CaseManagementRequestForward]
		WHERE [CaseManagementRequestForward].RequestID = @RequestID
		ORDER BY CreatedOn DESC
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO

