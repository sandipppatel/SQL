CREATE PROCEDURE [Beta_usp_GetAll_FlagMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.FlagMaster
	--Parameters	: Exec [Beta_usp_GetAll_FlagMaster]  1,1,20,null,1,null,0

	--Updated : Sweta Rana
	--Date : 21-2-2019
	--Change : Flag 'SunshineAct Applicable' must not be displayed or selected
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@RoleID INT=0
	,@OrderBy VARCHAR(50) = 'FlagName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM FlagMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT FlagID
			,FlagName
			,COUNT(0) OVER () AS TotalCount
		FROM FlagMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((@RoleID=0 AND FlagID <> 20 AND FlagID <> 22) ------ Exclude it, flage ID 20 is used for RTN App)  -- Exclude Flag 22 , It is for Sunshine 
			OR (@RoleID IN(8,10) AND FlagID IN(10,4,5,9,17,18,19,21)) -- role id for TR-7 and SA-8 then search flag in Candidate Search
			OR (@RoleID NOT IN(8,10) AND FlagID IN(10,4,5,8,9,11,17,18,19,21)))-- role not in TR and SA then search flag in Candidate Search
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND FlagName LIKE '%' + @SearchString + '%'

			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'FlagID'
					AND @SortBy = 0
					THEN FlagID
				END ASC
			,CASE 
				WHEN @OrderBy = 'FlagID'
					AND @SortBy = 1
					THEN FlagID
				END DESC
			,CASE 
				WHEN @OrderBy = 'FlagName'
					AND @SortBy = 0
					THEN FlagName
				END ASC
			,CASE 
				WHEN @OrderBy = 'FlagName'
					AND @SortBy = 1
					THEN FlagName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

