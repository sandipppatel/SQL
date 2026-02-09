CREATE TABLE [dbo].[CandidateRating] (
    [CandidateRatingID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]       INT              NOT NULL,
    [SkillTypeID]       INT              NOT NULL,
    [SkillLevelID]      INT              NOT NULL,
    [Comment]           VARCHAR (MAX)    NULL,
    [UserID]            INT              NOT NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_CandidateRating_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [SkillSubTypeID]    INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateRating] PRIMARY KEY CLUSTERED ([CandidateRatingID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateRating_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateRating_SkillLevelMaster] FOREIGN KEY ([SkillLevelID]) REFERENCES [dbo].[SkillLevelMaster] ([SkillLevelID]),
    CONSTRAINT [FK_CandidateRating_SkillSubTypeMaster] FOREIGN KEY ([SkillSubTypeID]) REFERENCES [dbo].[SkillSubTypeMaster] ([SkillSubTypeID]),
    CONSTRAINT [FK_CandidateRating_SkillTypeMaster] FOREIGN KEY ([SkillTypeID]) REFERENCES [dbo].[SkillTypeMaster] ([SkillTypeID]),
    CONSTRAINT [FK_CandidateRating_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateRating_CandidateID]
    ON [dbo].[CandidateRating]([CandidateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

