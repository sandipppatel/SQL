


CREATE PROCEDURE [Usp_SC_CaseManagement_GetRoleList] (@ClientID INT , @EntityID INT)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @DatabaseName	nvarchar(50)
		DECLARE @TableName	nvarchar(50)	
		DECLARE @ValueField	nvarchar(50)	
		DECLARE @TextField	nvarchar(100)	

		SELECT 
				@DatabaseName = CaseTypeRole_DatabaseName,
				@TableName = CaseTypeRole_TableName,
				@ValueField = CaseTypeRole_ValueField,
				@TextField = CaseTypeRole_TextField
			FROM [CaseManagementEntityDatabaseSetup]
			Where [CaseManagementEntityDatabaseSetup].EntityID = @EntityID

		DECLARE @Query nvarchar(max)

		SET @Query = 'SELECT ' + @ValueField + ' AS Value, ' + @TextField + ' AS Text ' + 
					'FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] ' + 
					--'WHERE ClientID = @ClientID ' +
					'ORDER BY ' + @TextField 

		EXEC SP_EXECUTESQL @QUERY, N'@ClientID INT , @EntityID INT', @ClientID, @EntityID

	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling

	END CATCH
END

GO

