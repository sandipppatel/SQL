

CREATE PROCEDURE [Beta_usp_GetAll_KPIConfigMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 26-AUG-2019
-- Description	: Get All Record of dbo.KpiConfigMaster
--Parameters	: Exec [Beta_usp_GetAll_KPIConfigMaster] 
-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'UserName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@KPIReportType TinyInt = 1
	,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM KpiConfigMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize
				
		;With CTE AS (
						SELECT 	AccountManager
									,UM.DisplayUserName AS UserName
									,[Year]			
									,COUNT(0) over() AS TotalCount
								FROM KpiConfigMaster KPI With(NoLock) 
								INNER JOIN UserMaster UM With(NoLock) ON um.UserID = KPI.AccountManager	
								WHERE (((@SearchString <> ''
											AND @SearchString IS NOT NULL
											)
										AND UM.DisplayUserName LIKE '%' + @SearchString + '%'
										)
									OR ((@SearchString IS NULL
											OR @SearchString = ''
											)
										AND (1 = 1)
										))	
										AND KPIReportType = @KPIReportType
										AND KPI.CompanyID = @CompanyID
								Group By  AccountManager,UM.DisplayUserName , [Year]
								)

						Select AccountManager
								,UserName
								,[Year]
								,TotalCount
						From CTE

				ORDER BY CASE 
							WHEN @OrderBy = 'UserName'
								AND @SortBy = 0
								THEN UserName
							END ASC
						,CASE 
							WHEN @OrderBy = 'UserName'
								AND @SortBy = 1
								THEN UserName
							END DESC
						,CASE 
							WHEN @OrderBy = 'Year'
								AND @SortBy = 0
								THEN [Year]
							END ASC
						,CASE 
							WHEN @OrderBy = 'Year'
								AND @SortBy = 1
								THEN [Year]
							END DESC
		
		Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

