CREATE PROCEDURE [Beta_Usp_GetAll_BlogForListing]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 28-Aug-2019
-- Description	: Get All Blogs with pagination on /blogs listing page
--Parameters	: Exec [Beta_Usp_GetAll_BlogForListing] 1,5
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
			--,(SELECT DATENAME(MONTH, MM.PostedDate) + RIGHT(CONVERT(VARCHAR(12), MM.PostedDate, 109), 9)) AS PostedDate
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
			AND MTM.MediaTypeMasterID = 1 -- Blog
			ORDER BY MM.PostedDate DESC
			
			 OFFSET @FirstRec ROWS FETCH NEXT @MediaPageSize ROWS ONLY
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

