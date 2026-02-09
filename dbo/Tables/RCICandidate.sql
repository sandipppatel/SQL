CREATE TABLE [dbo].[RCICandidate] (
    [RCICandidateID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Email]          VARCHAR (255)    NOT NULL,
    [FileContent]    VARBINARY (MAX)  NULL,
    [FileType]       VARCHAR (255)    NULL,
    [FileExtension]  VARCHAR (10)     NULL,
    [FileName]       VARCHAR (300)    NULL,
    [CreatedDate]    DATETIME         CONSTRAINT [DF_RCICandidate_CreatedDate] DEFAULT (getdate()) NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_RCICandidate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RCICandididate] PRIMARY KEY CLUSTERED ([RCICandidateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE FULLTEXT INDEX ON [dbo].[RCICandidate]
    ([Email] LANGUAGE 1033, [FileContent] TYPE COLUMN [FileExtension] LANGUAGE 1033)
    KEY INDEX [PK_RCICandididate]
    ON ([RCICandidateFile], FILEGROUP [FG_SQLFullText]);


GO

