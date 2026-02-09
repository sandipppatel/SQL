
CREATE PROCEDURE [Beta_usp_GetAll_HealthInsuranceMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.HealthInsurance
	--Parameters	: Exec [Beta_usp_GetAll_HealthInsuranceMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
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
			,HM.CreatedBy
			,HM.CreatedDate
			,HM.ModifiedBy
			,HM.ModifiedDate
			,COUNT(0) over() AS TotalCount
			,ITM.InsuranceName
			,ITM.InsuranceTypeID
		FROM HealthInsuranceMaster HM WITH(NOLOCK)
		Left JOIN InsuranceTypeMaster  ITM WITH (NOLOCK) ON ITM.InsuranceTypeID=HM.InsuranceTypeID
		WHERE HM.CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND HealthInsuranceName LIKE '%' + @SearchString + '%'
				
		
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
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
			,CASE 
				WHEN @OrderBy = 'InsuranceName'
					AND @SortBy = 0
					THEN HealthInsuranceName
				END ASC
			,CASE 
				WHEN @OrderBy = 'InsuranceName'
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

