CREATE PROCEDURE [dbo].[NotUsed_SaveCaseAccepted]
	@RequestID INT = 0,
	@AcceptedBy	int
AS
BEGIN
	BEGIN TRAN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @companyId int
		DECLARE @statusId int
		SELECT @companyId = CompanyID	
			FROM [Request] 
			INNER JOIN [RequestType] ON [RequestType].RequestTypeID = [Request].RequestTypeID
			WHERE [Request].RequestID = @RequestID
		SELECT @statusId = MasterList.MasterListID
			FROM MasterList
			WHERE CompanyID = @companyId AND [Name] = 'Status' AND [Value] = 'Accept'

		UPDATE [Request] SET 
			AcceptedBy = @AcceptedBy, 
			StatusID = @statusId,
			AcceptedOn = GETDATE()
			WHERE [RequestID] = @RequestID

		--INSERT INTO [RequestNote] (RequestID, Note, CreatedByID)
		--	VALUES (@RequestID, 'Accepted by "FIND username and put it here"', @AccepteddBy)

		INSERT INTO [RequestStatusHistory] (RequestID, StatusID, CreatedBy, CreatedOn) 
			VALUES (@RequestID, @statusId, @AcceptedBy, GETDATE())

		COMMIT TRAN

		SELECT @statusId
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

		RAISERROR ('NotUsed_SaveCaseAccepted: %d: %s', 16, 1, @error, @message);

	END CATCH

END

GO

