CREATE TABLE [dbo].[CostPerHireConfig] (
    [CostPerHireID]     INT              IDENTITY (1, 1) NOT NULL,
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
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CostPerHireConfig] PRIMARY KEY CLUSTERED ([CostPerHireID] ASC) WITH (FILLFACTOR = 90)
);


GO

