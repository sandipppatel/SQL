CREATE TABLE [dbo].[CandidateSocialSite] (
    [SocialSiteId]          INT              NOT NULL,
    [ProfileUrl]            VARCHAR (250)    NULL,
    [CandidateId]           INT              NOT NULL,
    [CandidateSocialSiteId] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ident_CandidateSocialSite] PRIMARY KEY CLUSTERED ([CandidateSocialSiteId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_CandidateSocialSite_CandidateMaster] FOREIGN KEY ([CandidateId]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateSocialSite_SocialSiteMaster] FOREIGN KEY ([SocialSiteId]) REFERENCES [dbo].[SocialSiteMaster] ([SocialSiteId])
);


GO

