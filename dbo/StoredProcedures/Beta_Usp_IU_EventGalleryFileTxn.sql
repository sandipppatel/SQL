


CREATE PROCEDURE [Beta_Usp_IU_EventGalleryFileTxn]
	-- =============================================
	-- Author:	Apeksha Patel
	-- Create date	: 16-Oct-2019
	-- Description	: Insert or update event gallery File for individual 
	/*Parameters	: Exec [Beta_Usp_IU_EventGalleryFileTxn] 
*/
	-- =============================================
	 @EventGalleryFileTxnID	 INT           = 0,
	 @MediaMasterID      INT           = 0,
	 @FileName			 VARCHAR(255)  = NULL,
     @FileType			 VARCHAR(255)  = NULL,
     @FileExtension		 VARCHAR(255)  = NULL,
     @FileContent		 VARBINARY(MAX)  = NULL,
     @YouTubeURL    NVARCHAR(2000)  = NULL
     --@FileUploadedDate	 DATETIME	   = NULL,
    -- @IsActive			 INT           = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		--DECLARE @ID INT

		IF (@MediaMasterID <> 0 
		AND (
		(@FileName IS NOT NULL AND @FileName <> '') OR (@YouTubeURL IS NOT NULL AND @YouTubeURL <> '')
		) )
			
		--BEGIN
		
			 --IF(NOT EXISTS
    --                   (
    --                     SELECT 1
    --                     FROM MediaFileTxn WITH (NOLOCK)
    --                     WHERE MediaMasterID = @MediaMasterID AND MediaFileTxnID = @MediaFileTxnID
    --                   ))
				BEGIN
					INSERT INTO EventGalleryFileTxn(
					MediaMasterID
					,[FileName]
					,FileType
					,FileExtension
					,FileContent
					,YouTubeURL
					,FileUploadedDate
					,IsActive
					)
				VALUES (
					@MediaMasterID
					,ISNULL(@FileName, '-')
					,ISNULL(@FileType, '-')
					,ISNULL(@FileExtension, '-')
					,@FileContent
					,@YouTubeURL
					,GETDATE()
					,1
					)
					--SET @ID = @MediaMasterID
						--SET @ID = IDENT_CURRENT('MediaFileTxn')
					END;
			ELSE
				BEGIN
				UPDATE dbo.[EventGalleryFileTxn]
				SET [FileName] = ISNULL(@FileName, '-')
					,FileType = ISNULL(@FileType, '-')
					,FileExtension = ISNULL(@FileExtension, '-')
					,FileContent = @FileContent
					,YouTubeURL = @YouTubeURL
				WHERE MediaMasterID = @MediaMasterID AND EventGalleryFileTxnID = @EventGalleryFileTxnID
				--SET @ID = @MediaMasterID
			    END;
		--END;
			--SELECT @ID AS MediaID
		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END;

GO

