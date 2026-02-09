
CREATE PROCEDURE [Usp_IU_ClientGeneralDocument]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 31-Aug-2017
	-- Description	: Insert or update Client General Document for individual 
	/*Parameters	: Exec [Usp_IU_ClientGeneralDocument] 
*/
	-- =============================================
	@ClientGeneralDocumentID INT = 0
	,@FileDocument VARBINARY(MAX)=NULL
	,@FileType VARCHAR(255) = NULL
	,@FileExtension VARCHAR(10) = NULL
	,@FileName VARCHAR(300) = NULL	
	,@Description VARCHAR(255) = NULL
	,@ClientID INT = 0
	,@IsFileUpdate BIT=0
	,@Highlight VARCHAR(255) = NULL
	,@CreatedOrModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@ClientGeneralDocumentID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM ClientGeneralDocument WITH (NOLOCK)
						WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID
						)
					)
			BEGIN
				INSERT INTO [dbo].ClientGeneralDocument (
					FileDocument
					,FileType
					,FileExtension
					,FileName
					,Description
					,ClientID
					,CreatedBy
					,CreatedDate
					)
				VALUES (
					@FileDocument
					,RTRIM(LTRIM(@FileType))
					,RTRIM(LTRIM(@FileExtension))
					,RTRIM(LTRIM(@FileName))
					,RTRIM(LTRIM(@Description))
					,@ClientID
					,@CreatedOrModifiedBy
					,GETDATE()
					)

				SET @ID = IDENT_CURRENT('ClientGeneralDocument')
			END
		ELSE
			BEGIN
				IF @IsFileUpdate=1 
					BEGIN
						UPDATE [dbo].ClientGeneralDocument
						SET FileDocument = @FileDocument
							,FileType = RTRIM(LTRIM(@FileType))
							,FileExtension = RTRIM(LTRIM(@FileExtension))
							,FileName = RTRIM(LTRIM(@FileName))							
							,Description = RTRIM(LTRIM(@Description))
							,ClientID = @ClientID
							,ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = GETDATE()
						WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID
					END
				ELSE
					BEGIN
						UPDATE [dbo].ClientGeneralDocument
						SET Description = @Description
							,ClientID = @ClientID
							,ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = GETDATE()
						WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID
					END

				SET @ID = @ClientGeneralDocumentID
			END
		IF @ID <> 0 AND @ID IS NOT NULL
			BEGIN
				IF @Highlight <> ' ' AND @Highlight IS NOT NULL
					BEGIN
						Insert Into ClientGeneralDocumentHighlight(
							ClientGeneralDocumentID
							,Highlight
							,CreatedBy
							,CreatedDate
							)
						VALUES (
								@ID
								,@Highlight
								,@CreatedOrModifiedBy
								,GETDATE()
								)
					END					
			END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

