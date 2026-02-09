CREATE TABLE [dbo].[candidatecampaignemailNew] (
    [FullName]        VARCHAR (101)    NOT NULL,
    [Email]           VARCHAR (255)    NULL,
    [ProfileUrl]      NVARCHAR (3322)  NULL,
    [CandidateSkills] NVARCHAR (MAX)   NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

