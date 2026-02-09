

CREATE PROCEDURE [Beta_Usp_IU_MediaFileTxn]
	-- =============================================
	-- Author:	Apeksha Patel
	-- Create date	: 30-July-2019
	-- Description	: Insert or update media File for individual 
	/*Parameters	: Exec [Beta_Usp_IU_MediaFileTxn] 
*/
	-- =============================================
	 @MediaFileTxnID	 INT           = 0,
	 @MediaMasterID      INT           = 0,
	 @FileName			 VARCHAR(255)  = NULL,
     @FileType			 VARCHAR(255)  = NULL,
     @FileExtension		 VARCHAR(255)  = NULL,
     @FileContent		 VARBINARY(MAX)  = NULL,
     @MediaYouTubeURL    NVARCHAR(2000)  = NULL
     --@FileUploadedDate	 DATETIME	   = NULL,
    -- @IsActive			 INT           = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		--DECLARE @ID INT

		IF (@MediaMasterID <> 0 
		AND (
		(@FileName IS NOT NULL AND @FileName <> '') OR (@MediaYouTubeURL IS NOT NULL AND @MediaYouTubeURL <> '')
		) )
			
		BEGIN
			 IF(NOT EXISTS
                       (
                         SELECT 1
                         FROM MediaFileTxn WITH (NOLOCK)
                         WHERE MediaMasterID = @MediaMasterID AND MediaFileTxnID = @MediaFileTxnID
                       ))
				BEGIN
					INSERT INTO MediaFileTxn (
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
					,@MediaYouTubeURL
					,GETDATE()
					,1
					)
					--SET @ID = @MediaMasterID
						--SET @ID = IDENT_CURRENT('MediaFileTxn')
					END;
			ELSE
				BEGIN
				UPDATE dbo.[MediaFileTxn]
				SET [FileName] = ISNULL(@FileName, '-')
					,FileType = ISNULL(@FileType, '-')
					,FileExtension = ISNULL(@FileExtension, '-')
					,FileContent = @FileContent
					,YouTubeURL = @MediaYouTubeURL
				WHERE MediaMasterID = @MediaMasterID AND MediaFileTxnID = @MediaFileTxnID
				--SET @ID = @MediaMasterID
			    END;
		END;
			--SELECT @ID AS MediaID
		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END;

GO

