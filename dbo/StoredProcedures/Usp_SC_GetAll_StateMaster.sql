
CREATE PROCEDURE[Usp_SC_GetAll_StateMaster]
-- =============================================
-- Author		: Suchit Khunt
-- Create date	: 21-01-2016
-- Description	: Get All Record of dbo.StateMaster
-- Parameters	: Exec Usp_SC_GetAll_StateMaster
-- =============================================
-- Parameters for StateMaster table
@PageNo         INT             = 1,
@PageSize       INT             = 0,
@SearchString   VARCHAR(100)    = NULL,
@OrderBy        VARCHAR(20)     = 'StateName',
@SortBy         BIT             = 0, --Asc=0 ,desc=1 
@CountryID      INT             = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM dbo.StateMaster WITH (NOLOCK)
				WHERE ((@CountryID<>0 and CountryID=@CountryID) or (@CountryID=0 and 1=1))
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SM.StateID
			,SM.StateName
			,SM.StateShortName
			,SM.CountryID
			,CM.CountryName
			,Count(1) OVER () AS TotalCount
		FROM dbo.StateMaster SM WITH (NOLOCK)
			INNER JOIN dbo.CountryMaster CM WITH (NOLOCK) 
			ON SM.CountryID = CM.CountryID
		WHERE 		  
		(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND SM.StateName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
            AND ((@CountryID > 0 AND SM.CountryID = @CountryID) 
                OR (@CountryID = 0 AND 1 = 1))
		ORDER BY CASE 
				WHEN @OrderBy = 'StateName'
					AND @SortBy = 0
					THEN SM.StateName
				END ASC
			,CASE 
				WHEN @OrderBy = 'StateName'
					AND @SortBy = 1
					THEN SM.StateName
				END DESC
			,CASE 
				WHEN @OrderBy = 'CountryName'
					AND @SortBy = 0
					THEN CM.CountryName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CountryName'
					AND @SortBy = 1
					THEN CM.CountryName
				END DESC
			,CASE 
				WHEN @OrderBy = 'StateID'
					AND @SortBy = 0
					THEN SM.StateID
				END ASC
			,CASE 
				WHEN @OrderBy = 'StateID'
					AND @SortBy = 1
					THEN SM.StateID
				END DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

