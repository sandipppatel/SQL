

CREATE PROCEDURE [Beta_usp_IU_FeedbackFileTxn]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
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
	 ,@CompanyID TINYINT=NULL
	 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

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
								FileContent 
								,CompanyID 
							)
							values(
							 @FeedbackID,
							 isnull(@FileName,'-'),
							 isnull(@FileType,'-'),
							 isnull(@FileExtension,'-'),
							 @FileContent
							 ,@CompanyID 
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
							,CompanyID=@CompanyID
							where FeedbackFileTxnID=@FeedbackFileTxnID
						
						SET @ID = @FeedbackID
					END
			END
		 
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

