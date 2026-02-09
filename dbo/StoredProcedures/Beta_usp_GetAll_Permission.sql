

CREATE PROCEDURE [Beta_usp_GetAll_Permission]
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method
-- Parameters	: Exec [usp_GetAll_Permission] 0,0,null,'PermissionDescription',0
-- =============================================

	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'PermissionDescription'
	,@SortBy BIT = 0 --Asc=0 ,desc=1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageNo = 0 )
			BEGIN
				SET @PageNo=1
			END
		IF (@PageSize = 0 )
			BEGIN
				SELECT @PageSize = Count(0)
				FROM Permission WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT PermissionID
			,PermissionDescription
			,WebArea
			,P.MenuID
			,MM.MenuTitle
			,COUNT(0) OVER () AS TotalCount
		FROM Permission P WITH (NOLOCK)			
			Left Join MenuMaster MM WITH (NOLOCK) on MM.MenuID=P.MenuID
		WHERE
			(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND PermissionDescription LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY  CASE 
				WHEN @OrderBy = 'PermissionDescription'
					AND @SortBy = 0
					THEN PermissionDescription
				END ASC
			 ,CASE 
				WHEN @OrderBy = 'WebArea'
					AND @SortBy = 0
					THEN WebArea
				END ASC
			,CASE 
				WHEN @OrderBy = 'PermissionDescription'
					AND @SortBy = 1
					THEN PermissionDescription
				END DESC
			,CASE 
				WHEN @OrderBy = 'WebArea'
					AND @SortBy = 1
					THEN WebArea
				END DESC  Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		--OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

