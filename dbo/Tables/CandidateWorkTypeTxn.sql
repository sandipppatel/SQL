CREATE TABLE [dbo].[CandidateWorkTypeTxn] (
    [CandidateWorkTypeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]            INT              NOT NULL,
    [RemoteOptionTypeID]     INT              NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateWorkTypeTxn] PRIMARY KEY CLUSTERED ([CandidateWorkTypeTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateWorkTypeTxn_RemoteOptionTypeMaster] FOREIGN KEY ([RemoteOptionTypeID]) REFERENCES [dbo].[RemoteOptionTypeMaster] ([RemoteOptionTypeID])
);


GO

