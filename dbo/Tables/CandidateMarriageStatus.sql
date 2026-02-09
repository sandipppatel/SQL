CREATE TABLE [dbo].[CandidateMarriageStatus] (
    [CandidateMarriageStatusID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MarriageStatusTypeID]      INT              NOT NULL,
    [CandidateID]               INT              NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_CandidateMarriageStatus_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateMarriageStatus] PRIMARY KEY CLUSTERED ([CandidateMarriageStatusID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateMarriageStatus_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateMarriageStatus_MarriageStatusTypeMaster] FOREIGN KEY ([MarriageStatusTypeID]) REFERENCES [dbo].[MarriageStatusTypeMaster] ([MarriageStatusTypeID])
);


GO

