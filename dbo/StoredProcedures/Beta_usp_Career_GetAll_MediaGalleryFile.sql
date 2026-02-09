CREATE PROCEDURE [Beta_usp_Career_GetAll_MediaGalleryFile]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 15-DEC-2022	
	-- Description	: Get All Record of dbo.MediaGalleryFile
	-- Parameters	: Exec [Beta_usp_Career_GetAll_MediaGalleryFile] 
	/*Parameters will pass soon*/
	-- =============================================	

@PageNo				  INT = 1,
@MediaPageSize         INT = 10,
@SearchKeyword		VARCHAR(200) =  NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @FirstRec INT;
		SELECT @FirstRec = (@PageNo - 1) * @MediaPageSize;

		SELECT MediaGalleryMasterID
				,FileText
				,FileName
				,FileFullPath
				,CreatedBy
				,CreatedDate
				,COUNT(1) OVER() AS TotalCount
		FROM MediaGalleryMaster MGM WITH (NOLOCK)
		WHERE ((@SearchKeyword IS NOT NULL AND  MGM.FileText like '%' + @SearchKeyword +'%') OR (@SearchKeyword IS NULL AND 1=1))
		ORDER BY MGM.CreatedDate DESC

		OFFSET @FirstRec ROWS FETCH NEXT @MediaPageSize ROWS ONLY
        OPTION(RECOMPILE);

	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

