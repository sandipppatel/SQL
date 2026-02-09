CREATE TABLE [dbo].[CostPerHireType] (
    [CostPerHireTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [CostPerHireTypeText] VARCHAR (250)    NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [CostTypeID]          INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CostPerHireType] PRIMARY KEY CLUSTERED ([CostPerHireTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

