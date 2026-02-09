

CREATE PROCEDURE [Beta_Usp_IU_AMKpiConfigMaster]
-- =============================================
-- Author		: SHAILESH DESAI
-- Create date	: 26/AUG/2019
-- Description	: Insert or update AMKpiConfigMaster for individual 
/*
	Parameters	: Exec [BETA_Usp_IU_AMKpiConfigMaster] 1,N'High'
*/
-- =============================================
           @AccountManager int = 0
           ,@Year int = 0
           ,@CreatedOrModifiedBy int = 0
		 ,@KPIReportType TINYINT = 1
		 ,@KPIConfigTvp  AMKpiConfigType readonly 
		 ,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		BEGIN TRANSACTION 
			IF ( EXISTS (
						SELECT 1 
						FROM @KPIConfigTvp 
						)
					)
			BEGIN
				--IF NOT EXISTS (SELECT 1 FROM KpiConfigMaster WITH(NOLOCK) WHERE AccountManager = @AccountManager AND [Year] = @Year)
				--    BEGIN
					   INSERT INTO [dbo].[KpiConfigMaster]
							    ([KpiLableID]
							    ,[PeriodTypeID]
							    ,[CalculateType]
							    ,[CalculationVal]
							    ,[AccountManager]
							    ,[Year]
							    ,[CreatedBy]
							    ,[CreatedDate]
							    ,MonthlyValue
								,CompanyID
							    ,KPIReportType
							    )
						SELECT [KpiLableID]
							    ,[PeriodTypeID]
							    ,[CalculateType]
							    ,[CalculationVal]
							    ,@AccountManager 
							    ,@Year 
							    ,@CreatedOrModifiedBy
							    ,GETDATE()
							    ,CASE WHEN KpiLableID IN(1,10)  THEN 
									CASE WHEN  [PeriodTypeID] = 1 then [CalculationVal]
										WHEN  [PeriodTypeID] = 2 then Convert(decimal(12,2) , [CalculationVal] / 3)
										WHEN  [PeriodTypeID] = 3 then Convert(decimal(12,2) , [CalculationVal] / 12)
									END 
								  ELSE
										[CalculationVal]
								  END
								  ,@CompanyID
								  ,@KPIReportType 
							    FROM @KPIConfigTvp  d
									where d.KpiLableID not in (select KpiLableID FROM  KpiConfigMaster kpi WITH(NOLOCK)
										WHERE kpi.AccountManager=@AccountManager
										and kpi.[Year]=@Year)
										
								SET @ID = 1
				--	END
				--ELSE
				--    BEGIN
					   UPDATE [dbo].[KpiConfigMaster] SET
							    [CalculateType] = KPI.[CalculateType]
							    ,[PeriodTypeID] = KPI.[PeriodTypeID]
							    ,[CalculationVal] = KPI.[CalculationVal]
							    ,ModifiedBy = @CreatedOrModifiedBy
							    ,ModifiedDate = GETDATE()
							    ,MonthlyValue = CASE WHEN KPI.KpiLableID IN(1,10) THEN 
													CASE WHEN  KPI.[PeriodTypeID] = 1 then KPI.[CalculationVal]
													WHEN  KPI.[PeriodTypeID] = 2 then Convert(decimal(12,2) , KPI.[CalculationVal] / 3)
													WHEN  KPI.[PeriodTypeID] = 3 then Convert(decimal(12,2) , KPI.[CalculationVal] / 12)
													END
												ELSE
													KPI.[CalculationVal]
												END
								,KPIReportType = @KPIReportType
								,CompanyID	= @CompanyID			  
						  FROM @KPIConfigTvp KPI WHERE [KpiConfigMaster].[KpiLableID] = KPI.KpiLableID 
						  AND [KpiConfigMaster].AccountManager = @AccountManager AND [KpiConfigMaster].[Year] = @Year
						  AND CompanyID = @CompanyID

						SET @ID = 1
			--	    END 
			END
	 Select @ID
		  COMMIT TRANSACTION
	END TRY

	BEGIN CATCH
	   IF @@TRANCOUNT > 0 
		  ROLLBACK TRANSACTION
	   EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

