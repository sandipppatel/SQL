
CREATE PROCEDURE [Beta_usp_GetAll_InsurancePlan]
	-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 21-12-2020
-- Description	: Get All Record of dbo.InsurancePlan
--Parameters	: Exec [Beta_usp_GetAll_InsurancePlan] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'InsuranceTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM InsurancePlan
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
	;with tmp as (select 
		MAX(InsurancePlanID) as InsurancePlanID
		FROM InsurancePlan IP WITH(NOLOCK) 
		INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
		INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
		WHERE IP.CompanyID = 1				
		
		GROUP BY IP.InsuranceTypeID,ITM.InsuranceName,HIM.HealthInsuranceID,HIM.HealthInsuranceName,IP.Year,IP.ConsultantType
		,IP.EmploymentType 
		)
			

		SELECT 
		ip.InsurancePlanID
		,IP.InsuranceTypeID
		,ITM.InsuranceName
		,HIM.HealthInsuranceID
		,HIM.HealthInsuranceName
		,IP.Year
		,ISNULL(IP.ConsultantType,0) as ConsultantType
		,ISNULL(IP.EmploymentType,0) as EmploymentType
		,COUNT(0) over() AS TotalCount
		FROM tmp ss
		inner join InsurancePlan IP WITH(NOLOCK) on IP.InsurancePlanID=ss.InsurancePlanID
		INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
		INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
		WHERE IP.CompanyID = @CompanyID				
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND HIM.HealthInsuranceName LIKE '%' + @SearchString + '%'				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		--GROUP BY IP.InsuranceTypeID,ITM.InsuranceName,HIM.HealthInsuranceID,HIM.HealthInsuranceName,IP.Year,IP.ConsultantType
		--,IP.EmploymentType 
		ORDER BY year desc,ConsultantType ASC,HealthInsuranceName asc,
			 CASE 
				WHEN @OrderBy = 'InsuranceTypeText'
					AND @SortBy = 0
					THEN HIM.HealthInsuranceName
				END ASC
			,CASE 
				WHEN @OrderBy = 'InsuranceTypeText'
					AND @SortBy = 1
					THEN HIM.HealthInsuranceName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

