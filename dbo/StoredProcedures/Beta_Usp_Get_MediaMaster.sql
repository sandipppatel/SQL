CREATE PROCEDURE [Beta_Usp_Get_MediaMaster]
-- =============================================
-- Author: Apeksha Patel
-- Create date	:05-Aug-2019
-- Description	:get  Media  by Media master Id; this SP used for check duplication of title & URL ; also used for get media by title 
-- Parameters	: Exec [Beta_Usp_Get_MediaMaster] 0,@MediaURL = 'testing......-demo-blog'
--				Exec [Beta_Usp_Get_MediaMaster] 0,@MediaURL = 'testing......-demo-blog/'
--				 Exec [Beta_Usp_Get_MediaMaster] @GalleryURL = 'test1'
-- =============================================
@MediaMasterID INT          = 0,
@MediaURL      VARCHAR(250) = NULL,
@Title         VARCHAR(500) = NULL,
@GalleryURL    VARCHAR(250) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             --------Set @MediaURL1 and @GalleryURL1 for check url with '/'--------------------
             DECLARE @MediaURL1 VARCHAR(250)= NULL;
             DECLARE @GalleryURL1 VARCHAR(250)= NULL;
             IF @MediaURL IS NOT NULL
                AND @MediaURL <> ''
                 BEGIN
                     SET @MediaURL1 = CASE
                                          WHEN RIGHT(RTRIM(@MediaURL), 1) IN('/')
                                          THEN RTRIM(@MediaURL)
                                          ELSE RTRIM(@MediaURL)+'/'
                                      END;
                 END;
             IF @GalleryURL IS NOT NULL
                AND @GalleryURL <> ''
                 BEGIN
                     SET @GalleryURL1 = CASE
                                            WHEN RIGHT(RTRIM(@GalleryURL), 1) IN('/')
                                            THEN RTRIM(@GalleryURL)
                                            ELSE RTRIM(@GalleryURL)+'/'
                                        END;
                 END;
             SELECT MM.MediaMasterID,
                    MM.MediaStatusID,
                    MM.MediaTypeMasterID,
                    MM.Description,
                    MM.MediaURL,
                    MM.MediaURL AS MediaURL1,
                    MM.Title,
                    MM.PostedDate			,
                    --,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
                    MFM.MediaFileTxnID,
                    MFM.FileContent,
                    MFM.FileExtension,
                    MFM.FileName,
                    MFM.FileType,
                    MFM.YouTubeURL AS MediaYouTubeURL,
                    MMM.MetaDescription,
                    MMM.MetaKeywords,
                    MTM.MediaType,
                    MSM.MediaStatus,
                    MMM.MediaMetaMasterID,
                    CategoryTxn = STUFF(
                                       (
                                           SELECT ','+STR(MCT.MediaCategoryID)
                                           FROM dbo.MediaCategoryMappingTxn MCT WITH (NOLOCK)
                                           WHERE MediaMasterID = MM.MediaMasterID
                                           FOR XML PATH('')
                                       ), 1, 1, ''),
                    CategoryNameTxn = STUFF(
                                           (
                                               SELECT ','+MCM.CategoryName
                                               FROM dbo.MediaCategoryMappingTxn MCT WITH (NOLOCK)
                                                    LEFT JOIN MediaCategoryMaster MCM WITH (nolock) ON MCM.MediaCategoryID = MCT.MediaCategoryID
                                               WHERE MediaMasterID = MM.MediaMasterID
                                               FOR XML PATH('')
                                           ), 1, 1, '')			,
                                           --,PrevTitle = (SELECT TOP 1 MM1.title  from MediaMaster MM1 where mm1.SortID = MM.SortID-1 )
                    NextTitle =
             (
                 SELECT TOP 1 MM1.title
                 FROM MediaMaster MM1
                 WHERE mm1.PostedDate > MM.PostedDate
                       AND MM1.MediaTypeMasterID = mm.MediaTypeMasterID
                 ORDER BY mm1.PostedDate ASC
             ),
                    PrevTitle =
             (
                 SELECT TOP 1 MM2.title
                 FROM MediaMaster MM2
                 WHERE MM.PostedDate > mm2.PostedDate
                       AND MM2.MediaTypeMasterID = mm.MediaTypeMasterID
                 ORDER BY mm2.PostedDate DESC
             ),
                    NextMediaURL =
             (
                 SELECT TOP 1 MM1.MediaURL
                 FROM MediaMaster MM1
                 WHERE mm1.PostedDate > MM.PostedDate
                       AND MM1.MediaTypeMasterID = mm.MediaTypeMasterID
                 ORDER BY mm1.PostedDate ASC
             ),
                    PrevMediaURL =
             (
                 SELECT TOP 1 MM2.MediaURL
                 FROM MediaMaster MM2
                 WHERE MM.PostedDate > mm2.PostedDate
                       AND MM2.MediaTypeMasterID = mm.MediaTypeMasterID
                 ORDER BY mm2.PostedDate DESC
             )             ,
                                           --,PrevMediaURL = (SELECT TOP 1 MM1.MediaURL  from MediaMaster MM1 where mm1.SortID = MM.SortID-1 )
                                           --,NextMediaURL = (SELECT TOP 1 MM2.MediaURL  from MediaMaster MM2 where MM2.SortID = MM.SortID+1 )
                    MM.IsPressDisplayOnHome,
                    EDT.EventDetailTxnID,
                    EDT.StartDate AS EventStartDate,
                    EDT.EndDate AS EventEndDate,
                    EDT.BoothNo,
                    EDT.Address AS EventAddress,
                    EDT.OurRoleInEvent,
                    EDT.GalleryURL,
                    CASE
                        WHEN(EDT.StartDate = EDT.EndDate)
                        THEN FORMAT(EDT.StartDate, 'MMM dd, yyyy')
                        WHEN(EDT.EndDate > EDT.StartDate
                             AND (DATEPART(year, EDT.EndDate) = DATEPART(year, EDT.StartDate))
                             AND (DATEPART(MONTH, EDT.EndDate) = DATEPART(MONTH, EDT.StartDate)))
                        THEN FORMAT(EDT.StartDate, 'MMM')+' '+DATENAME(day, EDT.StartDate)+'-'+DATENAME(day, EDT.EndDate)+', '+DATENAME(year, EDT.StartDate)
                        WHEN((DATEPART(year, EDT.EndDate) = DATEPART(year, EDT.StartDate))
                             AND (DATEPART(MONTH, EDT.EndDate) != DATEPART(MONTH, EDT.StartDate)))
                        THEN FORMAT(EDT.StartDate, 'MMM')+' '+DATENAME(day, EDT.StartDate)+' - '+' '+FORMAT(EDT.EndDate, 'MMM')+' '+DATENAME(day, EDT.EndDate)+', '+DATENAME(year, EDT.StartDate)
                        WHEN(DATEPART(year, EDT.EndDate) != DATEPART(year, EDT.StartDate))
                        THEN FORMAT(EDT.StartDate, 'MMM')+' '+DATENAME(day, EDT.StartDate)+', '+DATENAME(year, EDT.StartDate)+' -'+DATENAME(day, EDT.EndDate)+' '+FORMAT(EDT.EndDate, 'MMM')+', '+DATENAME(year, EDT.EndDate)
                    END AS EventDisplayDate,
				ThumbnailImagePath = (SELECT TOP 1 ThumbnailImagePath FROM MediaThumbnailImagePath WHERE MediaMasterID = MM.MediaMasterID ORDER BY CreatedDate DESC)
             FROM MediaMaster MM WITH (NOLOCK)
                  INNER JOIN MediaTypeMaster MTM WITH (NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
                  INNER JOIN MediaStatusMaster MSM WITH (NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
                  LEFT JOIN MediaFileTxn MFM WITH (NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
                  LEFT JOIN MediaMetaMaster MMM WITH (NOLOCK) ON MMM.MediaMasterID = MM.MediaMasterID
                  LEFT JOIN EventDetailTxn EDT WITH (NOLOCK) ON EDT.MediaMasterID = MM.MediaMasterID
             --WHERE MM.MediaMasterID = @MediaMasterID;
             WHERE((@MediaMasterID <> 0
                    AND MM.MediaMasterID = @MediaMasterID)
                   OR (@MediaURL IS NOT NULL
                       AND @MediaURL <> ''
                       AND MediaURL = @MediaURL)
                   OR (@MediaURL1 IS NOT NULL
                       AND @MediaURL1 <> ''
                       AND MediaURL = @MediaURL1)
                   OR (@Title IS NOT NULL
                       AND @Title <> ''
                       AND Title = @Title)
                   OR (@GalleryURL IS NOT NULL
                       AND @GalleryURL <> ''
                       AND EDT.GalleryURL = @GalleryURL)
                   OR (@GalleryURL1 IS NOT NULL
                       AND @GalleryURL1 <> ''
                       AND EDT.GalleryURL = @GalleryURL1));
             IF(@GalleryURL IS NOT NULL
                AND @GalleryURL <> '')
               OR (@MediaMasterID <> 0)
                 BEGIN
                     SELECT EGT.EventGalleryFileTxnID,
                            EGT.MediaMasterID,
                            EGT.[FileName],
                            EGT.FileType,
                            EGT.FileExtension,
                            EGT.FileContent,
                            EGT.YouTubeURL AS EventGalleryYouTubeURL,
                            EGT.FileUploadedDate
                     FROM EventGalleryFileTxn EGT WITH (NOLOCK)
                          LEFT JOIN EventDetailTxn EDT WITH (NOLOCK) ON EDT.MediaMasterID = EGT.MediaMasterID
                     --WHERE MediaMasterID = @MediaMasterID
                     WHERE((@MediaMasterID <> 0
                            AND EGT.MediaMasterID = @MediaMasterID)
                           OR (@GalleryURL IS NOT NULL
                               AND @GalleryURL <> ''
                               AND EDT.GalleryURL = @GalleryURL)
                           OR (@GalleryURL1 IS NOT NULL
                               AND @GalleryURL1 <> ''
                               AND EDT.GalleryURL = @GalleryURL1))
                          -- EDT.GalleryURL = @GalleryURL
                          AND EGT.IsActive = 1;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

