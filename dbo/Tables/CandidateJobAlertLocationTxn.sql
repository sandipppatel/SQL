CREATE TABLE [dbo].[CandidateJobAlertLocationTxn] (
    [JobAlertLocationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateJobAlertID]   INT              NOT NULL,
    [ZIPCode]               NVARCHAR (30)    NULL,
    [CityID]                INT              NULL,
    [StateID]               INT              NULL,
    [CountryID]             INT              NULL,
    [Radius]                INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobAlertLocationTxn] PRIMARY KEY CLUSTERED ([JobAlertLocationTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateJobAlertLocationTxn_CandidateJobAlert] FOREIGN KEY ([CandidateJobAlertID]) REFERENCES [dbo].[CandidateJobAlert] ([CandidateJobAlertID]),
    CONSTRAINT [FK_CandidateJobAlertLocationTxn_CityMaster] FOREIGN KEY ([CityID]) REFERENCES [dbo].[CityMaster] ([CityID]),
    CONSTRAINT [FK_CandidateJobAlertLocationTxn_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID]),
    CONSTRAINT [FK_CandidateJobAlertLocationTxn_StateMaster] FOREIGN KEY ([StateID]) REFERENCES [dbo].[StateMaster] ([StateID])
);


GO

