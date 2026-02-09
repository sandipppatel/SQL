


CREATE PROCEDURE [Usp_SC_CaseManagement_GetCaseDetailFile]
	@RequestDetailFileID INT
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT 
				* 
			FROM [CaseManagementRequestDetailFile]
			Where [CaseManagementRequestDetailFile].RequestDetailFileID  =  @RequestDetailFileID 
	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

