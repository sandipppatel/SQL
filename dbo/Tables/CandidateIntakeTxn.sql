CREATE TABLE [dbo].[CandidateIntakeTxn] (
    [CandidateIntakeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]          INT              NOT NULL,
    [IsIntakeCompleted]    BIT              DEFAULT ((1)) NOT NULL,
    [IntakerName]          VARCHAR (100)    NOT NULL,
    [IntakeDate]           DATETIME         NOT NULL,
    [CreatedBy]            INT              NOT NULL,
    [CreatedDate]          DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]           INT              NULL,
    [ModifiedDate]         DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    [FirtsAttemptDate]     DATETIME         NULL,
    [SecondAttemptDate]    DATETIME         NULL,
    [ThirdAttemptDate]     DATETIME         NULL,
    [NoResponse]           BIT              NULL,
    [FirstAttemptBy]       INT              NULL,
    [SecondAttemptBy]      INT              NULL,
    [ThirdAttemptBy]       INT              NULL,
    [NoResponseBy]         INT              NULL,
    [NoResponseDate]       DATETIME         NULL,
    PRIMARY KEY CLUSTERED ([CandidateIntakeTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

