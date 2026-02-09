CREATE PROCEDURE [Usp_IU_ClientDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Insert or update ClientDocument for individual 
	/*Parameters	: Exec [Usp_IU_ClientDocument] 
*/
	-- =============================================
	@ClientDocumentID INT = 0
	,@FileDocument VARBINARY(MAX)=NULL
	,@FileType VARCHAR(255) = NULL
	,@FileExtension VARCHAR(10) = NULL
	,@FileName VARCHAR(300) = NULL
	,@DocumentType INT = 0
	,@ContractTypeID INT = 0
	,@Description VARCHAR(255) = NULL
	,@ClientID INT = 0
	,@IsFileUpdate BIT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@ClientDocumentID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM ClientDocument WITH (NOLOCK)
						WHERE ClientDocumentID = @ClientDocumentID
						)
					)
			BEGIN
				INSERT INTO [dbo].ClientDocument (
					FileDocument
					,FileType
					,FileExtension
					,FileName
					,DocumentType
					,ContractTypeID
					,Description
					,ClientID
					)
				VALUES (
					@FileDocument
					,RTRIM(LTRIM(@FileType))
					,RTRIM(LTRIM(@FileExtension))
					,RTRIM(LTRIM(@FileName))
					,@DocumentType
					,@ContractTypeID
					,RTRIM(LTRIM(@Description))
					,@ClientID
					)

				SET @ID = IDENT_CURRENT('ClientDocument')
			END
			ELSE
			BEGIN
				IF @IsFileUpdate=1 
					BEGIN
						UPDATE [dbo].ClientDocument
						SET FileDocument = @FileDocument
							,FileType = RTRIM(LTRIM(@FileType))
							,FileExtension = RTRIM(LTRIM(@FileExtension))
							,FileName = RTRIM(LTRIM(@FileName))
							,DocumentType = @DocumentType
							,ContractTypeID = @ContractTypeID
							,Description = RTRIM(LTRIM(@Description))
							,ClientID = @ClientID
						WHERE ClientDocumentID = @ClientDocumentID
					END
				ELSE
					BEGIN
						UPDATE [dbo].ClientDocument
						SET DocumentType = @DocumentType
							,ContractTypeID = @ContractTypeID
							,Description = @Description
							,ClientID = @ClientID
						WHERE ClientDocumentID = @ClientDocumentID
					END

				SET @ID = @ClientDocumentID
			END
		

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

