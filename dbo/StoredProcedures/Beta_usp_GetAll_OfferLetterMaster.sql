

CREATE PROCEDURE [Beta_usp_GetAll_OfferLetterMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.OfferLetterMaster
	--Parameters	: Exec [Usp_GetAll_OfferLetterMaster] 
	-- =============================================
/*
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.                        UpdatedDate                    UpdatedBy                     Description
1.							 08 Nov 2023					Shailesh Desai				  Taking Offer Letter for US Country

*/
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'OfferLetterName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM OfferLetterMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT olm.OfferLetterID
			  ,olm.OfferLetterName
			  ,olm.OfferLetterNote
			  ,olm.CompanyID
			  ,olm.IsActive
			  ,olm.OfferLetterTypeID
			  ,oft.OfferLetterTypeText
			  ,cm.CompanyName
			  ,COUNT(0) OVER () AS TotalCount
		FROM OfferLetterMaster olm WITH (NOLOCK)
			 Inner join OfferLetterType oft WITH (NOLOCK) on oft.OfferLetterTypeID=olm.OfferLetterTypeID 
			 Inner join CompanyMaster cm WITH (NOLOCK) on cm.CompanyID=olm.CompanyID 
		WHERE olm.CompanyID=@CompanyID AND CountryID = 1
		AND((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL)
					
				AND olm.OfferLetterName LIKE '%' + @SearchString + '%'
			)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'OfferLetterID'
					AND @SortBy = 0
					THEN olm.OfferLetterID
				END ASC
			,CASE 
				WHEN @OrderBy = 'OfferLetterID'
					AND @SortBy = 1
					THEN olm.OfferLetterID
				END DESC
			,CASE 
				WHEN @OrderBy = 'OfferLetterName'
					AND @SortBy = 0
					THEN olm.OfferLetterName
				END ASC
			,CASE 
				WHEN @OrderBy = 'OfferLetterName'
					AND @SortBy = 1
					THEN olm.OfferLetterName
				END DESC
			,CASE 
				WHEN @OrderBy = 'OfferLetterNote'
					AND @SortBy = 0
					THEN olm.OfferLetterNote
				END ASC
			,CASE 
				WHEN @OrderBy = 'OfferLetterNote'
					AND @SortBy = 1
					THEN olm.OfferLetterNote
				END DESC
			,CASE 
				WHEN @OrderBy = 'CompanyName'
					AND @SortBy = 0
					THEN cm.CompanyName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CompanyName'
					AND @SortBy = 1
					THEN cm.CompanyName
				END DESC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 0
					THEN olm.IsActive
				END ASC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 1
					THEN olm.IsActive
				END DESC
			,CASE 
				WHEN @OrderBy = 'OfferLetterTypeText'
					AND @SortBy = 0
					THEN oft.OfferLetterTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'OfferLetterTypeText'
					AND @SortBy = 1
					THEN oft.OfferLetterTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

