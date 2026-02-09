CREATE PROCEDURE [Usp_SC_CaseManagement_GetDropdownKeys]
(@ClientID INT)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT DISTINCT 
			[NAME] AS text,
			[NAME] AS [value] 
		FROM CaseManagementMasterList WITH(NOLOCK) 
		WHERE ClientID = @ClientID
			AND [Name] NOT IN ('Company','Entity')  ORDER BY [NAME]
	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

