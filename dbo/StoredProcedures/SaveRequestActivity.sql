CREATE PROCEDURE [SaveRequestActivity]
	@RequestID	int,
	@CreatedBy	int,
	@Description	nvarchar(MAX),
	@Type	smallint,
	@IP	varchar(30)
AS
BEGIN
	DECLARE @ID INT

	BEGIN TRAN

	BEGIN TRY
		SET NOCOUNT ON;
		INSERT INTO [RequestActivity]
				(RequestID, CreatedBy, CreatedOn, [Description], [Type], [IP])
			VALUES
				(@RequestID, @CreatedBy, GETDATE(), @Description, @Type, @IP)
		SET @ID = @@IDENTITY			

		COMMIT TRAN
		SELECT @ID
	END TRY
    BEGIN CATCH
		ROLLBACK TRAN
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

		RAISERROR ('SaveRequestActivity: %d: %s', 16, 1, @error, @message);

	END CATCH

END

GO

