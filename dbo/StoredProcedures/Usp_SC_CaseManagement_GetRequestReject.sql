

CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestReject]
	@RequestID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT 
			* 
		FROM CaseManagementRequestReject WITH(NOLOCK)
		WHERE RequestID = @RequestID
		ORDER BY CreatedOn DESC
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO

