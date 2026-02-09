
CREATE PROCEDURE [Usp_SC_GetAll_MediaMaster_TopThree]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 25 NOV 2022
-- Description	: Get All Blogs,Testimonials , Articles and Press i.e Media Master
--Parameters	: Exec [Usp_SC_GetAll_MediaMaster_TopThree] 
-- =============================================

AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
		 	SELECT a.MediaMasterID
				,a.MediaStatusID
				,a.MediaTypeMasterID
				,a.Description
				,a.MediaURL
				,a.Title
				,A.PostedDate
				,MFM.FileContent
				,MFM.FileExtension
				,MFM.FileName
				,MFM.FileType
				,MFM.YouTubeURL AS MediaYouTubeURL
			FROM (
				SELECT 
						MM.MediaMasterID
						,MM.MediaStatusID
						,MM.MediaTypeMasterID
						,MM.Description
						,MM.MediaURL
						,MM.Title
						,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
				
						,MM.SortID
						,ROW_NUMBER() --use RANK() if you want ranking
					 over (Partition BY MTM.MediaTypeMasterID
					ORDER BY MM.PostedDate DESC ) AS Rank
					FROM MediaMaster MM WITH(NOLOCK)
					INNER JOIN NewsMediaTypeMaster MTM WITH(NOLOCK) 
						ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
					INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) 
						ON MSM.MediaStatusID = MM.MediaStatusID
			
					WHERE MSM.MediaStatusID = 2 -- Published
						--AND MTM.MediaTypeMasterID = 3 -- Article
					AND MTM.MediaTypeMasterID IN(1)
				) a 
				LEFT JOIN MediaFileTxn MFM WITH(NOLOCK) 
					ON MFM.MediaMasterID = a.MediaMasterID
				WHERE Rank <= 3
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

