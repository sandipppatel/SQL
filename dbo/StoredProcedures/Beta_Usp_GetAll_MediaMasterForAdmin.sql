CREATE PROCEDURE [Beta_Usp_GetAll_MediaMasterForAdmin]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 22-July-2019
-- Description	: Get All Blogs,Testimonials , Articles and Press , Events i.e Media Master 

--Parameters	: Exec [Beta_Usp_GetAll_MediaMasterForAdmin] 2,1,1,10
--				Exec [Beta_Usp_GetAll_MediaMasterForAdmin]@MediaTypeMasterID = 1,@SearchKeyword = "test"
-- =============================================
@MediaStatusID        INT = 0,
@MediaTypeMasterID    INT = 0,
@PageNo				  INT = 1,
@MediaPageSize         INT = 10,
@SearchKeyword		VARCHAR(200) =  NULL
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
		  IF @MediaTypeMasterID <> 0 AND @MediaTypeMasterID IS NOT NULL
		 BEGIN 
		 SELECT 
			COUNT(MM2.MediaMasterID) AS TotalMediaCount
			,(SELECT COUNT(MM1.MediaMasterID) FROM MediaMaster MM1 WITH(NOLOCK) where MM1.MediaStatusID = 1 and MM1.MediaTypeMasterID = @MediaTypeMasterID) AS CountDraftedMedia
			,(SELECT COUNT(MM1.MediaMasterID) FROM MediaMaster MM1 WITH(NOLOCK) where MM1.MediaStatusID = 2 and MM1.MediaTypeMasterID = @MediaTypeMasterID) AS CountPublishedMedia
			,(SELECT COUNT(MM1.MediaMasterID) FROM MediaMaster MM1 WITH(NOLOCK) where MM1.MediaStatusID = 3 and MM1.MediaTypeMasterID = @MediaTypeMasterID) AS CountInActiveMedia
			FROM MediaMaster MM2 WITH(NOLOCK)
			WHERE MM2.MediaTypeMasterID =  @MediaTypeMasterID
			END;

		 DECLARE @FirstRec INT;
		 SELECT @FirstRec = (@PageNo - 1) * @MediaPageSize;

		 /*--- For get list of media as per status Draft,Publish and InActive--*/
		 
		 IF @MediaStatusID > 0 AND @MediaStatusID <= 4 AND @MediaStatusID IS NOT NULL
		 BEGIN
			SELECT MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMM dd, yyyy')) as PostedDate
			,MTM.MediaType
			,MSM.MediaStatus
			,MM.SortID
			,(SELECT COUNT(EventGalleryFileTxnID) FROM EventGalleryFileTxn EGF WITH(NOLOCK)
				WHERE EGF.MediaMasterID = MM.MediaMasterID AND EGF.IsActive = 1
			) GalleryExists
			,EDT.GalleryURL
			,COUNT(1) OVER() AS TotalCount
			FROM MediaMaster MM WITH(NOLOCK)
			INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN EventDetailTxn EDT WITH(NOLOCK) ON EDT.MediaMasterID = MM.MediaMasterID
			WHERE MTM.MediaTypeMasterID = @MediaTypeMasterID
			AND MM.MediaStatusID = @MediaStatusID
			ORDER BY MM.PostedDate DESC
			
			OFFSET @FirstRec ROWS FETCH NEXT @MediaPageSize ROWS ONLY
            OPTION(RECOMPILE);
		 END;

		  /*--- For get list of media as per Search keyword--*/
		 ELSE IF @SearchKeyword IS NOT NULL AND @SearchKeyword <> ''
		  BEGIN
		   
			SELECT MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMM dd, yyyy')) as PostedDate
			,MTM.MediaType
			,MSM.MediaStatus
			,MM.SortID
			,(SELECT COUNT(EventGalleryFileTxnID) FROM EventGalleryFileTxn EGF WITH(NOLOCK)
				WHERE EGF.MediaMasterID = MM.MediaMasterID AND EGF.IsActive = 1
			) GalleryExists
			,EDT.GalleryURL
			,COUNT(1) OVER() AS TotalCount
			FROM MediaMaster MM WITH(NOLOCK)
			INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN EventDetailTxn EDT WITH(NOLOCK) ON EDT.MediaMasterID = MM.MediaMasterID
			WHERE MTM.MediaTypeMasterID = @MediaTypeMasterID
			AND (MM.Title like '%' + @SearchKeyword +'%'OR MM.Description like '%'+@SearchKeyword+'%')
			ORDER BY MM.PostedDate DESC
			
			OFFSET @FirstRec ROWS FETCH NEXT @MediaPageSize ROWS ONLY
            OPTION(RECOMPILE);
		 END;
		 
		 ELSE
		 BEGIN
		 SELECT MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMM dd, yyyy')) as PostedDate
			,MTM.MediaType
			,MSM.MediaStatus
			,MM.SortID
			,(SELECT COUNT(EventGalleryFileTxnID) FROM EventGalleryFileTxn EGF WITH(NOLOCK)
				WHERE EGF.MediaMasterID = MM.MediaMasterID AND EGF.IsActive = 1
			) GalleryExists
			,EDT.GalleryURL
			,COUNT(1) OVER() AS TotalCount
			FROM MediaMaster MM WITH(NOLOCK)
			INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN EventDetailTxn EDT WITH(NOLOCK) ON EDT.MediaMasterID = MM.MediaMasterID
			WHERE MTM.MediaTypeMasterID = @MediaTypeMasterID
			ORDER BY MM.PostedDate DESC
			
			OFFSET @FirstRec ROWS FETCH NEXT @MediaPageSize ROWS ONLY
            OPTION(RECOMPILE);
		 END;

		
	     END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

