CREATE TABLE [dbo].[CandidateTravel] (
    [CandidateTravelID]            INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [TravelID]                     INT              NULL,
    [CandidateID]                  INT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_CandidateTravel_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsRelyOnPublicTransportation] BIT              NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateTravel] PRIMARY KEY CLUSTERED ([CandidateTravelID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateTravel_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateTravel_TravelMaster] FOREIGN KEY ([TravelID]) REFERENCES [dbo].[TravelMaster] ([TravelID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateTravel_CandidateID]
    ON [dbo].[CandidateTravel]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

