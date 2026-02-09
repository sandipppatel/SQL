CREATE TABLE [dbo].[RequirementBelongItemTxn] (
    [RequirementBelongItemTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]              INT              NULL,
    [KeyText]                    VARCHAR (50)     NULL,
    [KeyValue]                   VARCHAR (500)    NULL,
    [CreatedBy]                  INT              NULL,
    [CreatedDate]                DATETIME         NULL,
    [CompanyID]                  TINYINT          NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementBelongItemTxn] PRIMARY KEY CLUSTERED ([RequirementBelongItemTxnID] ASC) WITH (FILLFACTOR = 85)
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID_CompanyID]
    ON [dbo].[RequirementBelongItemTxn]([RequirementID] ASC, [CompanyID] ASC)
    INCLUDE([KeyText]) WITH (FILLFACTOR = 85);


GO

