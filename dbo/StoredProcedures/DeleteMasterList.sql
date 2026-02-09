CREATE PROCEDURE [DeleteMasterList]
	@ID INT = 0
AS
BEGIN

	BEGIN TRAN
	BEGIN TRY
	
		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		Delete From CM_MasterList Where MasterListID = @ID
	
		COMMIT TRAN
		
	END TRY
    BEGIN CATCH
		
		DECLARE @error INT, @message VARCHAR(4000);
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE();
		ROLLBACK TRAN

		INSERT INTO [CM_ErrorLog]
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

		
		RAISERROR ('SC_CM_DeleteMasterList: %d: %s', 16, 1, @error, @message);

	END CATCH
END

GO

