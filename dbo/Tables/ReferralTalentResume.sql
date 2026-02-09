CREATE TABLE [dbo].[ReferralTalentResume] (
    [ReferralTalentResumeId] INT              IDENTITY (1, 1) NOT NULL,
    [ReferralTalentId]       INT              NOT NULL,
    [FileName]               VARCHAR (255)    NOT NULL,
    [FileType]               VARCHAR (255)    NOT NULL,
    [FileExtension]          VARCHAR (255)    NOT NULL,
    [FileContent]            VARBINARY (MAX)  NOT NULL,
    [CreatedDate]            DATETIME         NOT NULL,
    [UpdatedDate]            DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReferralTalentResume] PRIMARY KEY CLUSTERED ([ReferralTalentResumeId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ReferralTalentResume_ReferralTalent] FOREIGN KEY ([ReferralTalentId]) REFERENCES [dbo].[ReferralTalent] ([ReferralTalentId])
);


GO

