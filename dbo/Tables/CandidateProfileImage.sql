CREATE TABLE [dbo].[CandidateProfileImage] (
    [CandidateProfileImageID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]             INT              NOT NULL,
    [FileName]                VARCHAR (300)    NULL,
    [FileExtension]           VARCHAR (10)     NULL,
    [FileType]                VARCHAR (255)    NULL,
    [FileContent]             VARBINARY (MAX)  NULL,
    [CreatedDate]             DATETIME         CONSTRAINT [DF_CandidateProfileImage_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [FilePath]                VARCHAR (500)    NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_CandidateProfileImage_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateProfileImage] PRIMARY KEY CLUSTERED ([CandidateProfileImageID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateProfileImage_CandidateProfileImage] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

