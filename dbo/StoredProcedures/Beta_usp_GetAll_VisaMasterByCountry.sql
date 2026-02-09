



CREATE PROCEDURE [Beta_usp_GetAll_VisaMasterByCountry]
-- =============================================
	-- Author		: Kruti tur
	-- Create date	: 02-03-2023
	-- Description	: Get All Record of dbo.VisaMaster
	-- Parameters	: Exec [Beta_usp_GetAll_VisaMasterByCountry] 60,1,1,1000,'','VisaName',1
-- =============================================
 -- Parameters for VisaMaster table
	@CountryID int = null
	,@CompanyID tinyint=1
	,@PageNo int = 1
	,@PageSize int = 0 
	,@SearchString varchar(100) = null
	,@OrderBy varchar(20) = 'VisaName'
	,@SortBy  BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM dbo.VisaMaster WITH (NOLOCK)
		END

	DECLARE @firstRecord INT
	SET @firstRecord = (@pageNo - 1) * @pageSize

 
  			SELECT 
				
  				VisaID, 
  				VisaName,
				CM.CountryName,
				vm.CountryID,
  				Count(1) Over() as TotalCount
  			FROM dbo.VisaMaster VM WITH(NOLOCK)
			INNER JOIN CountryMaster CM WITH(NOLOCK) ON CM.CountryID = VM.CountryID
			WHERE VM.CompanyID=@CompanyID AND VM.CountryID=@CountryID
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND VisaName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
				ORDER BY 
					CASE
						WHEN @OrderBy = 'VisaName' 
							AND @SortBy = 0 
							THEN VisaName
						END ASC
					,CASE 
						WHEN @OrderBy = 'VisaName' 
							AND @SortBy = 1 
							THEN VisaName
						END DESC
					,CASE 
						WHEN @OrderBy = 'VisaID' 
							AND @SortBy= 0  
							THEN VisaID
						END ASC
					,CASE 
						WHEN @OrderBy = 'VisaID' 
							AND @SortBy = 1 
							THEN VisaID
						END DESC
				OFFSET @firstRecord ROWS
				FETCH NEXT @pageSize ROWS ONLY
				OPTION (RECOMPILE);	 			
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

