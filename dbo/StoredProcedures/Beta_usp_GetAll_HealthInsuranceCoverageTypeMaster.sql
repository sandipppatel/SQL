
CREATE PROCEDURE [Beta_usp_GetAll_HealthInsuranceCoverageTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.HealthInsuranceCoverageType
	--Parameters	: Exec [Usp_GetAll_HealthInsuranceCoverageTypeMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'TypeOfCoverage'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ActionMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT HealthInsuranceCoverageTypeID
			,TypeOfCoverage
			,CreatedBy
			,CreatedDate
			,ModifiedBy
			,ModifiedDate
			,COUNT(0) over() AS TotalCount
		FROM HealthInsuranceCoverageType
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND TypeOfCoverage LIKE '%' + @SearchString + '%'
			
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'HealthInsuranceCoverageTypeID'
					AND @SortBy = 0
					THEN HealthInsuranceCoverageTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'HealthInsuranceCoverageTypeID'
					AND @SortBy = 1
					THEN HealthInsuranceCoverageTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'TypeOfCoverage'
					AND @SortBy = 0
					THEN TypeOfCoverage
				END ASC
			,CASE 
				WHEN @OrderBy = 'TypeOfCoverage'
					AND @SortBy = 1
					THEN TypeOfCoverage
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

