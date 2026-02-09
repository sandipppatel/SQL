CREATE TABLE [dbo].[CostTypeMaster] (
    [CostTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [CostType]   VARCHAR (50)     NOT NULL,
    [CompanyID]  TINYINT          NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CostTypeMaster] PRIMARY KEY CLUSTERED ([CostTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

