

CREATE PROCEDURE [Usp_GetAll_EmploymentHealthInsurance]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 03-28-2017
	-- Description	: Get Employment Health Insurance for all Employees
	--Parameters	:  
	-- =============================================
	   @PageNo INT = 1
	   ,@PageSize INT = 0
	   ,@SearchString VARCHAR(100) = NULL
	   ,@OrderBy VARCHAR(50) = 'Comments'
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



    SELECT EHI.[EmploymentHealthInsuranceID]
		,EHI.[EmploymentOATXNID]
		,EHI.[HealthInsuranceID]
		,EHI.[IsInsured] As IsInsuredHI
		,EHI.[HealthInsuranceCoverageTypeID]
		,EHI.[StartDate]
		,EHI.[EndDate]
		,COM.[Comments]
		,MEM.[MembershipID]
		,EHI.[CreatedBy]
		,EHI.[CreatedDate]
		,EHI.[ModifiedBy]
		,EHI.[ModifiedDate]
	 FROM [dbo].[EmploymentHealthInsurance] as EHI WITH (NOLOCK)
				LEFT JOIN EmploymentHealthInsuranceComment as COM WITH(NOLOCK) ON com.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
				LEFT JOIN EmploymentHealthInsuranceMembership as MEM WITH(NOLOCK) ON MEM.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
	WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND com.Comments LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'EmploymentHealthInsuranceID'
					AND @SortBy = 0
					THEN EHI.EmploymentHealthInsuranceID
				END ASC
			,CASE 
				WHEN @OrderBy = 'EmploymentHealthInsuranceID'
					AND @SortBy = 1
					THEN EHI.EmploymentHealthInsuranceID
				END DESC
			,CASE 
				WHEN @OrderBy = 'Comments'
					AND @SortBy = 0
					THEN Comments
				END ASC
			,CASE 
				WHEN @OrderBy = 'Comments'
					AND @SortBy = 1
					THEN Comments
				END DESC
			 ,CASE 
				WHEN @OrderBy = 'MembershipID'
					AND @SortBy = 0
					THEN Comments
				END ASC
			,CASE 
				WHEN @OrderBy = 'MembershipID'
					AND @SortBy = 1
					THEN Comments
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

