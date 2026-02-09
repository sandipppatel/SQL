CREATE TABLE [dbo].[MonthlyCostPerHired] (
    [ID]                        INT              IDENTITY (1, 1) NOT NULL,
    [Year]                      INT              NULL,
    [MONTH]                     INT              NULL,
    [ClientID]                  INT              NULL,
    [HiredCnt]                  INT              NULL,
    [TotalMonthlyCost]          DECIMAL (8, 2)   NULL,
    [TotalMonthlyResources]     INT              NULL,
    [ClientResources]           INT              NULL,
    [ClientResourcesSalary_USD] DECIMAL (8, 2)   NULL,
    [PerResourceCost]           DECIMAL (8, 2)   NULL,
    [ClientCost]                DECIMAL (8, 2)   NULL,
    [ClientCostPerHired]        DECIMAL (8, 2)   NULL,
    [DT]                        DATETIME         NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MonthlyCostPerHired] PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

