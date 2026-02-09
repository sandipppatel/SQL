CREATE PROCEDURE [Beta_Usp_GetAll_ArticlesForListing]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 09-Sep-2019
-- Description	: Get All Articles/Thought Leadershuip with pagination on /Articles listing page
--Parameters	: Exec [Beta_Usp_GetAll_ArticlesForListing] 1,20
-- =============================================

@PageNo				  INT = 1,
@MediaPageSize         INT = 10
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
		  DECLARE @FirstRec INT;
		  SELECT @FirstRec = (@PageNo - 1) * @MediaPageSize;
			
			SELECT MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
			--,(select convert(varchar, MM.PostedDate, 107)) AS PostedDate
			,MFM.FileContent
			,MFM.FileExtension
			,MFM.FileName
			,MFM.FileType
			,MFM.YouTubeURL AS MediaYouTubeURL
			,MTM.MediaType
			,MSM.MediaStatus
			,MM.SortID
			 ,COUNT(1) OVER() AS TotalCount
			FROM MediaMaster MM WITH(NOLOCK)
			INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN MediaFileTxn MFM WITH(NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
			WHERE MSM.MediaStatusID = 2 -- Published
			AND MTM.MediaTypeMasterID = 3 -- Articles
			ORDER BY MM.PostedDate DESC
			 
			 OFFSET @FirstRec ROWS FETCH NEXT @MediaPageSize ROWS ONLY
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

