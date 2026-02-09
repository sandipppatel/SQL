CREATE TABLE [dbo].[RequirementUpdateClient] (
    [RequirementUpdateClientID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementUpdateClientText] VARCHAR (MAX)    NOT NULL,
    [RequirementID]               INT              NOT NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_RequirementUpdateClient_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [FileDocument]                VARBINARY (MAX)  NULL,
    [FileType]                    VARCHAR (255)    NULL,
    [FileExtension]               VARCHAR (10)     NULL,
    [FileName]                    VARCHAR (300)    NULL,
    [CreatedBy]                   INT              NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [RequirementUpdateClient_createdDate] DEFAULT (getdate()) NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementUpdateClient] PRIMARY KEY CLUSTERED ([RequirementUpdateClientID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementUpdateClient_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementUpdateClient_RequirementID]
    ON [dbo].[RequirementUpdateClient]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

