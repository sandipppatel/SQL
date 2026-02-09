CREATE TABLE [dbo].[CandidateLoginTypeTxn] (
    [CandidateLoginTypeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [LoginTypeID]             INT              NOT NULL,
    [CandidateID]             INT              NOT NULL,
    [IsActive]                BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]             DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [ModifiedDate]            DATETIME         NULL,
    [ModifiedBy]              INT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateLoginTypeTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([LoginTypeID]) REFERENCES [dbo].[LoginTypeMaster] ([LoginTypeID])
);


GO

