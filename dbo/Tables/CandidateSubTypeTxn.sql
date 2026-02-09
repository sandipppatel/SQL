CREATE TABLE [dbo].[CandidateSubTypeTxn] (
    [CandidateSubTypeTxnId]    INT              IDENTITY (1, 1) NOT NULL,
    [CandidateSubTypeMasterID] INT              NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [IsActive]                 BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]              DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [ModifiedDate]             DATETIME         NULL,
    [ModifiedBy]               INT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateSubTypeTxnId] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([CandidateSubTypeMasterID]) REFERENCES [dbo].[CandidateSubTypeMaster] ([CandidateSubTypeMasterID]),
    FOREIGN KEY ([CandidateSubTypeMasterID]) REFERENCES [dbo].[CandidateSubTypeMaster] ([CandidateSubTypeMasterID])
);


GO

