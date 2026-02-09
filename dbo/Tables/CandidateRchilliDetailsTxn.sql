CREATE TABLE [dbo].[CandidateRchilliDetailsTxn] (
    [CandidateRchilliDetailsTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RchilliDetailsText]           VARCHAR (MAX)    NULL,
    [CandidateID]                  INT              NOT NULL,
    [RchilliDetailsTypeID]         INT              NOT NULL,
    [UserID]                       INT              NOT NULL,
    [CreatedOrModifiedDate]        DATETIME         NOT NULL,
    [CompanyID]                    TINYINT          NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RchilliDetailsTxn] PRIMARY KEY CLUSTERED ([CandidateRchilliDetailsTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateRchilliDetailsTxn_CandidateID_RchilliDetailsTypeID]
    ON [dbo].[CandidateRchilliDetailsTxn]([CandidateID] ASC, [RchilliDetailsTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

