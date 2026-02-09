

CREATE PROCEDURE [Usp_IU_AMKpiConfigMaster]
-- =============================================
-- Author		: Sandip Patel.
-- Create date	: 12/12/2017
-- Description	: Insert or update AMKpiConfigMaster for individual 
/*
	Parameters	: Exec [Usp_IU_AMKpiConfigMaster] 1,N'High'
*/
-- =============================================
           @AccountManager int = 0
           ,@Year int = 0
           ,@CreatedOrModifiedBy int = 0
		 ,@KPIReportType TINYINT = 1
		 ,@KPIConfigTvp  AMKpiConfigType readonly 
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
				IF NOT EXISTS (SELECT 1 FROM KpiConfigMaster WITH(NOLOCK) WHERE AccountManager = @AccountManager AND [Year] = @Year)
				    BEGIN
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
							    ,CASE WHEN KpiLableID = 1 THEN 
									CASE WHEN  [PeriodTypeID] = 1 then [CalculationVal]
										WHEN  [PeriodTypeID] = 2 then Convert(decimal(12,2) , [CalculationVal] / 3)
										WHEN  [PeriodTypeID] = 3 then Convert(decimal(12,2) , [CalculationVal] / 12)
									END 
								  ELSE
										[CalculationVal]
								  END
								  ,@KPIReportType 
							    FROM @KPIConfigTvp  
								SET @ID = 1
					END
				ELSE
				    BEGIN
					   UPDATE [dbo].[KpiConfigMaster] SET
							    [CalculateType] = KPI.[CalculateType]
							    ,[PeriodTypeID] = KPI.[PeriodTypeID]
							    ,[CalculationVal] = KPI.[CalculationVal]
							    ,ModifiedBy = @CreatedOrModifiedBy
							    ,ModifiedDate = GETDATE()
							    ,MonthlyValue = CASE WHEN KPI.KpiLableID = 1 THEN 
													CASE WHEN  KPI.[PeriodTypeID] = 1 then KPI.[CalculationVal]
													WHEN  KPI.[PeriodTypeID] = 2 then Convert(decimal(12,2) , KPI.[CalculationVal] / 3)
													WHEN  KPI.[PeriodTypeID] = 3 then Convert(decimal(12,2) , KPI.[CalculationVal] / 12)
													END
												ELSE
													KPI.[CalculationVal]
												END
								,KPIReportType = @KPIReportType				  
						  FROM @KPIConfigTvp KPI WHERE [KpiConfigMaster].[KpiLableID] = KPI.KpiLableID
						  AND [KpiConfigMaster].AccountManager = @AccountManager AND [KpiConfigMaster].[Year] = @Year

						SET @ID = 1
				    END 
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

