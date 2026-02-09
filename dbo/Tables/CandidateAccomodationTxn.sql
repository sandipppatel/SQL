CREATE TABLE [dbo].[CandidateAccomodationTxn] (
    [CandidateAccomodationTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                INT              NOT NULL,
    [IsAccomodationRequired]     BIT              DEFAULT ((1)) NOT NULL,
    [CandidateNotes]             VARCHAR (500)    NULL,
    [CreatedDate]                DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                  INT              NOT NULL,
    [ModifiedDate]               DATETIME         NULL,
    [ModifiedBy]                 INT              NULL,
    [IsActive]                   BIT              DEFAULT ((1)) NOT NULL,
    [AccomodationID]             INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateAccomodationTxnId] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

