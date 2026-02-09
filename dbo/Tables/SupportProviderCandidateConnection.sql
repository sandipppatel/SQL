CREATE TABLE [dbo].[SupportProviderCandidateConnection] (
    [SupportProviderCandidateConnectionID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                          INT              NOT NULL,
    [SupportProviderID]                    INT              NOT NULL,
    [IsActive]                             BIT              DEFAULT ((1)) NOT NULL,
    [StatusID]                             INT              NOT NULL,
    [IsProviderEditMyProfile]              BIT              DEFAULT ((0)) NOT NULL,
    [CreatedDate]                          DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]                         DATETIME         NULL,
    [IsRestrictedToOrganization]           BIT              NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SupportProviderCandidateConnectionID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderCandidateConnection_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_SupportProviderCandidateConnection_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

