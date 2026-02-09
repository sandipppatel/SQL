CREATE PROCEDURE [Usp_SC_CaseManagement_GetRole]
	@ClientID INT,
	@EntityID INT,
	@ID INT = 0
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

		SET @Query = 'SELECT ' + CAST(@ValueField AS NVARCHAR(50)) + ' AS value, ' + @TextField + ' AS text ' + 
					'FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] ' -- + 
					--'WHERE ClientID = @ClientID '
		IF @ID > 0
			BEGIN
				SET @Query = @Query + ' AND ' + @ValueField + ' = @ID '
			END
		
		SET @Query = @Query + 'ORDER BY ' + @TextField 

		EXEC SP_EXECUTESQL @QUERY, N'@ClientID INT , @EntityID INT, @ID INT = 0', @ClientID, @EntityID, @ID
		
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO

