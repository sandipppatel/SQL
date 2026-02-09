CREATE TABLE [dbo].[CandidateContactTxn] (
    [CandidateContactTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [AddressID]             INT              NOT NULL,
    [CandidateID]           INT              NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_CandidateContactTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateContactTxn] PRIMARY KEY CLUSTERED ([CandidateContactTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateContactTxn_CandidateMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_CandidateContactTxn_CandidateMaster1] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateContactTxn_AddressID]
    ON [dbo].[CandidateContactTxn]([AddressID] ASC)
    INCLUDE([CandidateID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateContactTxn_CandidateID]
    ON [dbo].[CandidateContactTxn]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_CompanyID]
    ON [dbo].[CandidateContactTxn]([CompanyID] ASC, [CandidateID] ASC)
    INCLUDE([AddressID]) WITH (FILLFACTOR = 95)
    ON [Index];


GO

