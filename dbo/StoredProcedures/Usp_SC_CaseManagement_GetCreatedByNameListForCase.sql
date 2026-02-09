


CREATE PROCEDURE [Usp_SC_CaseManagement_GetCreatedByNameListForCase] (@ClientID INT)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT DISTINCT
		 	[CaseManagementRequest].CreatedBy AS Value, 
			CreatedByName As [Text]
		FROM [CaseManagementRequest] WITH(NOLOCK)
		INNER JOIN [CaseManagementRequestType] WITH(NOLOCK) ON [CaseManagementRequest].RequestTypeID = [CaseManagementRequestType].RequestTypeID
		WHERE [CaseManagementRequestType].ClientID = @ClientID
		AND CreatedByName IS NOT NULL AND CreatedByName <> ''
		ORDER BY CreatedByName 
	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

