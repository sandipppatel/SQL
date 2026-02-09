CREATE TABLE [dbo].[VmsXmlTxnRequirementTxn] (
    [VmsXmlTxnRequirementTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [VmsXmlTxnID]               INT              NOT NULL,
    [RequirementID]             INT              NOT NULL,
    [IDValue]                   VARCHAR (20)     NOT NULL,
    [LastUpdateDate]            DATETIME         NULL,
    [JAI]                       DECIMAL (8, 2)   NULL,
    [LAI]                       DECIMAL (8, 2)   NULL,
    [ScoreUrl]                  VARCHAR (255)    NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VmsXmlTxnRequirementTxn] PRIMARY KEY CLUSTERED ([VmsXmlTxnRequirementTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_VmsXmlTxnRequirementTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_VmsXmlTxnRequirementTxn_VmsXmlTxn] FOREIGN KEY ([VmsXmlTxnID]) REFERENCES [dbo].[VmsXmlTxn] ([VmsXmlTxnID])
);


GO

