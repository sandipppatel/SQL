

CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeTitleList]
(@ClientID INT, @requestTypeID int = null)
AS
BEGIN

	BEGIN TRY

		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;
		SELECT 
				[CaseManagementRequestType].Name AS RequestTypeName,
				[CaseManagementRequestTypeTitle].*
			FROM [CaseManagementRequestType]
			INNER JOIN [CaseManagementRequestTypeTitle] ON [CaseManagementRequestType].RequestTypeID = [CaseManagementRequestTypeTitle].RequestTypeID
			WHERE [CaseManagementRequestType].ClientID = @ClientID AND (@requestTypeID IS NULL OR @requestTypeID = 0 OR [CaseManagementRequestType].RequestTypeID = @requestTypeID)
			
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO

