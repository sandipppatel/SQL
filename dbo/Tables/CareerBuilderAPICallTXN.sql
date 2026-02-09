CREATE TABLE [dbo].[CareerBuilderAPICallTXN] (
    [ID]                     INT              IDENTITY (1, 1) NOT NULL,
    [CareerBuilderAccountID] INT              NULL,
    [RequestDate]            DATETIME         NULL,
    [ResponceCode]           VARCHAR (250)    NULL,
    [UserID]                 INT              NULL,
    [IsClickUsed]            BIT              DEFAULT ((0)) NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CareerBuilderAPICallTXN] PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequestDate]
    ON [dbo].[CareerBuilderAPICallTXN]([RequestDate] ASC)
    INCLUDE([CareerBuilderAccountID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_IsClickUsed]
    ON [dbo].[CareerBuilderAPICallTXN]([IsClickUsed] ASC)
    INCLUDE([RequestDate], [UserID]) WITH (FILLFACTOR = 85);


GO

