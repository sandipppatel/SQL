



CREATE PROCEDURE [Usp_IU_FeedbackFileTxn]
	-- =============================================
	-- Author: Riyaz
	-- Create date	: 5-17-2016
	-- Description	: Insert or update FeedbackFile for individual 
	/*Parameters	: Exec [Usp_IU_FeedbackFileTxn] 
*/
	-- =============================================
	  @FeedbackFileTxnID INT=0
	 ,@FeedbackID INT=0
      ,@FileName varchar(255)=''
      ,@FileType varchar(255)=''
      ,@FileExtension varchar(255)=''
	 ,@FileContent varbinary(Max)=NULL
	 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		BEGIN TRANSACTION
		IF (@FileName is not NULL OR @FileName <> '')
			BEGIN
				IF ( @FeedbackID IS NOT NULL
						)
					BEGIN
							Insert into FeedbackFileTxn
							(
								FeedbackID,
								FileName,
								FileType,
								FileExtension,
								FileContent,
								[FileUploadedDate] 
							)
							values(
							 @FeedbackID,
							 isnull(@FileName,'-'),
							 isnull(@FileType,'-'),
							 isnull(@FileExtension,'-'),
							 @FileContent,
							 GETDATE()
							)
						SET @ID = IDENT_CURRENT('FeedbackFileTxn')
						select @ID
					END
					ELSE
					BEGIN
						Update FeedbackFileTxn set 
							FileName=isnull(@FileName,'-'),
							@FileType=isnull(@FileType,'-'),
							FileExtension=isnull(@FileExtension,'-'),
							FileContent = @FileContent,
							FileUploadedDate = GETDATE()
							where FeedbackFileTxnID=@FeedbackFileTxnID
						
						SET @ID = @FeedbackID
					END
			END
		COMMIT TRANSACTION
		IF @@TRANCOUNT = 0 
		  BEGIN
			 EXEC [dbo].[Usp_IU_Replica_FeedbackFileTxn]
					  @FeedbackFileTxnID = 0
					 ,@FeedbackID = @FeedbackID
					 ,@FileName = @FileName
					 ,@FileType = @FileType
					 ,@FileExtension = @FileExtension 
					 ,@FileContent = @FileContent;
		  END 
		 
	END TRY

	BEGIN CATCH
	   IF @@TRANCOUNT > 0 
		  BEGIN
			 ROLLBACK TRANSACTION
		  END
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

