CREATE PROCEDURE [GetRequestTypeTitle]
	@ID INT = 0
AS
BEGIN

	BEGIN TRY

		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;
		SELECT 
				RequestType.Name AS RequestTypeName,
				RequestTypeTitle.*
			FROM RequestType
			INNER JOIN RequestTypeTitle ON RequestType.RequestTypeID = RequestTypeTitle.RequestTypeID
			WHERE RequestTypeTitle.RequestTypeTitleID = @ID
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

		RAISERROR ('GetRequestTypeTitle: %d: %s', 16, 1, @error, @message);

	END CATCH
END

GO

