

CREATE PROCEDURE [Beta_usp_GetAll_MailProtocolMaster]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'PayRateTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM MailProtocolMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT MailProtocolID
				,ProtocolName
			,COUNT(0) OVER () AS TotalCount
		FROM MailProtocolMaster WITH (NOLOCK)
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ProtocolName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'ProtocolName'
					AND @SortBy = 0
					THEN ProtocolName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ProtocolName'
					AND @SortBy = 1
					THEN ProtocolName
				END DESC
			,CASE 
				WHEN @OrderBy = 'MailProtocolID'
					AND @SortBy = 0
					THEN MailProtocolID
				END ASC
			,CASE 
				WHEN @OrderBy = 'MailProtocolID'
					AND @SortBy = 1
					THEN MailProtocolID
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

