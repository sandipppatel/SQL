CREATE TABLE [dbo].[ClientSkillTxn] (
    [ClientSkillTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SkillID]          INT              NOT NULL,
    [ClientID]         INT              NOT NULL,
    [CompanyID]        TINYINT          NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientSkillTxn] PRIMARY KEY CLUSTERED ([ClientSkillTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientSkillTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientSkillTxn_SkillMaster] FOREIGN KEY ([SkillID]) REFERENCES [dbo].[SkillMaster] ([SkillID])
);


GO

