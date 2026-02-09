CREATE TABLE [dbo].[CommunityMemberProfile] (
    [CommunityMemberProfileID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]        INT              NOT NULL,
    [FirstName]                VARCHAR (50)     NULL,
    [LastName]                 VARCHAR (50)     NULL,
    [Title]                    VARCHAR (150)    NULL,
    [Division]                 VARCHAR (1000)   NULL,
    [ManagerName]              VARCHAR (150)    NULL,
    [Location]                 VARCHAR (500)    NULL,
    [CreatedDate]              DATETIME         CONSTRAINT [DF_CommunityMemberProfile_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]             DATETIME         NULL,
    [PhoneNo]                  VARCHAR (20)     NULL,
    [IsFaculty]                BIT              CONSTRAINT [DF_CommunityMemberProfile_IsFaculty] DEFAULT ((0)) NULL,
    [ShowFirstDayChecklist]    BIT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    [MiddleName]               VARCHAR (100)    NULL,
    CONSTRAINT [PK_CommunityMemberProfile] PRIMARY KEY CLUSTERED ([CommunityMemberProfileID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberProfile_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

CREATE FULLTEXT INDEX ON [dbo].[CommunityMemberProfile]
    ([FirstName] LANGUAGE 1033, [LastName] LANGUAGE 1033)
    KEY INDEX [PK_CommunityMemberProfile]
    ON [CommunityCatalog];


GO

