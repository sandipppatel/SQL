

CREATE PROCEDURE [Beta_usp_GetAll_CompanyServerMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: Get All Record of dbo.CompanyServerMaster
	--Parameters	: Exec [Beta_usp_GetAll_CompanyServerMaster]
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = '""'
	,@OrderBy VARCHAR(50) = 'ServerName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		IF @SearchString IS NULL
			 BEGIN
				SET @SearchString = '""';
			 END;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM CompanyServerMaster WITH (NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CompanyServerID
			,ServerName
			,Port
			,CSM.MailProtocolID
			,MPM.ProtocolName
			,IsSSLRequired
			,IsActive
			,CompanyID
			,COUNT(0) OVER () AS TotalCount
		FROM CompanyServerMaster CSM WITH (NOLOCK)
			inner join MailProtocolMaster MPM WITH(NOLOCK) ON MPM.MailProtocolID=CSM.MailProtocolID
		WHERE (
				(
					@SearchString <> '""'
					AND @SearchString IS NOT NULL
					)
				AND ServerName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = '""'
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'CompanyServerID'
					AND @SortBy = 0
					THEN CompanyServerID
				END ASC
			,CASE 
				WHEN @OrderBy = 'CompanyServerID'
					AND @SortBy = 1
					THEN CompanyServerID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ServerName'
					AND @SortBy = 0
					THEN ServerName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ServerName'
					AND @SortBy = 1
					THEN ServerName
				END DESC
			,CASE 
				WHEN @OrderBy = 'Port'
					AND @SortBy = 0
					THEN Port
				END ASC
			,CASE 
				WHEN @OrderBy = 'Port'
					AND @SortBy = 1
					THEN Port
				END DESC
			,CASE 
				WHEN @OrderBy = 'IsSSLRequired'
					AND @SortBy = 0
					THEN IsSSLRequired
				END ASC
			,CASE 
				WHEN @OrderBy = 'IsSSLRequired'
					AND @SortBy = 1
					THEN IsSSLRequired
				END DESC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 0
					THEN IsActive
				END ASC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 1
					THEN IsActive
				END DESC
			,CASE 
				WHEN @OrderBy = 'CompanyID'
					AND @SortBy = 0
					THEN CompanyID
				END ASC
			,CASE 
				WHEN @OrderBy = 'CompanyID'
					AND @SortBy = 1
					THEN CompanyID
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

