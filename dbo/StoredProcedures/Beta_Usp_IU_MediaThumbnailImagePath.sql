CREATE PROCEDURE [Beta_Usp_IU_MediaThumbnailImagePath]
-- =============================================
-- Author:	Apeksha Patel
-- Create date	: 30-June-2020
-- Description	: Insert or update media thumbnail image path 

/*Parameters	: Exec [Beta_Usp_IU_MediaThumbnailImagePath] 
*/

-- =============================================
--@MediaThumbnailImagePathID INT          = 0,
@MediaMasterID             INT          = 0,
@ThumbnailImagePath        VARCHAR(250) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@MediaMasterID <> 0
                AND @ThumbnailImagePath IS NOT NULL)
                 BEGIN
                     BEGIN
                         INSERT INTO MediaThumbnailImagePath
                         (MediaMasterID,
                          ThumbnailImagePath,
                          CreatedDate
                         )
                         VALUES
                         (@MediaMasterID,
                          @ThumbnailImagePath,
                          GETDATE()
                         );
                         --SET @ID = @MediaMasterID
                         --SET @ID = IDENT_CURRENT('MediaFileTxn')
                     END;
                 END;
             --SELECT @ID AS MediaID
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

