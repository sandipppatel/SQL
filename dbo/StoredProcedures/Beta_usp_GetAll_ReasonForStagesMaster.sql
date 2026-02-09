

CREATE PROCEDURE [Beta_usp_GetAll_ReasonForStagesMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 16-08-2019
	-- Description	: Get All Record of dbo.ReasonForStagesMaster
	-- Parameters	: Exec [Beta_usp_GetAll_ReasonForStagesMaster] 
	/*Parameters will pass soon*/
	-- =============================================
	-- Parameters for ReasonForStagesMaster Table
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@ActionID  INT=0
	,@OrderBy VARCHAR(50) = 'ActionName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM dbo.ReasonForStagesMaster WITH (NOLOCK)
				WHERE CompanyID=@CompanyID and IsActive = 1
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RSM.ReasonID
				,RSM.ReasonText
				,RSM.ActionID
				,RSM.CompanyID
				,AM.ActionName
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.ReasonForStagesMaster RSM WITH (NOLOCK)
		LEFT JOIN ActionMaster AM WITH (NOLOCK)
			ON AM.ActionID=RSM.ActionID
		WHERE RSM.CompanyID=@CompanyID and RSM.IsActive = 1
		AND ((@ActionID>0 AND(RSM.ActionID IS NULL OR RSM.ActionID=@ActionID))
		OR (@ActionID=0 AND 1=1)) 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ReasonText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ReasonText'
					AND @SortBy = 0
					THEN ReasonText
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReasonText'
					AND @SortBy = 1
					THEN ReasonText
				END DESC
			,CASE 
				WHEN @OrderBy = 'ActionName'
					AND @SortBy = 0
					THEN ActionName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReasonID'
					AND @SortBy = 1
					THEN ReasonID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ReasonID'
					AND @SortBy = 0
					THEN ReasonID
				END ASC

			,CASE 
				WHEN @OrderBy = 'ActionName'
					AND @SortBy = 1
					THEN ActionName
				END DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

