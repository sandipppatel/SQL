CREATE PROCEDURE [dbo].[GetRequestTypeTitleByRequestType] (@RequestTypeID INT) AS
BEGIN
	BEGIN TRY 
		SET NOCOUNT ON;
		SELECT 
			* 
		FROM [RequestTypeTitle]
		WHERE [RequestTypeTitle].RequestTypeID = @RequestTypeID
		AND IsActive = 1
		ORDER BY SortOrder, [RequestTypeTitle].Name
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

		RAISERROR ('GetRequestTypeTitleByRequestType: %d: %s', 16, 1, @error, @message);

	END CATCH	
END

GO

