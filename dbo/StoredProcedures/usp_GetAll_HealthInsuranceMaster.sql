

CREATE PROCEDURE [usp_GetAll_HealthInsuranceMaster]
-- =============================================
-- Author		: Nehal T
-- Create date	: 03-20-2017
-- Description	: Get All Record of dbo.HealthInsurance
--Parameters	: Exec [Usp_GetAll_HealthInsuranceMaster] 
-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'HealthInsuranceName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM HealthInsuranceMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT HealthInsuranceID
			,HealthInsuranceName
			,CreatedBy
			,CreatedDate
			,ModifiedBy
			,ModifiedDate
			,COUNT(0) over() AS TotalCount
		FROM HealthInsuranceMaster
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND HealthInsuranceName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'HealthInsuranceID'
					AND @SortBy = 0
					THEN HealthInsuranceID
				END ASC
			,CASE 
				WHEN @OrderBy = 'HealthInsuranceID'
					AND @SortBy = 1
					THEN HealthInsuranceID
				END DESC
			,CASE 
				WHEN @OrderBy = 'HealthInsuranceName'
					AND @SortBy = 0
					THEN HealthInsuranceName
				END ASC
			,CASE 
				WHEN @OrderBy = 'HealthInsuranceName'
					AND @SortBy = 1
					THEN HealthInsuranceName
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

