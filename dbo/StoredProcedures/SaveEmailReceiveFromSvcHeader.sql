
CREATE PROCEDURE [dbo].[SaveEmailReceiveFromSvcHeader]
	@MessageID	varchar(max),
	@CreatedDateTime	DateTime,
	@InternetMessageId	nvarchar(MAX),
	@HasAttachments	Bit =0,
	@UserId uniqueIdentifier
AS
BEGIN
	DECLARE @ID INT

	BEGIN TRAN

	BEGIN TRY
	IF NOT exists(select 1 from EmailReceiveFromSvcHeader where InternalExchangeMessageID = @InternetMessageId)
	BEGIN 
	Insert Into EmailReceiveFromSvcHeader
	(InternalExchangeMessageID,
	MessageID,
	AcceptingMailboxId,
	HasAttachments,
	EmailRecordCreatedOn,CreatedOn )
	Values(
	@InternetMessageId,
	@MessageID,
	@UserId,
	@HasAttachments,
	@CreatedDateTime,GetDate())


	
	END 


	COMMIT TRAN
		SELECT @ID
	END TRY
    BEGIN CATCH
		ROLLBACK TRAN
		DECLARE @error INT, @message VARCHAR(4000);
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE();

		--INSERT INTO [ErrorLog]
		--	   ([FileName]
		--	   ,[DateTime]
		--	   ,[ErrorMessage]
		--	   ,[UserID]
		--	   ,[ErrorType]
		--	   ,[TargetSite]
		--	   ,[LineNumber]
		--	   ,[MethodName]
		--	   ,[ProjectType])
		-- VALUES
		--	   (ERROR_PROCEDURE()
		--	   ,GETDATE()
		--	   ,@message
		--	   ,null
		--	   ,@error
		--	   ,null
		--	   ,ERROR_LINE()
		--	   ,null
		--	   ,'SQL')

		RAISERROR ('SaveEmailReceiveFromSvcHeader: %d: %s', 16, 1, @error, @message);

	END CATCH

END

GO

