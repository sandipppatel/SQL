CREATE PROCEDURE [dbo].[NotUsed_SaveCase]
	@ID INT = 0,
	@RequestTypeID	int,
	@EntityID	int,
	@PriorityID	int,
	@StatusID	int,
	@CreatedBy	int,
	@OwnerShipID INT,
	@CC NVARCHAR(100),
	@DueDate DATETIME,
	@CandidateID INT,
	@Note nvarchar(max),
	@AssignedTo varchar(max),
	@CandidateName nvarchar(250),
	@OwnerShipName nvarchar(250),
	@CreatedByName nvarchar(250),
	@AssignedToName nvarchar(max)
AS
BEGIN
	BEGIN TRAN
	BEGIN TRY
		SET NOCOUNT ON;
		IF(@ID = 0)
		Begin
			INSERT INTO [Request]
				   (RequestTypeID, EntityID, PriorityID, StatusID, CreatedBy, CreatedOn, OwnerShipID, CC, DueDate, CandidateID, AssignedTo, CandidateName, CreatedByName, OwnerShipName, AssignedToName)
			 VALUES
				   (@RequestTypeID, @EntityID, @PriorityID, @StatusID, @CreatedBy, GETDATE(), @OwnerShipID, @CC, @DueDate, @CandidateID, @AssignedTo, @CandidateName, @CreatedByName, @OwnerShipName, @AssignedToName)
			SET @ID = @@IDENTITY		
			
			INSERT INTO [RequestStatusHistory] (RequestID, StatusID, CreatedBy, CreatedOn) 
						VALUES (@ID, @StatusID, @CreatedBy, GETDATE())
		End
		Else
		Begin
			DECLARE @ExistingStatusID INT
			SELECT @ExistingStatusID = StatusID FROM [Request] WHERE [RequestID] = @ID

			UPDATE [Request] SET 
				RequestTypeID = @RequestTypeID, 
				EntityID = @EntityID, 
				PriorityID = @PriorityID, 
				StatusID = @StatusID, 
				UpdatedBy = @CreatedBy, 
				UpdatedOn = GETDATE(),
				OwnerShipID = @OwnerShipID, 
				CC = @CC , 
				DueDate = @DueDate , 
				CandidateID = @CandidateID ,
				CandidateName = @CandidateName,
				AssignedTo =@AssignedTo ,
				UpdateByName = @CreatedByName, 
				OwnerShipName = @OwnerShipName, 
				AssignedToName = @AssignedToName
			 WHERE [RequestID] = @ID

			 IF (@ExistingStatusID <> @StatusID)
			 BEGIN
				INSERT INTO [RequestStatusHistory] (RequestID, StatusID, CreatedBy, CreatedOn) 
						VALUES (@ID, @StatusID, @CreatedBy, GETDATE())
			 END
		End

		IF (@Note IS NOT NULL AND LEN(@Note) >0)
		BEGIN
			INSERT INTO [RequestNote] (RequestID, Note, CreatedByID)
				VALUES (@ID, @Note, @CreatedBy)
		END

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

		RAISERROR ('NotUsed_SaveCase: %d: %s', 16, 1, @error, @message);

	END CATCH

END

GO

