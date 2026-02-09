CREATE TABLE [dbo].[TempCostPerHireConfig] (
    [CostPerHireID]     INT              NOT NULL,
    [CostPerHireTypeID] INT              NULL,
    [Year]              INT              NOT NULL,
    [PeriodTypeID]      TINYINT          NOT NULL,
    [Amount]            NUMERIC (12, 2)  NOT NULL,
    [Comment]           NVARCHAR (MAX)   NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [CompanyID]         TINYINT          NOT NULL,
    [CostTypeID]        INT              NULL,
    [Month]             INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL
);


GO

