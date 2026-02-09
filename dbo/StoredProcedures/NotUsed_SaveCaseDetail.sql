
CREATE PROCEDURE [NotUsed_SaveCaseDetail]
/*
Author		: Sandip Patel	
Created ON.	:	
Description :	
*/

	@RequestID	int,
	@Key	int,
	@Value nvarchar(max),
	@CreatedBy	int,
	@File varbinary(max)= null
AS
BEGIN
	BEGIN TRAN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT
		IF NOT EXISTS(SELECT * FROM [RequestDetail] WITH(NOLOCK) WHERE [RequestDetail].RequestID = @RequestID AND [RequestDetail].[Key] = @Key)
		Begin
			INSERT INTO [RequestDetail] (RequestID, [Key], [Value], CreatedBy, CreatedOn)
			 VALUES (@RequestID, @Key, @Value, @CreatedBy, GETDATE())

			 

			SET @ID = @@IDENTITY	
			IF @RequestID>0 AND EXISTS(select 1 from RequestTypeControl WITH(NOLOCK) where RequestTypeControlID=@Key AND Label='Message')
				BEGIN
					INSERT INTO RequestNote(RequestID,Note,CreatedByID,CreatedOn)
					VALUES(@RequestID,@Value,@CreatedBy,GETDATE())					
				END
		End
		Else
		Begin
			UPDATE [RequestDetail] SET 
				[Value] = @Value, 
				UpdatedBy = @CreatedBy, 
				UpdatedOn = GETDATE()
			 WHERE RequestID = @RequestID 
				AND [Key] = @Key
			 SELECT @ID = RequestDetailID FROM [RequestDetail] WITH(NOLOCK) WHERE [RequestDetail].RequestID = @RequestID AND [RequestDetail].[Key] = @Key
		End

		--INSERT FILE
		IF (@File IS NOT NULL)
		BEGIN
			INSERT INTO [RequestDetailFile] (RequestDetailID, [File], [FileName], UploadedBy, UploadDate) VALUES (@ID, @File, @Value, @CreatedBy, GETDATE())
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

		RAISERROR ('NotUsed_SaveCaseDetail: %d: %s', 16, 1, @error, @message);

	END CATCH

END

GO

