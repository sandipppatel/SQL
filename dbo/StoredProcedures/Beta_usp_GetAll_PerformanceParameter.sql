

CREATE PROCEDURE [Beta_usp_GetAll_PerformanceParameter]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Get All Record of dbo.PerformanceParameter
	--Parameters	: Exec [Usp_GetAll_PerformanceParameter] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM PerformanceParameter WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT PerformanceID
			,SubmissionPerday
			,InterviewPerMonth
			,HiresPerMonth
			,CallsPerDay
			,ResourceWorked
			,COUNT(0) OVER () AS TotalCount
		FROM PerformanceParameter WITH (NOLOCK)
		order by PerformanceID desc
		 Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

