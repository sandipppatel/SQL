CREATE PROCEDURE [Beta_Usp_IU_MediaMaster]
-- =============================================
-- Author: Apeksha Patel
-- Create date	: 29-July-2019
-- Description	: Insert or update media master and its files in mediafiletxn 

/*Parameters	: Exec [Beta_Usp_IU_MediaMaster] 
*/

-- =============================================
@MediaMasterID        INT            = 0,
@MediaTypeMasterID    INT            = 0,
@MediaStatusID        INT            = 0,
@Title                VARCHAR(255)   = NULL,
@Description          VARCHAR(MAX)   = NULL,
@MediaURL             VARCHAR(255)   = NULL,
@PostedDate           DATETIME       = NULL,
@CreatedBy            INT            = 0,
@MediaMetaMasterID    INT            = 0,
@MetaKeywords         VARCHAR(2000)  = NULL,
@MetaDescription      VARCHAR(2000)  = NULL,
@MediaFileTxnID       INT            = 0,
@FileName             VARCHAR(255)   = NULL,
@FileType             VARCHAR(255)   = NULL,
@FileExtension        VARCHAR(255)   = NULL,
@FileContent          VARBINARY(MAX) = NULL,
@MediaYouTubeURL      NVARCHAR(2000) = NULL,
@CategoryIDs          VARCHAR(MAX)   = NULL,
@IsPressDisplayOnHome BIT            = 0,
@EventDetailTxnID     INT            = 0,
@EventStartDate       DATETIME       = NULL,
@EventEndDate         DATETIME       = NULL,
@BoothNo              VARCHAR(250)   = NULL,
@EventAddress         VARCHAR(2000)  = NULL,
@OurRoleInEvent       VARCHAR(500)   = NULL,
@GalleryURL           VARCHAR(499)   = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @MediaID INT;
             IF(@IsPressDisplayOnHome = 1)
                 BEGIN
                     UPDATE MediaMaster
                       SET
                           IsPressDisplayOnHome = 0
                     WHERE IsPressDisplayOnHome = 1
                           AND MediaTypeMasterID = @MediaTypeMasterID;
                 END;
             IF(@Title <> ''
                AND @Title IS NOT NULL
                AND @Description <> ''
                AND @Description IS NOT NULL)
                 BEGIN
                     IF @MediaTypeMasterID <> 0
                        AND @MediaTypeMasterID = 1
                        AND @MediaURL IS NOT NULL
                        AND @MediaURL <> ''
                         BEGIN
                             SET @MediaURL = (CASE
                                                  WHEN RIGHT(RTRIM(@MediaURL), 1) IN('/')
                                                  THEN RTRIM(@MediaURL)
                                                  ELSE RTRIM(@MediaURL)+'/'
                                              END);
                         END;
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM MediaMaster WITH (NOLOCK)
                           WHERE MediaMasterID = @MediaMasterID
                       ))
                         BEGIN
                             INSERT INTO [dbo].MediaMaster
                             (MediaTypeMasterID,
                              MediaStatusID,
                              Title,
                              Description,
                              MediaURL,
                              PostedDate,
                              CreatedBy,
                              CreatedDate,
                              IsPressDisplayOnHome
                             )
                             VALUES
                             (@MediaTypeMasterID,
                              @MediaStatusID,
                              @Title,
                              @Description,
                              @MediaURL,
                              --(CASE WHEN RIGHT(RTRIM(@MediaURL), 1) IN ('/') 
                              -- THEN RTRIM(@MediaURL) ELSE RTRIM(@MediaURL) + '/' END),
                              @PostedDate,
                              @CreatedBy,
                              GETDATE(),
                              @IsPressDisplayOnHome
                             );
                             SET @MediaID = IDENT_CURRENT('MediaMaster');
                             IF(@MediaID > 0)
                                 BEGIN
                                     UPDATE MediaMaster
                                       SET
                                           SortId = @MediaID
                                     WHERE MediaMasterID = @MediaID;--@MediaMasterID;

                                 END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].MediaMaster
                               SET
                                   MediaTypeMasterID = @MediaTypeMasterID,
                                   MediaStatusID = @MediaStatusID,
                                   Title = @Title,
                                   Description = @Description,
                                   MediaURL = @MediaURL,
                                   --MediaURL = (CASE WHEN RIGHT(RTRIM(@MediaURL), 1) IN ('/') 
                                   --	THEN RTRIM(@MediaURL) ELSE RTRIM(@MediaURL) + '/' END),
                                   PostedDate = @PostedDate,
                                   ModifiedDate = GETDATE(),
                                   ModifiedBy = @CreatedBy,
                                   IsPressDisplayOnHome = @IsPressDisplayOnHome
                             WHERE MediaMasterID = @MediaMasterID;
                             SET @MediaID = @MediaMasterID;
                         END;
                 END;

             --insert / update record in MediaMetaMaster
             IF(@MediaID <> 0
                AND (@MetaKeywords IS NOT NULL
                     OR @MetaDescription IS NOT NULL))
                 BEGIN
                     EXEC [dbo].[Beta_Usp_IU_MediaMetaMaster]
                          @MediaMetaMasterID,
                          @MediaID,
                          @MetaKeywords,
                          @MetaDescription;
                     --,@ID OUTPUT
                 END;
             -- insert/update record in MediaFileTxn
             IF(@MediaID <> 0)
                 BEGIN
                     EXEC [dbo].[Beta_Usp_IU_MediaFileTxn]
                          @MediaFileTxnID,
                          @MediaID,
                          @FileName,
                          @FileType,
                          @FileExtension,
                          @FileContent,
                          @MediaYouTubeURL;
                     --,@FileUploadedDate
                     --,@IsActive
                 END;
             -- insert/update record in MediaThumbnailImagePath - 25-June-2020-Apeksha
             IF(@MediaID <> 0
                AND @FileType LIKE '%image%')
                 BEGIN
                     DECLARE @ThumbnailImagePath VARCHAR(250)= NULL;
                     SET @ThumbnailImagePath = CONCAT('Content/images/BlogThumbnail/', @MediaID, '-', @FileName);
                     --'~/Content/images/BlogThumbnail/'+@MediaID+'-'+@FileName;
                     EXEC [dbo].[Beta_Usp_IU_MediaThumbnailImagePath]
                     --@ThumbnailImagePathID,
                          @MediaID,
                          @ThumbnailImagePath;
                 END;
             --add/update MediaCategoryMappingTxn
             IF @CategoryIds IS NOT NULL
                 BEGIN
                     EXEC [dbo].[Beta_Usp_IU_Media_CategoryMappingTxn]
                          @MediaID,
                          @CategoryIDs;
                 END;
             IF(@EventStartDate IS NOT NULL
                AND @EventStartDate <> '')
               AND (@EventAddress IS NOT NULL
                    AND @EventAddress <> '')
                 BEGIN
                     EXEC [dbo].[Beta_Usp_IU_EventDetailTxn]
                          @EventDetailTxnID,
                          @MediaID,
                          @EventStartDate,
                          @EventEndDate,
                          @BoothNo,
                          @EventAddress,
                          @OurRoleInEvent,
                          @GalleryURL;
                 END;
             SELECT @MediaID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

