CREATE PROCEDURE [SaveRequestTypeTitle]
	@ID INT = 0,
	@RequestTypeID INT,
	@Name varchar(100),
	@SortOrder int=0,
	@IsActive bit,
	@CreatedBy int,
	@AccessByRoles varchar(max) = NULL
AS
BEGIN

	BEGIN TRAN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		IF(@ID = 0)
		Begin
			INSERT INTO [RequestTypeTitle]
				   (
						RequestTypeID, 
						Name, 
						CreatedBy, 
						CreatedOn, 
						IsActive, 
						AccessByRoles, 
						SortOrder
				   )
			 VALUES
				   (
					@RequestTypeID, @Name, @CreatedBy, GETDATE(), @IsActive, @AccessByRoles, @SortOrder
				   )
			SELECT @@IDENTITY
		End
		Else
		Begin
			UPDATE [RequestTypeTitle] SET 
					RequestTypeID = @RequestTypeID, 
					Name = @Name, 
					[UpdatedOn] = @CreatedBy, 
					CreatedOn = GETDATE(), 
					IsActive = @IsActive, 
					AccessByRoles = @AccessByRoles, 
					SortOrder = @SortOrder
			 WHERE RequestTypeTitleID = @ID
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

		RAISERROR ('SaveRequestTypeTitle: %d: %s', 16, 1, @error, @message);

	END CATCH

END

GO

