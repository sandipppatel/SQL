CREATE PROCEDURE [Beta_usp_GetAll_RoleForRiskAssesment]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 3-12-2019
	-- Description	: Get All Record of dbo.RoleMaster For RA & M 
	--Parameters	: Exec [Beta_usp_GetAll_RoleForRiskAssesment] 1,0,NULL,'RoleName',0

	-- LIve Roles :
	--5 - HR Manager
	-- 17 - HR
	-- 23 - Rangam Cares
	--26-OnBoarding
	--27 - Compliance

	-- Dev :
	--5 - HR Manager
	-- 17 - HR
	-- 23 - Rangam Cares
	--25-OnBoarding
	--26 - Compliance
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'RoleName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM RoleMaster WITH (NOLOCK)
				WHERE RoleID IN 
				(2,4,5,6,8,10,11,14,15,17,23,24,26,25,29) 
--Account Manager,Accounting, HR Manager , Operation Manager,Recruiter, Search Associate,HR , SDM,Team Leader,Trainer
--Rangam Cares ,BDM, OnBoarding , OffBoarding,Director Service Delivery
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RoleID
			,RoleName
			,COUNT(0) OVER () AS TotalCount
		FROM RoleMaster WITH (NOLOCK)
		WHERE 
		(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND RoleName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
				AND RoleID IN (2,4,5,6,8,10,11,14,15,17,23,24,26,25,29) 
				  --Account Manager,Accounting, HR Manager , Operation Manager,Recruiter, Search Associate,HR , SDM,Team Leader,Trainer
--Rangam Cares ,BDM, OnBoarding , OffBoarding,Director Service Delivery
		ORDER BY CASE 
				WHEN @OrderBy = 'RoleID'
					AND @SortBy = 0
					THEN RoleID
				END ASC
			,CASE 
				WHEN @OrderBy = 'RoleID'
					AND @SortBy = 1
					THEN RoleID
				END DESC
			,CASE 
				WHEN @OrderBy = 'RoleName'
					AND @SortBy = 0
					THEN RoleName
				END ASC
			,CASE 
				WHEN @OrderBy = 'RoleName'
					AND @SortBy = 1
					THEN RoleName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

