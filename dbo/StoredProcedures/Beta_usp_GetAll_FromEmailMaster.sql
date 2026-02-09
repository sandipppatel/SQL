

CREATE PROCEDURE [Beta_usp_GetAll_FromEmailMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 27-01-2016
	-- Description	: Get All Record of dbo.FromEmailMaster
	--Parameters	: Exec [Usp_GetAll_FromEmailMaster] 
	
	--Updated By	: Haresh Kyada
	--Date			: 03/15/2022
	--DESC			: IsClientEmail=0 into where condition 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'Email'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF(@CompanyID=0)
			BEGIN
				SET @CompanyID=NULL
			END
		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM FromEmailMaster WITH (NOLOCK) WHERE CompanyID=isnull(@CompanyID,CompanyID)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT FM.FromEmailID
			  ,FM.Email
			  ,FM.UserName
			  ,FM.Password
			  ,FM.IsActive
			  ,FM.UserID
			  ,FM.ClientAccountTypeID
			  ,CAT.ClientAccountName
			  ,FM.CompanyServerID
			  ,CSM.ServerName
			  ,CM.CompanyName
			  ,COUNT(0) OVER () AS TotalCount
		FROM FromEmailMaster FM WITH (NOLOCK)
		INNER JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID=FM.ClientAccountTypeID
		INNER JOIN CompanyServerMaster CSM WITH (NOLOCK) ON CSM.CompanyServerID=FM.CompanyServerID
		INNER JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=CSM.CompanyID
		WHERE IsClientEmail=0
		AND FM.CompanyID=isnull(@CompanyID,FM.CompanyID) AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND FM.Email LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'FromEmailID'
					AND @SortBy = 0
					THEN FM.FromEmailID
				END ASC
			,CASE 
				WHEN @OrderBy = 'FromEmailID'
					AND @SortBy = 1
					THEN FM.FromEmailID
				END DESC
			,CASE 
				WHEN @OrderBy = 'Email'
					AND @SortBy = 0
					THEN FM.Email
				END ASC
			,CASE 
				WHEN @OrderBy = 'Email'
					AND @SortBy = 1
					THEN FM.Email
				END DESC
			,CASE 
				WHEN @OrderBy = 'UserName'
					AND @SortBy = 0
					THEN FM.UserName
				END ASC
			,CASE 
				WHEN @OrderBy = 'UserName'
					AND @SortBy = 1
					THEN FM.UserName
				END DESC
			,CASE 
				WHEN @OrderBy = 'ServerName'
					AND @SortBy = 0
					THEN CSM.ServerName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ServerName'
					AND @SortBy = 1
					THEN CSM.ServerName
				END DESC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 0
					THEN FM.IsActive
				END ASC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 1
					THEN FM.IsActive
				END DESC
			,CASE 
				WHEN @OrderBy = 'UserID'
					AND @SortBy = 0
					THEN UserID
				END ASC
			,CASE 
				WHEN @OrderBy = 'UserID'
					AND @SortBy = 1
					THEN UserID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ClientAccountName'
					AND @SortBy = 0
					THEN CAT.ClientAccountName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientAccountName'
					AND @SortBy = 1
					THEN CAT.ClientAccountName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

