CREATE TABLE [dbo].[CandidateAvailability] (
    [AvailabilityID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [AvailablityDate] DATETIME         NULL,
    [AvailableWithIn] VARCHAR (100)    NULL,
    [Comment]         VARCHAR (200)    NULL,
    [CandidateID]     INT              NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_CandidateAvailability_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateAvailability] PRIMARY KEY CLUSTERED ([AvailabilityID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateAvailability_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

