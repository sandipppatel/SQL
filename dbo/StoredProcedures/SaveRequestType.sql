CREATE PROCEDURE [SaveRequestType]
	@CompanyID INT,
	@ID INT = 0,
	@Name varchar(100),
	@EntityID int,
	@IsActive bit,
	@CreatedBy int,
	@AccessByRoles varchar(100),
	@AssignedTo varchar(100)
AS
BEGIN

	BEGIN TRAN
	BEGIN TRY

		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		IF(@ID = 0)
		Begin

			INSERT INTO [RequestType]
				   ([EntityID]
				   ,[Name]
				   ,[IsActive]
				   ,[CreatedBy]
				   ,[CreatedOn]
				   ,[AccessByRoles]
				   ,[AssignedTo]
				   ,[CompanyID])
			 VALUES
				   (@EntityID
				   ,@Name
				   ,@IsActive
				   ,@CreatedBy
				   ,GETDATE()
				   ,@AccessByRoles
				   ,@AssignedTo
				   ,@CompanyID )
			SELECT @@IDENTITY
		End
		Else
		Begin
			UPDATE [RequestType]
			   SET [EntityID] = @EntityID
				  ,[Name] = @Name
				  ,[AccessByRoles] = @AccessByRoles
				  ,[IsActive] = @IsActive
				  ,[UpdatedBy] = @CreatedBy
				  ,[UpdatedOn] = GETDATE()
				  ,[AssignedTo] = @AssignedTo
			 WHERE RequestTypeID = @ID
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

		RAISERROR ('SaveRequestType: %d: %s', 16, 1, @error, @message);

	END CATCH

END

GO

