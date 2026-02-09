CREATE PROCEDURE [usp_GetAll_GrossProfitMarginIncentiveTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Get All Record of dbo.GrossProfitMarginIncentiveTypeMaster
-- Parameters	: Exec [usp_GetAll_GrossProfitMarginIncentiveTypeMaster] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for GrossProfitMarginIncentiveTypeMaster Table
@PageNo int = 1
,@PageSize int = 10 
,@SearchString varchar(100) = null
,@OrderBy varchar(20) = 'GPMIncentiveTypeText'
,@SortBy  BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM dbo.GrossProfitMarginIncentiveTypeMaster WITH (NOLOCK)
		END

	DECLARE @firstRecord INT
	SET @firstRecord = (@pageNo - 1) * @pageSize

 
  			SELECT 
  				GPMIncentiveTypeID, 
  				GPMIncentiveTypeText
			FROM dbo.GrossProfitMarginIncentiveTypeMaster WITH(NOLOCK) 
			WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND GPMIncentiveTypeText LIKE '%' + @SearchString + '%'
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
						WHEN @OrderBy = 'GPMIncentiveTypeText' 
							AND @SortBy = 0 
							THEN GPMIncentiveTypeText
						END ASC
					,CASE 
						WHEN @OrderBy = 'GPMIncentiveTypeText' 
							AND @SortBy = 1 
							THEN GPMIncentiveTypeText
						END DESC
					,CASE 
						WHEN @OrderBy = 'GPMIncentiveTypeID' 
							AND @SortBy= 0  
							THEN GPMIncentiveTypeID
						END ASC
					,CASE 
						WHEN @OrderBy = 'GPMIncentiveTypeID' 
							AND @SortBy = 1 
							THEN GPMIncentiveTypeID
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

