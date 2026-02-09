

CREATE PROCEDURE [Beta_usp_Get_PerformanceParameter]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: PerformanceParameter for individual PerformanceID
	--Parameters	: Exec [Usp_Get_PerformanceParameter] @PerformanceID=1
	-- =============================================
	@PerformanceID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT PerformanceID
			,SubmissionPerday
			,InterviewPerMonth
			,HiresPerMonth
			,CallsPerDay
			,ResourceWorked
		FROM PerformanceParameter WITH (NOLOCK)
		WHERE PerformanceID = @PerformanceID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

