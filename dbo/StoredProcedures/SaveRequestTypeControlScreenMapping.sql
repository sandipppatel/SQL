CREATE PROCEDURE [SaveRequestTypeControlScreenMapping]
	@ID INT = 0,
	@RequestTypeID INT,
	@RequestTypeControlID INT,
	@RoleID INT=null,
	@ScreenName varchar(20),
	@RenderType char(1),
	@CreatedBy	int
AS
BEGIN

	BEGIN TRAN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		IF(@ID = 0)
		Begin
			INSERT INTO RequestTypeControlScreen
				   (
						RequestTypeID,
						RequestTypeControlID,
						RoleID,
						ScreenName,
						RenderType,
						CreatedBy,
						CreatedOn
				   )
			 VALUES
				   (
						@RequestTypeID,
						@RequestTypeControlID,
						@RoleID,
						@ScreenName,
						@RenderType,
						@CreatedBy,
						GETDATE()
				   )
			SELECT @@IDENTITY
		End
		Else
		Begin
			UPDATE RequestTypeControlScreen SET 
					RequestTypeID=@RequestTypeID,
					RequestTypeControlID=@RequestTypeControlID,
					RoleID=@RoleID,
					ScreenName=@ScreenName,
					RenderType=@RenderType,
					UpdatedBy=@CreatedBy,
					UpdatedOn=GETDATE()
			 WHERE RequestTypeControlScreen.RequestTypeControlScreenID = @ID
			 SELECT @ID
		End

		COMMIT TRAN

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

		RAISERROR ('SaveRequestTypeControlScreenMapping: %d: %s', 16, 1, @error, @message);

	END CATCH

END

GO

