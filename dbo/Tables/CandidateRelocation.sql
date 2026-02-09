CREATE TABLE [dbo].[CandidateRelocation] (
    [RelocationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [StateID]      INT              NULL,
    [CityID]       INT              NULL,
    [CandidateID]  INT              NOT NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_CandidateRelocation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ZIPCodeID]    INT              NULL,
    [CountryID]    INT              NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateRelocation] PRIMARY KEY CLUSTERED ([RelocationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateRelocation_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateRelocation_CityMaster] FOREIGN KEY ([CityID]) REFERENCES [dbo].[CityMaster] ([CityID]),
    CONSTRAINT [FK_CandidateRelocation_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID]),
    CONSTRAINT [FK_CandidateRelocation_StateMaster] FOREIGN KEY ([StateID]) REFERENCES [dbo].[StateMaster] ([StateID]),
    CONSTRAINT [FK_CandidateRelocation_ZIPCodeMaster] FOREIGN KEY ([ZIPCodeID]) REFERENCES [dbo].[ZIPCodeMaster] ([ZIPCodeID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateRelocation_CandidateID_StateID]
    ON [dbo].[CandidateRelocation]([StateID] ASC, [CompanyID] ASC)
    INCLUDE([CandidateID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateRelocation_CandidateID]
    ON [dbo].[CandidateRelocation]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateRelocation_CandidateID_cityID]
    ON [dbo].[CandidateRelocation]([CityID] ASC, [CompanyID] ASC)
    INCLUDE([CandidateID]) WITH (FILLFACTOR = 90);


GO

