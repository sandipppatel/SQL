CREATE PROCEDURE [Beta_Usp_GetAll_MediaOnRangam]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 17-Sep-2019
-- Description	: Get  Blogs,Testimonials , Articles and Press on rangam.com home page
--Parameters	: Exec [Beta_Usp_GetAll_MediaOnRangam] 
-- =============================================

AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

             /*-- get all list of Blogs --*/

             SELECT TOP (4) MM.MediaMasterID,
                            MM.MediaStatusID,
                            MM.MediaTypeMasterID,
                            MM.Description,
                            MM.MediaURL,
                            MM.Title,
             (
                 SELECT FORMAT(MM.PostedDate, 'MMMM dd, yyyy')
             ) AS PostedDate,
                            MFM.FileContent,
                            MFM.FileExtension,
                            MFM.FileName,
                            MFM.FileType,
                            MFM.YouTubeURL AS MediaYouTubeURL,
                            MM.SortID,
                            COUNT(1) OVER() AS TotalCount
             FROM MediaMaster MM WITH (NOLOCK)
                  INNER JOIN MediaTypeMaster MTM WITH (NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
                  INNER JOIN MediaStatusMaster MSM WITH (NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
                  LEFT JOIN MediaFileTxn MFM WITH (NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
             WHERE MSM.MediaStatusID = 2 -- Published
                   AND MTM.MediaTypeMasterID = 1 -- Blog
             ORDER BY MM.PostedDate DESC;
			
             /*-- One Press Post --*/

             IF EXISTS
             (
                 SELECT TOP 1 MediaMaster.MediaMasterID
                 FROM MediaMaster
                 WHERE IsPressDisplayOnHome = 1
                       AND MediaStatusID = 2
                       AND MediaTypeMasterID = 2
             )
                 BEGIN
                     SELECT TOP (1) MM.MediaMasterID,
                                    MM.MediaStatusID,
                                    MM.MediaTypeMasterID,
                                    MM.Description,
                                    MM.MediaURL,
                                    MM.Title,
                     (
                         SELECT FORMAT(MM.PostedDate, 'MMMM dd, yyyy')
                     ) AS PostedDate,
                                    MFM.FileContent,
                                    FileExtension=ISNULL(MFM.FileExtension,''),
                                    FileName=ISNULL(MFM.FileName,''),
                                    FileType=ISNULL(MFM.FileType,''),
                                    MFM.YouTubeURL AS MediaYouTubeURL,
                                    MM.SortID
                     FROM MediaMaster MM WITH (NOLOCK)
                          INNER JOIN MediaTypeMaster MTM WITH (NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
                          INNER JOIN MediaStatusMaster MSM WITH (NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
                          LEFT JOIN MediaFileTxn MFM WITH (NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
                     WHERE MSM.MediaStatusID = 2 -- Published
                           AND MTM.MediaTypeMasterID = 2 -- Press
                           AND MM.IsPressDisplayOnHome = 1;
                 END;
             ELSE
                 BEGIN
                     SELECT TOP (1) MM.MediaMasterID,
                                    MM.MediaStatusID,
                                    MM.MediaTypeMasterID,
                                    MM.Description,
                                    MM.MediaURL,
                                    MM.Title,
                     (
                         SELECT FORMAT(MM.PostedDate, 'MMMM dd, yyyy')
                     ) AS PostedDate,
                                    MFM.FileContent,
                                    FileExtension=ISNULL(MFM.FileExtension,''),
                                    FileName=ISNULL(MFM.FileName,''),
                                    FileType=ISNULL(MFM.FileType,''),
                                    MFM.YouTubeURL AS MediaYouTubeURL,
                                    MM.SortID
                     FROM MediaMaster MM WITH (NOLOCK)
                          INNER JOIN MediaTypeMaster MTM WITH (NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
                          INNER JOIN MediaStatusMaster MSM WITH (NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
                          LEFT JOIN MediaFileTxn MFM WITH (NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
                     WHERE MSM.MediaStatusID = 2 -- Published
                           AND MTM.MediaTypeMasterID = 2 -- Press
                     ORDER BY MM.PostedDate DESC;
                 END;

             /*-- get all list of Articles --*/

             SELECT TOP (3) MM.MediaMasterID,
                            MM.MediaStatusID,
                            MM.MediaTypeMasterID,
                            MM.Description,
                            MM.MediaURL,
                            MM.Title,
             (
                 SELECT FORMAT(MM.PostedDate, 'MMMM dd, yyyy')
             ) AS PostedDate,
                            MFM.FileContent,
                            MFM.FileExtension,
                            MFM.FileName,
                            MFM.FileType,
                            MFM.YouTubeURL AS MediaYouTubeURL,
                            MM.SortID
             FROM MediaMaster MM WITH (NOLOCK)
                  INNER JOIN MediaTypeMaster MTM WITH (NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
                  INNER JOIN MediaStatusMaster MSM WITH (NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
                  LEFT JOIN MediaFileTxn MFM WITH (NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
             WHERE MSM.MediaStatusID = 2 -- Published
                   AND MTM.MediaTypeMasterID = 3 -- Article
             ORDER BY MM.PostedDate DESC;

			
             /*-- get all list of Testimonials --*/

             SELECT TOP (3) MM.MediaMasterID,
                            MM.MediaStatusID,
                            MM.MediaTypeMasterID,
                            MM.Description,
                            MM.Title,
             (
                 SELECT FORMAT(MM.PostedDate, 'MMMM dd, yyyy')
             ) AS PostedDate,
                            MM.SortID
             FROM MediaMaster MM WITH (NOLOCK)
                  INNER JOIN MediaTypeMaster MTM WITH (NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
                  INNER JOIN MediaStatusMaster MSM WITH (NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
             WHERE MSM.MediaStatusID = 2 -- Published
                   AND MTM.MediaTypeMasterID = 5 -- Testimonial
             ORDER BY MM.PostedDate DESC;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

