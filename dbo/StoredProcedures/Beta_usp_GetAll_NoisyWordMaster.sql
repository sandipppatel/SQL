
CREATE PROCEDURE [Beta_usp_GetAll_NoisyWordMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 19-04-2018
-- Description	: Get All Record of dbo.NoisyWordMaster
--Parameters	: Exec [Usp_GetAll_NoisyWordMaster] 
-- =============================================
	@CompanyID TINYINT=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'NoisyWordText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM NoisyWordMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT NoisyWordID
			,NoisyWordText
			,um.DisplayUserName		
			,NW.CreatedDate	
			,COUNT(0) over() AS TotalCount
		FROM NoisyWordMaster NW WITH (NOLOCK)			
		INNER JOIN UserMaster UM WITH (NOLOCK)
				ON UM.UserID=NW.CreatedBy
		WHERE NW.CompanyID=@CompanyID AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND NoisyWordText LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					
				AND 1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'NoisyWordID'
					AND @SortBy = 0
					THEN NoisyWordID
				END ASC
			,CASE 
				WHEN @OrderBy = 'NoisyWordID'
					AND @SortBy = 1
					THEN NoisyWordID
				END DESC
			,CASE 
				WHEN @OrderBy = 'NoisyWordText'
					AND @SortBy = 0
					THEN NoisyWordText
				END ASC
			,CASE 
				WHEN @OrderBy = 'NoisyWordText'
					AND @SortBy = 1
					THEN NoisyWordText
				END DESC
				Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

