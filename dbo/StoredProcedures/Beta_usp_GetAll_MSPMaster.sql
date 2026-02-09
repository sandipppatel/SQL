


CREATE PROCEDURE [Beta_usp_GetAll_MSPMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 11-Oct-2018
-- Description	: Get All MSP Master List
-- =============================================
 
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'MSPName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM MSPMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT MSPMasterID,MSPName ,COUNT(0) over() AS TotalCount
		FROM MSPMaster
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND MSPName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
				ORDER BY CASE 
				WHEN @OrderBy = 'MSPName'
					AND @SortBy = 0
					THEN MSPName
				END ASC
			,CASE 
				WHEN @OrderBy = 'MSPName'
					AND @SortBy = 1
					THEN MSPName
				END DESC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

