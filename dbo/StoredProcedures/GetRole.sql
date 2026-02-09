CREATE PROCEDURE [GetRole]
	@CompanyID INT,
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
			FROM [EntityDatabaseSetup]
			Where [EntityDatabaseSetup].EntityID = @EntityID

		DECLARE @Query nvarchar(max)

		SET @Query = 'SELECT ' + @ValueField + ' AS Value, ' + @TextField + ' AS Text ' + 
					'FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] ' -- + 
					--'WHERE CompanyID = @CompanyID '
		IF @ID > 0
			BEGIN
				SET @Query = @Query + ' AND ' + @ValueField + ' = @ID '
			END
		
		SET @Query = @Query + 'ORDER BY ' + @TextField 

		EXEC SP_EXECUTESQL @QUERY, N'@CompanyID INT , @EntityID INT, @ID INT = 0', @CompanyID, @EntityID, @ID
		
	END TRY
    BEGIN CATCH

		DECLARE @error INT, @message VARCHAR(4000);
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE();

		INSERT INTO [ErrorLog]
			   ([FileName]
			   ,[DateTime]
			   ,[ErrorMessage]
			   ,[UserID]
			   ,[ErrorType]
			   ,[TargetSite]
			   ,[LineNumber]
			   ,[MethodName]
			   ,[ProjectType])
		 VALUES
			   (ERROR_PROCEDURE()
			   ,GETDATE()
			   ,@message
			   ,null
			   ,@error
			   ,null
			   ,ERROR_LINE()
			   ,null
			   ,'SQL')

		RAISERROR ('GetRole: %d: %s', 16, 1, @error, @message);

	END CATCH
END

GO

