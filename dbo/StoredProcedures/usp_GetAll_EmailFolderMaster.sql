CREATE PROCEDURE [usp_GetAll_EmailFolderMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Get All Record of dbo.EmailFolderMaster
-- Parameters	: Exec [usp_GetAll_EmailFolderMaster] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmailFolderMaster Table
@PageNo int = 1
,@PageSize int = 10 
,@SearchString varchar(100) = null
,@OrderBy varchar(20) = 'EmailFolderName'
,@SortBy  BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM dbo.EmailFolderMaster WITH (NOLOCK)
		END

	DECLARE @firstRecord INT
	SET @firstRecord = (@pageNo - 1) * @pageSize

 
  			SELECT 
  				EmailFolderID, 
  				EmailFolderName,
  				FolderImagePath,
  				DisplayOrderOnScreen,
  				CompanyID
			FROM dbo.EmailFolderMaster WITH(NOLOCK) 
			WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND EmailFolderName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
				ORDER BY 
					CASE
						WHEN @OrderBy = 'EmailFolderName' 
							AND @SortBy = 0 
							THEN EmailFolderName
						END ASC
					,CASE 
						WHEN @OrderBy = 'EmailFolderName' 
							AND @SortBy = 1 
							THEN EmailFolderName
						END DESC
					,CASE 
						WHEN @OrderBy = 'EmailFolderID' 
							AND @SortBy= 0  
							THEN EmailFolderID
						END ASC
					,CASE 
						WHEN @OrderBy = 'EmailFolderID' 
							AND @SortBy = 1 
							THEN EmailFolderID
						END DESC
				OFFSET @firstRecord ROWS
				FETCH NEXT @pageSize ROWS ONLY
				OPTION (RECOMPILE);
	 
			
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

