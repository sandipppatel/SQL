CREATE TABLE [dbo].[RequirementPointOfContatTxn] (
    [RequirementPointOfContatTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientHiringManagerID]         INT              NULL,
    [RequirementID]                 INT              NOT NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPointOfContatTxn] PRIMARY KEY CLUSTERED ([RequirementPointOfContatTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementPointOfContatTxn_ClientHiringManagerMaster] FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    CONSTRAINT [FK_RequirementPointOfContatTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

