CREATE TABLE [dbo].[tempFT] (
    [ResumeID]      INT              IDENTITY (1, 1) NOT NULL,
    [ResumeLabel]   VARCHAR (100)    NULL,
    [ResumeContent] VARCHAR (MAX)    NULL,
    [CreatedDate]   DATETIME         NULL,
    [CandidateID]   INT              NOT NULL,
    [CompanyID]     TINYINT          NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_tempFT] PRIMARY KEY CLUSTERED ([ResumeID] ASC) WITH (FILLFACTOR = 90)
);


GO

