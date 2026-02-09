

CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeControlScreenMappingListByScreen]
(@ScreenName varchar (20))
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT 
				*
			FROM [CaseManagementRequestTypeControlScreen] WITH(NOLOCK)
			WHERE ScreenName = @ScreenName
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO

