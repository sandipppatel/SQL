CREATE PROCEDURE [Beta_Usp_GetAll_BlogByCategory]
-- =============================================
-- Author: Apeksha Patel
-- Create date	:05-Aug-2019
-- Description	: Get all list of blogs by Category url
-- Parameters	: Exec [Beta_Usp_GetAll_BlogByCategory] 'human-resource-management'
-- =============================================
@CategoryURL varchar(250) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 IF @CategoryURL IS NOT NULL AND @CategoryURL <> ''
			 BEGIN
			SET @CategoryURL = CASE WHEN RIGHT(RTRIM(@CategoryURL), 1) IN ('/') 
							  THEN RTRIM(@CategoryURL) ELSE RTRIM(@CategoryURL) + '/' END
			 END;
            SELECT MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
			,MFM.MediaFileTxnID
			,MFM.FileContent
			,MFM.FileExtension
			,MFM.FileName
			,MFM.FileType
			,MFM.YouTubeURL AS MediaYouTubeURL
			,MMM.MetaDescription
			,MMM.MetaKeywords
			,MTM.MediaType
			,MSM.MediaStatus
			,MMM.MediaMetaMasterID
			FROM MediaCategoryMaster MCM WITH (NOLOCK)
			INNER JOIN MediaCategoryMappingTxn MCMT ON MCMT.MediaCategoryID =  MCM.MediaCategoryID
			INNER JOIN MediaMaster MM ON MM.MediaMasterID = MCMT.MediaMasterID 
            INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN MediaFileTxn MFM WITH(NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
			LEFT JOIN MediaMetaMaster MMM WITH(NOLOCK) ON MMM.MediaMasterID = MM.MediaMasterID
             WHERE (MM.MediaTypeMasterID = 1 --Blog
			  AND
				(@CategoryURL IS NOT NULL AND @CategoryURL <> '' AND MCM.CategoryURL = @CategoryURL)
				 )
			  ORDER BY MM.PostedDate DESC
			/*-- get all list of Category with count --*/
			---Exec [Beta_Usp_GetAll_CategoryForMediaDetail] 
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

