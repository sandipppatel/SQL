CREATE PROCEDURE [Beta_Usp_GetAll_MediaMaster]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 22-July-2019
-- Description	: Get All Blogs,Testimonials , Articles and Press i.e Media Master
--Parameters	: Exec [Beta_Usp_GetAll_MediaMaster] 
-- =============================================

AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
		 
			SELECT  TOP (3)
			MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
			,MFM.FileContent
			,MFM.FileExtension
			,MFM.FileName
			,MFM.FileType
			,MFM.YouTubeURL AS MediaYouTubeURL
			,MM.SortID
			 ,COUNT(1) OVER() AS TotalCount
			FROM MediaMaster MM WITH(NOLOCK)
			INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN MediaFileTxn MFM WITH(NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
			WHERE MSM.MediaStatusID = 2 -- Published
			AND MTM.MediaTypeMasterID = 1 -- Blog
			ORDER BY MM.PostedDate DESC
			
			/*-- get all list of Press --*/

			SELECT TOP (3)
			MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
			,MFM.FileContent
			,MFM.FileExtension
			,MFM.FileName
			,MFM.FileType
			,MFM.YouTubeURL AS MediaYouTubeURL
			,MM.SortID
			FROM MediaMaster MM WITH(NOLOCK)
			INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN MediaFileTxn MFM WITH(NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
			WHERE MSM.MediaStatusID = 2 -- Published
			AND MTM.MediaTypeMasterID = 2 -- Press
			ORDER BY MM.PostedDate DESC

			/*-- get all list of Articles --*/
			SELECT TOP (3)
			MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
			,MFM.FileContent
			,MFM.FileExtension
			,MFM.FileName
			,MFM.FileType
			,MFM.YouTubeURL AS MediaYouTubeURL
			,MM.SortID
			FROM MediaMaster MM WITH(NOLOCK)
			INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN MediaFileTxn MFM WITH(NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
			WHERE MSM.MediaStatusID = 2 -- Published
			AND MTM.MediaTypeMasterID = 3 -- Article
			ORDER BY MM.PostedDate DESC
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

