CREATE TABLE [dbo].[OnboardJourneyMaster] (
    [OnboardJourneyID] INT              IDENTITY (1, 1) NOT NULL,
    [JourneyTitle]     VARCHAR (50)     NOT NULL,
    [CompanyID]        INT              NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnboardJourneyMaster] PRIMARY KEY CLUSTERED ([OnboardJourneyID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OnboardJourneyMaster_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO

