

CREATE PROCEDURE [Usp_SC_CaseManagement_GetCandidateDetail]
	@EntityID INT,
	@DataID INT
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @DatabaseName	nvarchar(50)
		DECLARE @TableName	nvarchar(50)	
		DECLARE @Label	nvarchar(50)	
		DECLARE @ValueField	nvarchar(50)	
		DECLARE @TextField	nvarchar(100)	

		SELECT 
				@DatabaseName = DatabaseName,
				@TableName = TableName,
				@Label = Label,
				@ValueField = ValueField,
				@TextField = TextField
			FROM [CaseManagementEntityDatabaseSetup]
			Where [CaseManagementEntityDatabaseSetup].EntityID = @EntityID

		DECLARE @Query nvarchar(max)

		SET @Query = 'SELECT ' + @ValueField + ' AS ID, ' + @TextField + ' AS Name, ''' + @Label + ''' AS Label  
					FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] WHERE ' + @ValueField + '= @DataID'
		 
		EXEC SP_EXECUTESQL @QUERY, N'@DataID INT', @DataID

	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

