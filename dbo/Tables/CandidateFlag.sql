CREATE TABLE [dbo].[CandidateFlag] (
    [CandidateFlagID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]     INT              NULL,
    [FlagID]          INT              NULL,
    [Comment]         VARCHAR (MAX)    NULL,
    [UserId]          INT              NULL,
    [CreatedDate]     DATETIME         CONSTRAINT [DF_CandidateFlag_CreatedDate] DEFAULT (getdate()) NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_CandidateFlag_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateFlag] PRIMARY KEY CLUSTERED ([CandidateFlagID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateFlag_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateFlag_FlagMaster] FOREIGN KEY ([FlagID]) REFERENCES [dbo].[FlagMaster] ([FlagID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateFlag_CandidateID]
    ON [dbo].[CandidateFlag]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateFlag_FlagID]
    ON [dbo].[CandidateFlag]([FlagID] ASC)
    INCLUDE([CandidateID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_CompanyID_FlagID]
    ON [dbo].[CandidateFlag]([CompanyID] ASC, [FlagID] ASC)
    INCLUDE([CandidateID]) WITH (FILLFACTOR = 90);


GO

