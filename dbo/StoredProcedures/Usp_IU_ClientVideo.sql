

CREATE PROCEDURE [Usp_IU_ClientVideo]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 26-Sept-2017
	-- Description	: Insert or update Client Video for individual 
	/*Parameters	: Exec [Usp_IU_ClientVideo] 
*/
	-- =============================================
	@ClientVideoID INT = 0
	,@FileDocument VARBINARY(MAX)=NULL
	,@FileType VARCHAR(255) = NULL
	,@FileExtension VARCHAR(10) = NULL
	,@FileName VARCHAR(300) = NULL	
	,@Description VARCHAR(255) = NULL
	,@ClientID INT = 0
	,@IsFileUpdate BIT=0	
	,@CreatedOrModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@ClientVideoID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM ClientVideo WITH (NOLOCK)
						WHERE ClientVideoID = @ClientVideoID
						)
					)
			BEGIN
				INSERT INTO [dbo].ClientVideo (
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

				SET @ID = IDENT_CURRENT('ClientVideo')
			END
		ELSE
			BEGIN
				IF @IsFileUpdate=1 
					BEGIN
						UPDATE [dbo].ClientVideo
						SET FileDocument = @FileDocument
							,FileType = RTRIM(LTRIM(@FileType))
							,FileExtension = RTRIM(LTRIM(@FileExtension))
							,FileName = RTRIM(LTRIM(@FileName))							
							,Description = RTRIM(LTRIM(@Description))
							,ClientID = @ClientID
							,ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = GETDATE()
						WHERE ClientVideoID = @ClientVideoID
					END
				ELSE
					BEGIN
						UPDATE [dbo].ClientVideo
						SET Description = @Description
							,ClientID = @ClientID
							,ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = GETDATE()
						WHERE ClientVideoID = @ClientVideoID
					END

				SET @ID = @ClientVideoID
			END
		
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

