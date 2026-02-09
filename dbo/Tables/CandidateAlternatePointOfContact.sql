CREATE TABLE [dbo].[CandidateAlternatePointOfContact] (
    [CandidateAlternatePointOfContactID] INT              IDENTITY (1, 1) NOT NULL,
    [ContactName]                        VARCHAR (100)    NOT NULL,
    [ContactNumber]                      VARCHAR (20)     NULL,
    [RelationshipOfContact]              VARCHAR (50)     NULL,
    [CandidateID]                        INT              NULL,
    [CompanyID]                          INT              NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateAlternatePointOfContact] PRIMARY KEY CLUSTERED ([CandidateAlternatePointOfContactID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateAlternatePointOfContact_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

