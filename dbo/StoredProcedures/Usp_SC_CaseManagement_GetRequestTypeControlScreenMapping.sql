

CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeControlScreenMapping]
	@ID INT = 0
AS
BEGIN

	BEGIN TRY

		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;
		SELECT 
				[CaseManagementRequestTypeControlScreen].*,
				(SELECT [Name] FROM [CaseManagementRequestType] WITH(NOLOCK) WHERE CaseManagementRequestType.RequestTypeID = [CaseManagementRequestTypeControlScreen].RequestTypeID) AS RequestTypeName,
				(SELECT [Label] FROM [CaseManagementRequestTypeControl] WITH(NOLOCK) WHERE [CaseManagementRequestTypeControl].RequestTypeControlID = [CaseManagementRequestTypeControlScreen].RequestTypeControlID) AS RequestTypeControlName
			FROM [CaseManagementRequestTypeControlScreen] WITH(NOLOCK)
			WHERE [CaseManagementRequestTypeControlScreen].RequestTypeControlScreenID = @ID
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO

