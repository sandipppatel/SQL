CREATE PROCEDURE [Beta_Usp_IU_GeneralDocument]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 05-03-2019
	-- Description	: Insert or update GeneralDocument 
	-- Parameters	: Exec [Beta_Usp_IU_GeneralDocument] 
	-- =============================================
	@GeneralDocumentsID INT = 0
	,@DocumentTitle VARCHAR(255) = ''
	,@Description VARCHAR(max) = NULL
	,@InUse BIT=0
	,@FileName VARCHAR(300) = ''
	,@FileType VARCHAR(255) = ''
	,@FileExtension VARCHAR(10) = ''
	,@FileContent VARBINARY(MAX)=NULL
	,@FileUploadedBy INT = NULL
	,@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@GeneralDocumentsID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM GeneralDocuments WITH (NOLOCK)
						WHERE GeneralDocumentsID = @GeneralDocumentsID
						)
					)
			BEGIN
				INSERT INTO [dbo].GeneralDocuments (
					FileContent
					,FileType
					,FileExtension
					,[FileName]
					,[Description]
					,DocumentTitle
					,InUse
					,FileUploadedBy
					,CompanyID
					)
				VALUES (
					@FileContent
					,RTRIM(LTRIM(@FileType))
					,RTRIM(LTRIM(@FileExtension))
					,RTRIM(LTRIM(@FileName))
					,RTRIM(LTRIM(@Description))
					,@DocumentTitle
					,@InUse
					,@FileUploadedBy
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('ClientDocument')
			END
		ELSE
			BEGIN
				UPDATE [dbo].GeneralDocuments
						SET FileContent = @FileContent
							,FileType = RTRIM(LTRIM(@FileType))
							,FileExtension = RTRIM(LTRIM(@FileExtension))
							,[FileName] = RTRIM(LTRIM(@FileName))
							,[Description] = RTRIM(LTRIM(@Description))
							,DocumentTitle = @DocumentTitle
							,InUse = @InUse
							,FileUploadedBy = @FileUploadedBy
							,CompanyID = @CompanyID
						WHERE GeneralDocumentsID = @GeneralDocumentsID									

				SET @ID = @GeneralDocumentsID
			END		

		SELECT @ID
		SET NOCOUNT OFF

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

