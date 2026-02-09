CREATE TABLE [dbo].[CandidateJobCollectionTxn] (
    [CandidateJobCollectionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                 INT              NOT NULL,
    [CompanyName]                 VARCHAR (250)    NULL,
    [JobTitle]                    VARCHAR (250)    NOT NULL,
    [Source]                      VARCHAR (100)    NULL,
    [Location]                    VARCHAR (200)    NULL,
    [ZipCode]                     VARCHAR (200)    NULL,
    [Description]                 VARCHAR (MAX)    NULL,
    [URL]                         VARCHAR (500)    NULL,
    [IsExpired]                   BIT              NOT NULL,
    [ExpirationDate]              DATETIME         NULL,
    [IsJobCreatedByCandidate]     BIT              NOT NULL,
    [LinkedAuditLogID]            INT              NULL,
    [IsActive]                    BIT              NOT NULL,
    [CreatedDate]                 DATETIME         NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [ModifiedDate]                DATETIME         NULL,
    [ModifedBy]                   INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    [JobCollectionID]             INT              NULL,
    CONSTRAINT [PK_CandidateJobCollectionTxn] PRIMARY KEY CLUSTERED ([CandidateJobCollectionTxnID] ASC) WITH (FILLFACTOR = 95),
    CONSTRAINT [FK_CandidateJobCollectionTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

