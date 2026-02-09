CREATE TABLE [dbo].[CampaingByMarketingTeam] (
    [Id]              BIGINT           NULL,
    [FullName]        VARCHAR (101)    NOT NULL,
    [Email]           VARCHAR (255)    NULL,
    [ConactNo]        VARCHAR (17)     NOT NULL,
    [Address]         VARCHAR (500)    NULL,
    [ProfileUrl]      VARCHAR (500)    NULL,
    [CandidateSkills] VARCHAR (500)    NULL,
    [SendDate]        DATETIME         NULL,
    [IsValidEmail]    BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

