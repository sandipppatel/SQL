CREATE TABLE [dbo].[CandidateNotRehireableTxn] (
    [CandidateNotRehireableTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateNotRehireableID]    INT              NOT NULL,
    [ClientID]                    INT              NOT NULL,
    [NotRehireableDate]           DATETIME         NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_CandidateNotRehireableTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [pk_CandidateNotRehireableTxn] PRIMARY KEY CLUSTERED ([CandidateNotRehireableTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateNotRehireableTxn_CandidateNotRehireable] FOREIGN KEY ([CandidateNotRehireableID]) REFERENCES [dbo].[CandidateNotRehireable] ([CandidateNotRehireableID]),
    CONSTRAINT [FK_CandidateNotRehireableTxn_Clientmaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

