CREATE TABLE [dbo].[CandidateTransportTxn] (
    [CandidateTransportID]    INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]             INT              NOT NULL,
    [IsRelyOnPublicTransport] BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateTransportID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

