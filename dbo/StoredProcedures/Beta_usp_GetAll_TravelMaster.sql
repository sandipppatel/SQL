


CREATE PROCEDURE [Beta_usp_GetAll_TravelMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.TravelMaster
	-- Parameters	: Exec [usp_GetAll_TravelMaster] 1,0,'25','WillingToTravelText',0
-- =============================================
 -- Parameters for TravelMaster table
	@CompanyID tinyint=1
	,@PageNo int = 1
	,@PageSize int = 0 
	,@SearchString varchar(200) = null
	,@OrderBy varchar(20) = 'WillingToTravelText'
	,@SortBy  BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM dbo.TravelMaster WITH (NOLOCK)
		END

	DECLARE @firstRecord INT
	SET @firstRecord = (@pageNo - 1) * @pageSize

 
  			SELECT 
  				TravelID, 
  				WillingToTravelText,
  				count(1) Over() as TotalCount
  			FROM dbo.TravelMaster WITH(NOLOCK)
			WHERE CompanyID=@CompanyID 
		AND ( (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND WillingToTravelText LIKE '%' + @SearchString + '%'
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
						WHEN @OrderBy = 'WillingToTravelText' 
							AND @SortBy = 0 
							THEN WillingToTravelText
						END ASC
					,CASE 
						WHEN @OrderBy = 'WillingToTravelText' 
							AND @SortBy = 1 
							THEN WillingToTravelText
						END DESC
					,CASE 
						WHEN @OrderBy = 'TravelID' 
							AND @SortBy= 0  
							THEN TravelID
						END ASC
					,CASE 
						WHEN @OrderBy = 'TravelID' 
							AND @SortBy = 1 
							THEN TravelID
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

