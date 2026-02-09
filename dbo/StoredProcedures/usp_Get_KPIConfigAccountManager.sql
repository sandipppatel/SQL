
CREATE PROCEDURE [usp_Get_KPIConfigAccountManager]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 12-12-2017
	-- Description	: KPIConfig for individual AccountManager
	--Parameters	: Exec [usp_Get_KPIConfigAccountManager] 3,2017
	-- =============================================
	@AccountManager INT = 0
	,@Year varchar(10) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		Select Distinct AccountManager
				,[Year]
				,KPIReportType
		 From KpiConfigMaster WITH (NOLOCK)
		 WHERE AccountManager = @AccountManager 
				AND [Year] = @Year
		

		Select KPI.KpiLableID
		,PeriodTypeID
		,CalculateType
		,CalculationVal
		,KLM.KpiLableText
		,kpi.KPIReportType
		 From KpiConfigMaster KPI WITH (NOLOCK)
		 Inner Join KpiLableMaster KLM  WITH (NOLOCK) ON KLM.KpiLableID = KPI.KpiLableID
		 WHERE AccountManager = @AccountManager 
				AND [Year] = @Year

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

