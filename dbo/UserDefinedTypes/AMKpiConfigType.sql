CREATE TYPE [dbo].[AMKpiConfigType] AS TABLE (
    [KpiLableID]     INT             NULL,
    [PeriodTypeID]   INT             NULL,
    [CalculateType]  BIT             NULL,
    [CalculationVal] NUMERIC (12, 2) NULL);


GO

