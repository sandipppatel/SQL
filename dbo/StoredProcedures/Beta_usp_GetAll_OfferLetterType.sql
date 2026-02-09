

CREATE PROCEDURE [Beta_usp_GetAll_OfferLetterType]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.OfferLetterType
	--Parameters	: Exec [Usp_GetAll_OfferLetterType] 1, 0, 'Pur', 'OfferLetterTypeText', 0
	-- Select * from OfferLetterType
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'OfferLetterTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM OfferLetterType WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT OfferLetterTypeID
			,OfferLetterTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM OfferLetterType WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND OfferLetterTypeText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'OfferLetterTypeID'
					AND @SortBy = 0
					THEN OfferLetterTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'OfferLetterTypeID'
					AND @SortBy = 1
					THEN OfferLetterTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'OfferLetterTypeText'
					AND @SortBy = 0
					THEN OfferLetterTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'OfferLetterTypeText'
					AND @SortBy = 1
					THEN OfferLetterTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

