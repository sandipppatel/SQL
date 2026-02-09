
CREATE PROCEDURE [Beta_usp_Get_KPIConfigAccountManager]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 26-AUG-2019
	-- Description	: KPIConfig for individual AccountManager
	--Parameters	: Exec [Beta_usp_Get_KPIConfigAccountManager] 3,2017
	-- =============================================
	@AccountManager INT = 0
	,@Year varchar(10) = NULL
	,@CompanyID TINYINT=0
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
				AND CompanyID = @CompanyID
		

		Select kTxn.KpiLableID
		,PeriodTypeID
		,CalculateType
		,CalculationVal
		,KLM.KpiLableText
		,KCM.KPIReportType
		 From KpiLableMaster KLM WITH (NOLOCK)
		 left JOIN KPILabelTxn kTxn with(nolock)	
			on KLM.KpiLableID=kTxn.KpiLableID 
		 inner join UserMaster um WITH(NOLOCK) ON
			um.RoleID=kTxn.RoleID AND um.userID=@AccountManager
		 left join KpiConfigMaster KCM WITH(NOLOCK) ON
			KCM.KpiLableID=KLM.KpiLableID 
			AND AccountManager = @AccountManager
				AND [Year] = @Year
				and KCM.CompanyID = @CompanyID
		
		--Select KPI.KpiLableID
		--,PeriodTypeID
		--,CalculateType
		--,CalculationVal
		--,KLM.KpiLableText
		--,kpi.KPIReportType
		-- From KpiConfigMaster KPI WITH (NOLOCK)
		-- Inner Join KpiLableMaster KLM  WITH (NOLOCK) ON KLM.KpiLableID = KPI.KpiLableID
		-- WHERE AccountManager = @AccountManager 
		--		AND [Year] = @Year
		--		AND KPI.CompanyID = @CompanyID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

