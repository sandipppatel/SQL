


CREATE PROCEDURE [Usp_SC_CaseManagement_GetOwnersList] (@ClientID INT)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT DISTINCT
		 	OwnerShipID AS Value, 
			[OwnerShipName] As [Text]
		FROM [CaseManagementRequest] WITH(NOLOCK)
		INNER JOIN [CaseManagementRequestType] WITH(NOLOCK) ON [CaseManagementRequest].RequestTypeID = [CaseManagementRequestType].RequestTypeID
		WHERE [CaseManagementRequestType].ClientID = @ClientID
		AND [OwnerShipName] IS NOT NULL AND [OwnerShipName] <> ''
		ORDER BY [OwnerShipName]
	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

